terraform {
  required_version = ">= 1.15.1"

  required_providers {
    restful = {
      source  = "magodo/restful"
      version = ">= 0.25.0"
    }
    talos = {
      source  = "siderolabs/talos"
      version = ">= 0.10.0"
    }
  }
}

# Waits until no attached Longhorn volume is degraded or rebuilding. talos_machine runs it before
# every in-place update (new image, machine config or endpoint), never on create, so a cluster
# built from nothing does not need the Kubernetes API yet.
action "restful_action" "longhorn_healthy" {
  config {
    path   = "/apis/longhorn.io/v1beta2/namespaces/longhorn-system/volumes"
    method = "GET"

    poll = {
      status_locator = "body.items.#(status.state==\"attached\")#|#(status.robustness!=\"healthy\")#|#"
      status = {
        success = "0"
        # A count outside this list fails the apply rather than waiting.
        pending = [for n in range(1, 100) : tostring(n)]
      }
    }
  }
}

resource "talos_machine" "this" {
  client_configuration  = var.client_configuration
  machine_configuration = var.machine_configuration
  node                  = var.node
  endpoint              = var.endpoint
  image                 = var.image

  drain_on_upgrade                = true
  kubeconfig_wo                   = var.drain_kubeconfig
  ignore_kubernetes_upgrade_drift = true

  lifecycle {
    action_trigger {
      events    = [before_update]
      condition = var.upgrade_gate
      actions   = [action.restful_action.longhorn_healthy]
    }
  }
}
