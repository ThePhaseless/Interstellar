provider "kubernetes" {
  host                   = "https://${coalesce(var.kubernetes_api_host, var.cluster_vip)}:6443"
  client_certificate     = base64decode(talos_cluster_kubeconfig.cluster.kubernetes_client_configuration.client_certificate)
  client_key             = base64decode(talos_cluster_kubeconfig.cluster.kubernetes_client_configuration.client_key)
  cluster_ca_certificate = base64decode(talos_cluster_kubeconfig.cluster.kubernetes_client_configuration.ca_certificate)
}

resource "kubernetes_namespace_v1" "external_secrets" {
  # The API server answers some time after talos_cluster returns.
  depends_on = [terraform_data.kubernetes_api]

  metadata {
    name = "external-secrets"
  }

  lifecycle {
    # Argo CD also manages this namespace's labels and annotations.
    ignore_changes = [
      metadata[0].annotations,
      metadata[0].labels,
    ]
  }
}

resource "kubernetes_secret_v1" "bitwarden_access_token_kubernetes" {
  metadata {
    name      = "bitwarden-access-token-kubernetes"
    namespace = kubernetes_namespace_v1.external_secrets.metadata[0].name
  }

  data = {
    token = data.bitwarden-secrets_secret.manual["bitwarden-access-token-kubernetes"].value
  }
}

# bitwarden-sdk-server serves HTTPS only, and both ClusterSecretStores trust ca.crt from this Secret
# (caProvider). It cannot come from Bitwarden through ESO, because ESO needs it to reach Bitwarden.
# Renewal: an apply inside a cert's last year (early_renewal_hours) re-issues it with the same key,
# and Reloader (autoReloadAll) rolls bitwarden-sdk-server onto the new Secret. The keys live in the OCI state.
resource "tls_private_key" "bitwarden_sdk_ca" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "tls_self_signed_cert" "bitwarden_sdk_ca" {
  private_key_pem       = tls_private_key.bitwarden_sdk_ca.private_key_pem
  is_ca_certificate     = true
  validity_period_hours = 87600 # 10 years
  early_renewal_hours   = 8760
  allowed_uses          = ["cert_signing", "crl_signing"]

  subject {
    organization = "external-secrets.io"
    common_name  = "bitwarden-sdk-server-ca"
  }
}

resource "tls_private_key" "bitwarden_sdk_server" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "tls_cert_request" "bitwarden_sdk_server" {
  private_key_pem = tls_private_key.bitwarden_sdk_server.private_key_pem
  dns_names = [
    "bitwarden-sdk-server.external-secrets.svc.cluster.local",
    "bitwarden-sdk-server.external-secrets.svc",
    "bitwarden-sdk-server.external-secrets",
    "bitwarden-sdk-server",
    "localhost",
  ]
  ip_addresses = ["127.0.0.1"]

  subject {
    organization = "external-secrets.io"
    common_name  = "bitwarden-sdk-server"
  }
}

resource "tls_locally_signed_cert" "bitwarden_sdk_server" {
  cert_request_pem      = tls_cert_request.bitwarden_sdk_server.cert_request_pem
  ca_private_key_pem    = tls_private_key.bitwarden_sdk_ca.private_key_pem
  ca_cert_pem           = tls_self_signed_cert.bitwarden_sdk_ca.cert_pem
  validity_period_hours = 26280 # 3 years
  early_renewal_hours   = 8760
  allowed_uses          = ["digital_signature", "key_encipherment", "server_auth"]
}

resource "kubernetes_secret_v1" "bitwarden_tls_certs" {
  metadata {
    name      = "bitwarden-tls-certs"
    namespace = kubernetes_namespace_v1.external_secrets.metadata[0].name
  }

  data = {
    "ca.crt"  = tls_self_signed_cert.bitwarden_sdk_ca.cert_pem
    "tls.crt" = tls_locally_signed_cert.bitwarden_sdk_server.cert_pem
    "tls.key" = tls_private_key.bitwarden_sdk_server.private_key_pem_pkcs8
  }
}

