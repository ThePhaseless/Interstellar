# Dlaczego Cilium, a nie Calico z eBPF: argumenty obiektywne

Research 2026-12-13. Calico nigdy nie było w repo: `git log --all -i -S calico` i `--grep calico` poza `docs/thesis/` są puste, w PR #791 i #797 słowo „calico” nie pada. Poniższe to więc właściwości rozwiązania, a nie motyw autora. Porównanie z Calico Open Source 3.33 (najnowsze wydanie 2026-12-13) i Cilium 1.20.

## Argument mocny: jeden adres LoadBalancer dla wielu usług

- Cilium: „Services can share the same IP or set of IPs with other services. This is done by setting the lbipam.cilium.io/sharing-key annotation on the service.” (<https://docs.cilium.io/en/stable/network/lb-ipam/>, sekcja „Sharing Keys”, sprawdzone curl 2026-12-13).
- Calico OSS: strona o przydziale adresów LoadBalancer nie opisuje współdzielenia; o adresie wskazanym ręcznie: „The address must be available otherwise Calico will not be able to assign the address.” (<https://docs.tigera.io/calico/latest/networking/ipam/service-loadbalancer>, sprawdzone curl 2026-12-13). Kontroler w tagu v3.33.1 (`kube-controllers/pkg/controllers/loadbalancer/loadbalancer_controller.go`) przydziela każdy adres osobną alokacją IPAM na usługę i nie ma logiki współdzielenia.
- W repo: każdy serwer gry to osobna usługa, a wszystkie dzielą `192.168.1.13` przez `lbipam.cilium.io/sharing-key` (`Kubernetes/apps/pelican-k8s/values.yaml:33-35`).
- [wniosek] Na Calico OSS każdy serwer gry dostałby osobny adres. MetalLB współdzielenie ma, ale tylko przy `externalTrafficPolicy: Cluster`, gdzie kube-proxy ukrywa adres klienta (wiersz o MetalLB w [alternatywy-technologii.md](../alternatywy-technologii.md)); Cilium daje współdzielony adres i DSR naraz.
- Zastrzeżenie: brak współdzielenia w Calico wynika z dokumentacji i z kodu, nie z jawnego „nieobsługiwane”; nie testowano na żywym Calico.

## Argument słabszy: adres docelowy w logach przepływów

- Calico OSS 3.33, API logów przepływów (Goldmane): cel spoza klastra to tylko „"pub" for a public network, or "pvt" for a private network”, bez adresu IP (<https://raw.githubusercontent.com/projectcalico/calico/v3.33.1/goldmane/proto/api.proto>, linie 337 i 352). Pole `dest_ips` jest dopiero na gałęzi master. FelixConfiguration w OSS nie ma eksportu przepływów do pliku.
- Hubble podaje adres źródłowy i docelowy w każdym przepływie (`IP.source`, `IP.destination`) i eksportuje do pliku (<https://docs.cilium.io/en/stable/observability/hubble/configuration/export/>). Repo z tego korzysta: alert w `Kubernetes/bootstrap/observability/config/grafana-alerting.yaml` filtruje po `flow.IP.destination`, a pomiar ruchu wychodzącego do N1 potrzebuje adresów celu.
- [wniosek] Na Calico OSS 3.33 pomiar N1 dałby tylko „pub”. Dotyczy konkretnej wersji; upstream to uzupełnia, więc w tekście z wersją i datą.

## Nie są przewagą Ciliuma

- Przewodnik Talosa: Sidero ma też „Deploy Calico CNI” (<https://docs.siderolabs.com/kubernetes-guides/cni/deploy-calico>, tryby eBPF i NFTables).
- Nazwy DNS w przepływach: tu `l7Proxy: false`, więc Hubble pokazuje tylko adresy IP; Goldmane domen też nie ma.
- Operator Tailscale: strona zgodności wymienia Cilium tylko jako ograniczenie (<https://tailscale.com/docs/kubernetes-operator/reference/compatibility>).
- DSR i UDP: Calico ma `bpfExternalServiceMode: DSR`; dokumentacja nie mówi, że UDP jest wyłączony.
