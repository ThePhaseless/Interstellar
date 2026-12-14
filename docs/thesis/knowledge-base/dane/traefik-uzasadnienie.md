# Dlaczego Traefik, a nie ingress-nginx, Caddy, HAProxy czy Envoy Gateway: argumenty obiektywne

Research 2026-12-15. Traefik jest w repo od pierwszego commitu, a żaden z czterech konkurentów nigdy nie pełnił tu roli ingressu (sekcja „Historia w repo”). Repo nie zapisuje powodu wyboru, więc poniżej są właściwości rozwiązania, a nie motyw autora. Porównanie dotyczy funkcji, których repo dziś naprawdę używa: Traefik z chartu Helm 43.1.0 (`Kubernetes/bootstrap/traefik/kustomization.yaml:16-22`), 20 obiektów `IngressRoute` w 18 plikach poza `charts/` i 12 obiektów `Middleware`.

## Argument mocny: certyfikat wildcard z ACME DNS-01 bez cert-managera

- Traefik: „The DNS-01 challenge to generate and renew ACME certificates by provisioning a DNS record.” oraz „Traefik relies internally on Lego for ACME.” (<https://doc.traefik.io/traefik/reference/install-configuration/tls/certificate-resolvers/acme/>, sekcja „dnsChallenge”, sprawdzone curl 2026-12-15). Odnawianie też jest wbudowane: „By default, Traefik manages 90-day certificates and starts renewing them 30 days before their expiry.” (ta sama strona, „Automatic Certificate Renewal”). Cloudflare jest dostawcą w lego: „Code: cloudflare”, „Since: v0.3.0” (<https://go-acme.github.io/lego/dns/cloudflare/>, sprawdzone curl 2026-12-15).
- ingress-nginx: dokumentacja TLS kieruje do osobnego komponentu: „cert-manager automatically requests missing or expired certificates from a range of supported issuers (including Let's Encrypt) by monitoring ingress resources.” (<https://kubernetes.github.io/ingress-nginx/user-guide/tls/>, sekcja „Automated Certificate Management with cert-manager”, sprawdzone curl 2026-12-15).
- Envoy Gateway: tak samo: „This task shows how to set up cert-manager to automatically create certificates and secrets for use by Envoy Gateway.” (<https://gateway.envoyproxy.io/docs/tasks/security/tls-cert-manager/>, sprawdzone curl 2026-12-15).
- HAProxy: ACME jest w samym HAProxy od 3.2, ale: „Enabling the ACME protocol to manage TLS certificates is currently experimental.” (<https://www.haproxy.com/documentation/haproxy-configuration-tutorials/security/ssl-tls/acme/>, sprawdzone curl 2026-12-15).
- Caddy: ACME ma wbudowane („Caddy was the first web server to use HTTPS automatically and by default.”), ale wildcard wymaga DNS-01, a ten dostawcy DNS: „Note: Let's Encrypt requires the DNS challenge to obtain wildcard certificates.” i „DNS provider support is a community effort.” (<https://caddyserver.com/docs/automatic-https>, sprawdzone curl 2026-12-15). Cloudflare to osobny moduł: „This package contains a DNS provider module for Caddy” (<https://raw.githubusercontent.com/caddy-dns/cloudflare/master/README.md>, sprawdzone curl 2026-12-15), a moduł trzeba wkompilować: „The xcaddy command is the easiest way to build Caddy with version information and/or plugins.” (<https://caddyserver.com/docs/build>, sprawdzone curl 2026-12-15).
- W repo: jeden resolver `letsencrypt` z `dnsChallenge.provider: cloudflare` i plikiem `/data/acme.json` (`Kubernetes/bootstrap/traefik/kustomization.yaml:127-137`), certyfikat `nerine.dev` + `*.nerine.dev` na całym entrypoincie `websecure` (`kustomization.yaml:75-81`), token Cloudflare w zmiennej `CF_DNS_API_TOKEN` (`kustomization.yaml:157-162`), a init-container ustawia prawa `acme.json` (`kustomization.yaml:26-38`). cert-managera w repo nie ma: jedyne trafienie `cert-manager` poza `charts/` to komentarz „no cert-manager means no series” (`Kubernetes/bootstrap/observability/config/grafana-alerting.yaml:297`).
- [wniosek] Z ingress-nginx albo Envoy Gateway doszedłby cert-manager z własnymi CRD (Issuer, Certificate) i kontrolerem; z Caddy własny obraz z modułem Cloudflare; z HAProxy funkcja oznaczona jako eksperymentalna. Traefik robi to jednym plikiem wartości chartu.
- Zastrzeżenie: Caddy Ingress Controller ma automatyczne HTTPS („includes support for providing automatic HTTPS certificates for all hostnames defined in the ingress resources”, <https://raw.githubusercontent.com/caddyserver/ingress/main/README.md>, sprawdzone curl 2026-12-15), ale README nie mówi, czy jego obraz zawiera moduł Cloudflare; nie sprawdzano. Jego ostatnie wydanie to v0.2.1 z 2023-11-20 (`gh api repos/caddyserver/ingress/releases/latest`, 2026-12-15).

## Argument mocny: ingress-nginx jest wycofany

- Kubernetes SIG Network, 2025-11-11: „In March 2026, Ingress NGINX maintenance will be halted, and the project will be retired. After that time, there will be no further releases, no bugfixes, and no updates to resolve any security vulnerabilities that may be discovered.” (<https://kubernetes.io/blog/2025/11/11/ingress-nginx-retirement/>, sprawdzone curl 2026-12-15).
- Steering Committee i Security Response Committee, 2026-01-29: „There will be no more releases for bug fixes, security patches, or any updates of any kind after the project is retired.” (<https://kubernetes.io/blog/2026/01/29/ingress-nginx-statement/>, sprawdzone curl 2026-12-15). Repozytorium `kubernetes/ingress-nginx` jest dziś zarchiwizowane (`gh api repos/kubernetes/ingress-nginx` → `archived=true`, ostatni push 2026-03-23, sprawdzone 2026-12-15).
- CrowdSec wycofuje swoją integrację z ingress-nginx i wskazuje Traefika: „Do not use this for new deployments. If you are already using it, plan a migration to another supported integration such as Traefik or Envoy Gateway.” (<https://docs.crowdsec.net/u/bouncers/ingress-nginx/>, sprawdzone curl 2026-12-15).
- W repo: bouncer CrowdSec z AppSec działa w Traefiku (`Kubernetes/bootstrap/traefik/crowdsec-middleware.yaml:8-19`).
- [wniosek] Ogłoszenie z 2025-11 jest późniejsze niż wybór Traefika (2024-01), więc to nie był motyw. Dziś to jednak argument rozstrzygający przeciw ingress-nginx: projekt bez poprawek bezpieczeństwa na wejściu wystawionym do internetu.

## Argument słabszy: własny middleware w Go ładowany z ConfigMapy, bez budowania obrazu

- Traefik: „Traefik Yaegi plugins are developed using the Go language. It is essentially a Go package. Unlike pre-compiled plugins, Yaegi plugins are executed on the fly by Yaegi, a Go interpreter embedded in Traefik.” (<https://doc.traefik.io/traefik/extend/extend-traefik/>, sprawdzone curl 2026-12-15). Tryb lokalny służy do „Using private plugins that are not hosted on GitHub” (<https://plugins.traefik.io/install>, sekcja „Local Mode”, sprawdzone curl 2026-12-15).
- Caddy: rozszerzenie wymaga nowej binarki: xcaddy „compiles Caddy with your plugin” (<https://caddyserver.com/docs/extending-caddy>, sprawdzone curl 2026-12-15).
- W repo: plugin `authentik-challenge` zamienia przekierowanie Authentika na `401 Basic` dla klientów, którzy nie są przeglądarką (WebDAV, API) (`Kubernetes/bootstrap/traefik/middlewares.yaml:51-62`, kod w `Kubernetes/bootstrap/traefik/plugins/authentik-challenge/main.go:1-5`). Kod trafia do ConfigMapy (`kustomization.yaml:201-207`) i jest montowany jako `localPlugins` (`kustomization.yaml:145-150`) do oficjalnego obrazu Traefika.
- [wniosek] Przewaga jest tylko nad Caddy (i nad ingress-nginx, który traci wsparcie). Envoy Gateway też rozszerza się bez budowania obrazu: „Envoy Gateway allows the user to configure Lua extensions using the EnvoyExtensionPolicy CRD.” (<https://gateway.envoyproxy.io/docs/tasks/extensibility/lua/>, sprawdzone curl 2026-12-15); taki middleware trzeba by tam przepisać na Lua.
- Zastrzeżenie od samego Traefika: „Plugins can change the behavior of Traefik in unforeseen ways. Exercise caution when adding new plugins to production Traefik instances.” (<https://doc.traefik.io/traefik/extend/extend-traefik/>, sekcja „Experimental Features”).

## Nie są przewagą Traefika

- Forward-auth do Authentika. Traefik: „The forwardAuth middleware delegates authentication to an external service.” (<https://doc.traefik.io/traefik/reference/routing-configuration/http/middlewares/forwardauth/>, sprawdzone curl 2026-12-15). Ale Authentik ma instrukcje dla Caddy, Envoy, HAProxy, nginx i Traefika (<https://docs.goauthentik.io/add-secure-apps/providers/proxy/forward_auth/>, sprawdzone curl 2026-12-15), Caddy ma dyrektywę `forward_auth` (<https://caddyserver.com/docs/caddyfile/directives/forward_auth>), ingress-nginx adnotację „nginx.ingress.kubernetes.io/auth-url to indicate the URL where the HTTP request should be sent” (<https://kubernetes.github.io/ingress-nginx/user-guide/nginx-configuration/annotations/>), a Envoy Gateway: „Envoy Gateway introduces a new CRD called SecurityPolicy that allows the user to configure external authorization.” (<https://gateway.envoyproxy.io/docs/tasks/security/ext-auth/>), wszystkie sprawdzone curl 2026-12-15. W repo: `authentik-forward-auth` (`Kubernetes/bootstrap/traefik/middlewares.yaml:67-88`) w łańcuchu `authentik` (`middlewares.yaml:40-49`), używanym w 16 plikach z `IngressRoute`. Zastrzeżenie: w opisie adnotacji HAProxy Kubernetes Ingress Controller (community) `auth-type` ma tylko wartość `basic-auth` i nie ma `auth-url` ani forward-auth (<https://www.haproxy.com/documentation/kubernetes-ingress/community/configuration-reference/ingress/>, sprawdzone curl 2026-12-15); to brak w jednej stronie dokumentacji, nie jawne „nieobsługiwane”, a samodzielny HAProxy forward-auth do Authentika ma.
- Routing przez CRD. Traefik: „Traefik uses Custom Resource Definition to retrieve its routing configuration.” (<https://doc.traefik.io/traefik/reference/install-configuration/providers/kubernetes/kubernetes-crd/>, sprawdzone curl 2026-12-15). Ale HAProxy Kubernetes Ingress ma CRD Frontend, Backend i TCP (<https://www.haproxy.com/documentation/kubernetes-ingress/overview/>), a Envoy Gateway działa na Gateway API plus własnych CRD (SecurityPolicy, EnvoyExtensionPolicy). Bez CRD są tylko ingress-nginx i Caddy Ingress Controller (adnotacje na `networking.k8s.io/v1 Ingress`). W repo: wszystkie trasy to `traefik.io/v1alpha1 IngressRoute`, łańcuchy `public-chain`/`streaming-chain` (`middlewares.yaml:92-122`) są w 22 odwołaniach poza definicją.
- Blokada CrowdSec z WAF (AppSec). CrowdSec wymienia Traefika wśród bouncerów z WAF („Use a WAF-capable bouncer (Nginx, OpenResty, Apache, Traefik, or HAProxy SPOA)”, <https://docs.crowdsec.net/u/bouncers/intro/>), a dla Envoy Gateway ma bouncer z „✓WAF / AppSec” (<https://docs.crowdsec.net/u/bouncers/envoy/>), oba sprawdzone curl 2026-12-15. Bouncer Traefika to też plugin firm trzecich („TraefikThird Party Bouncer”, <https://docs.crowdsec.net/u/bouncers/traefik/>). Dla Caddy oficjalnej listy nie sprawdzono (strona „Third Party” zwróciła 404).
- Routing TCP/UDP. Traefik ma `IngressRouteTCP` i `IngressRouteUDP` (ta sama strona CRD), ale repo dziś nie ma żadnego (`grep -rn 'kind: IngressRoute\(TCP\|UDP\)' Kubernetes` poza `docs/` jest pusty). Panel Pelican idzie zwykłym HTTP przez `IngressRoute` (`Kubernetes/apps/pelican-panel/ingress.yaml:7-56`), a serwery gier omijają Traefika: mają własne usługi LoadBalancer Ciliuma ze wspólnym adresem `192.168.1.13` (`Kubernetes/apps/pelican-k8s/values.yaml:33-35`). Jedyne `IngressRouteUDP`/`IngressRouteTCP` w historii to DNS AdGuarda, dodane w 7ce4d949 2025-08-31 i usunięte dzień później w f31ed43a 2025-09-01.

## Historia w repo

- 386f12a6 2024-01-01 „first commit”: `proxy/docker-compose.yml` uruchamia `traefik:latest` z dostawcą Docker (etykiety `traefik.http.routers…`), resolverem ACME `cloudflare` i middleware `authelia@file`. Traefik niczego nie zastąpił: był od początku.
- 877ef346 2024-01-01 „Update proxy configuration in docker-compose.yml”: resolver `cloudflare` z `dnsChallenge.provider=cloudflare` i `acme.json` już wtedy, czyli ten sam schemat co dziś.
- c8dccddb 2025-02-12 „refactor and migrate to authentik”: forward-auth zmienia cel z Authelii na Authentika, proxy zostaje.
- abcb6484 2025-08-11 „migrate compose files”: pierwszy Traefik w `Kubernetes/` (`traefik-deployment.yaml`, `traefik-service.yaml`).
- 7ce4d949 2025-08-31 „fix ingress”: Traefik dołączony do k3s, konfigurowany przez `HelmChartConfig` (`Kubernetes/infrastructure/traefik/config.yaml`). k3s instaluje go domyślnie: „Traefik is deployed by default when starting the server.” (<https://docs.k3s.io/networking/networking-services>, sprawdzone curl 2026-12-15).
- 67577196 2026-02-01 „migrate”: przejście na Talosa, Traefik jako własny Deployment w `Kubernetes/bootstrap/traefik/`.
- edebb5c0 2026-02-25 „refactor(traefik): migrate to Helm chart and add security-headers to chains”: oficjalny chart Helm zamiast surowych manifestów.
- 60ede012 2026-12-06 „feat(traefik): load the authentik-challenge local plugin”.
- Inne proxy, sprawdzone `git log --all -i -S <nazwa> -- . ':!docs/thesis'` (cytowane commity są na `main`):
  - HAProxy stał przed Traefikiem, nie zamiast niego: kontener na VPS Oracle przekazywał TCP z PROXY protocol (`server server1 media:443 send-proxy-v2` w `haproxy.cfg`) od 0fa08ec2 2025-03-13 „upload vps config files” do 7158f219 2026-08-20 „chore(oracle): retire the HAProxy proxy VM and its public entrypoint (#567)”.
  - nginx służył tylko jako serwer plików statycznych: 88443c65 2025-07-27 „add test nginx compose file” i strona startowa 1d273cf3 2026-02-19 „feat(homepage): add landing page for bare nerine.dev domain”, wystawiona przez `IngressRoute` Traefika.
  - Caddy pojawia się tylko jako serwer HTTP wewnątrz obrazu panelu Pelican (4c6442c0 2026-12-01, komentarz „Caddy binds :80 as uid 82”).
  - Envoy pojawia się tylko jako wyłączony komponent Ciliuma (`envoy: { enabled: false }` w 1b214f1c 2026-12-01).
- [wniosek] Ciągłość jest faktem z historii, nie argumentem technicznym: pojęcia z ery Docker Compose (router, middleware, `certResolver` z DNS-01 Cloudflare, forward-auth) przeszły do Kubernetesa bez zmiany narzędzia, a k3s dostarczał Traefika domyślnie. Czy to był motyw autora, repo nie mówi.

## Wpisy do bibliografii (propozycja)

```bibtex
@misc{k8s-ingress-nginx-retirement,
  key = {Kubernetes},
  author = {{Kubernetes SIG Network}},
  title = {{Ingress NGINX Retirement: What You Need to Know}},
  howpublished = {Dokumentacja internetowa},
  note = {\url{https://kubernetes.io/blog/2025/11/11/ingress-nginx-retirement/} [Dostęp: 2026.12.15]},
}

@misc{traefik-acme,
  key = {Traefik},
  author = {{Traefik Labs}},
  title = {{Traefik \& ACME Certificates Resolver}},
  howpublished = {Dokumentacja internetowa},
  note = {\url{https://doc.traefik.io/traefik/reference/install-configuration/tls/certificate-resolvers/acme/} [Dostęp: 2026.12.15]},
}

@misc{traefik-plugins,
  key = {Traefik},
  author = {{Traefik Labs}},
  title = {{Extend Traefik}},
  howpublished = {Dokumentacja internetowa},
  note = {\url{https://doc.traefik.io/traefik/extend/extend-traefik/} [Dostęp: 2026.12.15]},
}
```
