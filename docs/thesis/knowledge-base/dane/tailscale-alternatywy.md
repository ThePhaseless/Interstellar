# Alternatywy dla Tailscale: sprawdzenie twierdzeń z rozdziału

Research 2026-12-13, cytaty sprawdzone curl na stronach źródłowych. ZeroTier i NetBird nigdy nie były w kodzie repo (`git log --all -G 'zerotier|netbird' -- . ':!docs'` pusty), więc powód zmiany ZeroTier → Tailscale nie jest zapisany. Ślady: WireGuard 1d516117 (2024-01-14) do 6f7927b (2024-07-14); pierwszy skrypt Tailscale 0d26a490 (2024-01-15); Tailscale SSH 5ebf4123 (2024-07-14).

## Cloudflare Tunnel + Cloudflare Access

- Prawda: przy publikowanych hostach HTTP Cloudflare działa jako reverse proxy, który „can be configured to decrypt all incoming requests” (<https://developers.cloudflare.com/fundamentals/concepts/how-cloudflare-works/>). W trybie WARP do sieci prywatnej odszyfrowanie HTTPS jest opcjonalne (<https://developers.cloudflare.com/cloudflare-one/traffic-policies/http-policies/tls-decryption/>).
- „Limity prędkości”: brak źródła; limity Tunnel to tylko liczby (1000 tuneli, 25 replik) (<https://developers.cloudflare.com/cloudflare-one/account-limits/>).
- Zamiast tego, prawdziwe: regulamin, „Cloudflare offers specific Paid Services (e.g., the Developer Platform, Images, and Stream) that you must use in order to serve video and other large files via the CDN” (<https://www.cloudflare.com/service-specific-terms-application-services/>), co dotyczy Jellyfina; limit wysyłki 100 MB na planie Free (<https://developers.cloudflare.com/support/troubleshooting/http-status-codes/4xx-client-error/error-413/>), co dotyczy Immicha i copyparty [że host Tunnel podlega tym regułom: wniosek].

## ZeroTier

- „Słabe zarządzanie dostępem”: częściowo nieprawda. Ma język reguł z tagami (<https://docs.zerotier.com/rules/>) i oficjalnego providera Terraform `zerotier/zerotier` (reguły jako kod).
- Prawda: reguły „stateless, meaning it lacks connection tracking” (<https://docs.zerotier.com/rules/>); brak odpowiednika Tailscale SSH (`Tailscale/policy.hujson:102-123`) i proxy API Kubernetesa (`Kubernetes/bootstrap/tailscale-operator/kustomization.yaml:20-21`) [brak: nie znaleziono w dokumentacji].
- Darmowy plan: „10 devices, one network” (<https://www.zerotier.com/pricing/>); tailnet ma 19 urządzeń (12 online, 2026-12-13) [że by się nie zmieścił: wniosek, cennik z dziś].
- ZeroTier Central to też hostowany kontroler, więc „brak własnego serwera” nie odróżnia go od Tailscale.

## NetBird

- „Mniejszy ekosystem i mniej narzędzi”: jako brak funkcji nieprawda. Ma providera Terraform `netbirdio/netbird`, operator Kubernetesa z proxy API (<https://docs.netbird.io/manage/integrations/kubernetes>), SSH (<https://docs.netbird.io/manage/peers/ssh>), darmowy plan do 5 użytkowników i 100 maszyn.
- Prawda: dojrzałość. Provider Terraform w wersji 0.0.11 (pierwsze wydanie 2025-05-09), CRD operatora `v1alpha1`; provider Tailscale v0.30.0.