# Talos runs with CNI none, and Argo CD needs a pod network, so Terraform installs Cilium and
# Argo CD (with app-of-apps) and owns them; Argo CD syncs the rest of Kubernetes/. Renovate bumps
# the charts in these two directories, and the Terraform workflow applies them.
provider "kustomization" {
  # Same endpoint as the kubernetes provider (CI overrides the host); minted from the cluster secrets.
  kubeconfig_raw = ephemeral.talos_cluster_kubeconfig.gate.kubeconfig_raw
}

# talos_cluster returns before the API server answers; the restful provider retries refused
# connections and 5xx for about 10 minutes.
action "restful_action" "kubernetes_api_ready" {
  config {
    path   = "/apis/apiextensions.k8s.io/v1/customresourcedefinitions"
    method = "GET"
  }
}

resource "terraform_data" "kubernetes_api" {
  depends_on = [talos_cluster.cluster]

  lifecycle {
    action_trigger {
      events  = [after_create]
      actions = [action.restful_action.kubernetes_api_ready]
    }
  }
}

# kbst 0.9.8 embeds kustomize api v0.20.1, which runs `helm version -c`: Helm 3 only.
# Go back to Helm 4 once kbst releases kustomize api >= v0.21.1 (kbst/terraform-provider-kustomization#269).
data "kustomization_build" "cilium" {
  path = "${path.module}/../Kubernetes/bootstrap/cilium"
  kustomize_options {
    enable_helm = true
    helm_path   = "helm" # kbst sets no default; kustomize then fails with "must specify --helm-command"
  }
}

data "kustomization_build" "argocd" {
  path = "${path.module}/../Kubernetes/bootstrap/argocd"
  kustomize_options {
    enable_helm = true
    helm_path   = "helm" # kbst sets no default; kustomize then fails with "must specify --helm-command"
  }
}

locals {
  bootstrap_manifests = merge(
    data.kustomization_build.cilium.manifests,
    data.kustomization_build.argocd.manifests,
  )

  # Destroying any of these takes the cluster down: the CNI, Argo CD's namespace and CRDs (deleting
  # a CRD deletes every object of its kind), and app-of-apps, whose finalizer deletes everything
  # Argo CD manages, PVCs included.
  bootstrap_protected_ids = toset([
    "apps/DaemonSet/kube-system/cilium",
    "_/Namespace/_/argocd",
    "apiextensions.k8s.io/CustomResourceDefinition/_/applications.argoproj.io",
    "apiextensions.k8s.io/CustomResourceDefinition/_/applicationsets.argoproj.io",
    "apiextensions.k8s.io/CustomResourceDefinition/_/appprojects.argoproj.io",
    "argoproj.io/Application/argocd/app-of-apps",
  ])
}

# kbst waits for each object's kind and namespace itself, so no priority tiers are needed.
# The ESO namespace, token and TLS Secret come first: Argo CD would otherwise create the namespace
# before Terraform does, and Terraform's create would fail; ESO then starts with its certificate.
resource "kustomization_resource" "bootstrap" {
  for_each = setsubtract(keys(local.bootstrap_manifests), local.bootstrap_protected_ids)

  manifest = local.bootstrap_manifests[each.value]
  wait     = true

  timeouts {
    create = "15m"
    update = "15m"
  }

  depends_on = [terraform_data.kubernetes_api, kubernetes_secret_v1.bitwarden_access_token_kubernetes, kubernetes_secret_v1.bitwarden_tls_certs]
}

resource "kustomization_resource" "bootstrap_protected" {
  for_each = setintersection(keys(local.bootstrap_manifests), local.bootstrap_protected_ids)

  manifest = local.bootstrap_manifests[each.value]
  wait     = true

  timeouts {
    create = "15m"
    update = "15m"
  }

  depends_on = [terraform_data.kubernetes_api, kubernetes_secret_v1.bitwarden_access_token_kubernetes, kubernetes_secret_v1.bitwarden_tls_certs]

  lifecycle {
    prevent_destroy = true
  }
}
