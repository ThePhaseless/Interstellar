# Literatura do wersji minimum

Lista źródeł do wersji minimum ([README.md](README.md), §0), przypisana do wierszy „Literatura:” w przewodnikach po rozdziałach; numery części i akapitów w kolumnie „do czego” odpowiadają przewodnikom. Stan na 2026-12-11. Wersje w adresach i cytatach wskazują cytowane wydanie; w tekście pracy wersji nie podajesz ([README.md](README.md), §5). Cytujesz dopiero po przeczytaniu: status mówi, ile przeczytał research, a nie ty.

## Minimum: 14 pozycji

Status: „przeczytane w pełni” z zakresem w nawiasie, gdy przeczytano tylko rozdział albo README; „tylko streszczenie”; „wymaga lektury autora”, gdy research przeczytał tylko część tekstu (zakres w nawiasie). Tabela ma 15 wierszy, ale `nist-sp800-34` jest nieużywany (decyzja 2026-12-11, [README.md](README.md), §0); jego wpis BibTeX zostaje na wypadek powrotu. Cytaty są dosłowne, z angielskiego; w pracy dajesz własne tłumaczenie oznaczone jako tłumaczenie albo oryginał w cudzysłowie.

| klucz | do czego (rozdział, akapit lub pojęcie) | co cytować | status | link |
| --- | --- | --- | --- | --- |
| `roslan-2026` | [wstep.md](wstep.md) cz. 1 akapit 1: repatriacja jako zjawisko w firmach; cz. 3 akapit 1: definicja repatriacji, repatriacja częściowa, motywy | s. 410: „Cloud repatriation is the migration of workloads from public cloud to private, on-premises, and hybrid clouds.”; s. 410: „adopted a partial workload repatriation to gain economies of scale and have more control over important applications.”; s. 418: „organizations are progressively embracing the idea of selective repatriation, which moves only the latency-sensitive workloads on-premises” | przeczytane w pełni | [PDF (CC BY 4.0)](https://thesai.org/Downloads/Volume17No7/Paper_37-From_Cloud_to_On_Premises.pdf) |
| `grober-2023` | [wstep.md](wstep.md) cz. 1 akapit 1: chęć trzymania usług u siebie, definicja self-hostingu, prywatność jako motyw (razem z `grober-2024`, luka 4) | s. 2492, §2: „Self-hosting refers to running and maintaining services or software under one’s own control for personal or organizational use, rather than relying on shared services from third parties.”; s. 2496, §5.1: „Prominent motivational factors are privacy and autonomy, which often co-occur” | wymaga lektury autora (czytane: streszczenie, §1, §2, fragmenty §5.1 i §6.3) | [PDF](https://www.usenix.org/system/files/usenixsecurity23-grober.pdf) |
| `morris-iac-3` | [wstep.md](wstep.md) cz. 3 akapit 2: definicja IaC (książka); [implementacja.md](implementacja.md) cz. 1 akapit 1: odesłanie | s. 2: „A literal definition of Infrastructure as Code is the practice of provisioning and managing infrastructure using code rather than command-line tools or ClickOps GUIs.”; s. 3: „It is about applying the principles, practices, and tools of software engineering to infrastructure.”; s. 16: „Define everything as code.” | przeczytane w pełni (tylko rozdz. 1, bezpłatny fragment; reszta książki do lektury) | [rozdział 1, PDF](https://www.thoughtworks.com/content/dam/thoughtworks/documents/books/infra-as-code-3e-free-chapter.pdf) |
| `rahman-2019` | [wstep.md](wstep.md) cz. 3 akapit 2: druga, recenzowana definicja IaC | streszczenie: „Infrastructure as code (IaC) is the practice to automatically configure system dependencies and to provision local and remote instances.” (liczb z pracy nie cytować, nie sprawdzone) | tylko streszczenie | [DOI](https://doi.org/10.1016/j.infsof.2018.12.004) |
| `zajaczkowska-2025` | [wstep.md](wstep.md) cz. 3 akapit 2: dryf konfiguracji; [weryfikacja.md](weryfikacja.md) cz. 6 akapit 1: dryf w IaC | s. 37: „One of the primary concerns is configuration drift, which occurs when the actual infrastructure deviates from the IaC configuration due to manual changes or external updates, such as security patches.” | wymaga lektury autora (czytane: streszczenie, §1, §4) | [PDF (CC BY-NC-ND 4.0)](https://bibliotekanauki.pl/articles/64166690.pdf) |
| `opengitops-v1` | [wstep.md](wstep.md) cz. 3 akapit 3: definicja GitOps; [projekt.md](projekt.md) cz. 2 akapit 1, [technologie.md](technologie.md) cz. 3 akapit 6, [implementacja.md](implementacja.md) cz. 2 akapit 3: model pull, odesłanie; [weryfikacja.md](weryfikacja.md) cz. 6 akapity 1 i 4: ciągłe uzgadnianie | zasada 1: „A system managed by GitOps must have its desired state expressed declaratively.”; zasada 3: „Software agents automatically pull the desired state declarations from the source.”; zasada 4: „Software agents continuously observe actual system state and attempt to apply the desired state.” | przeczytane w pełni (PRINCIPLES.md i GLOSSARY.md, tag v1.0.0) | [PRINCIPLES.md v1.0.0](https://raw.githubusercontent.com/open-gitops/documents/v1.0.0/PRINCIPLES.md) |
| `nist-sp800-34` | nieużywany od 2026-12-11: odtwarzalność poza celem, definicji RTO i RPO nie ma w żadnym przewodniku ([README.md](README.md), §0, decyzja 3); nie przenoś do `bibliography.bib` | §3.2.1, s. 17: „RTO defines the maximum amount of time that a system resource can remain unavailable before there is an unacceptable impact on other system resources, supported mission/business processes, and the MTD.”; s. 17: „The RPO represents the point in time, prior to a disruption or system outage, to which mission/business process data can be recovered (given the most recent backup copy of the data) after an outage.” (w dodatkach B i G to samo z „must”) | przeczytane w pełni | [DOI](https://doi.org/10.6028/NIST.SP.800-34r1) |
| `krogh-dpbestflow` | [wstep.md](wstep.md) cz. 3 akapit 4: reguła 3-2-1 słowami autora; odesłania w [weryfikacja.md](weryfikacja.md) cz. 5 akapit 1 (inwentarz kopii), [projekt.md](projekt.md) cz. 4 akapit 2, [technologie.md](technologie.md) cz. 3 akapit 8, [podsumowanie.md](podsumowanie.md) cz. 3 akapit 3 | „We recommend keeping 3 copies of any important file (a primary and two backups)”; „We recommend having the files on 2 different media types (such as hard drive and optical media), to protect against different types of hazards.”; „1 copy should be stored offsite (or at least offline).” | przeczytane w pełni (kopia w Internet Archive z 20.11.2009) | [Wayback](https://web.archive.org/web/20091120012807/http://dpbestflow.org:80/backup/backup-overview) |
| `ruggiero-2012` | [wstep.md](wstep.md) cz. 3 akapit 4: 3-2-1 w poradniku instytucji (US-CERT), także dla użytkowników domowych | s. 1 i 5: „3 – Keep 3 copies of any important file: 1 primary and 2 backups.”, „2 – Keep the files on 2 different media types to protect against different types of hazards.”, „1 – Store 1 copy offsite (e.g., outside your home or business facility).” | przeczytane w pełni | [PDF](https://www.cisa.gov/sites/default/files/publications/data_backup_options.pdf) |
| `nist-sp800-207` | [technologie.md](technologie.md) cz. 3 akapit 9: definicja, dostęp według tożsamości, nie lokalizacji w sieci; [projekt.md](projekt.md) cz. 3 akapit 2: odesłanie i ograniczenie z s. 7 | §2, s. 4: „Zero trust (ZT) provides a collection of concepts and ideas designed to minimize uncertainty in enforcing accurate, least privilege per-request access decisions in information systems and services in the face of a network viewed as compromised.”; §2.1, s. 6: „All communication is secured regardless of network location.”; ograniczenie, §2.1, s. 7: „…not to anonymous public or consumer-facing business processes.” | przeczytane w pełni | [DOI](https://doi.org/10.6028/NIST.SP.800-207) |
| `sre-book` | [wstep.md](wstep.md) cz. 2 akapit 3: SLI i SLO przy progu dostępności; [weryfikacja.md](weryfikacja.md) cz. 3 akapit 1: SLO | rozdz. 4: „An SLI is a service level indicator—a carefully defined quantitative measure of some aspect of the level of service that is provided.”; „An SLO is a service level objective: a target value or range of values for a service level that is measured by an SLI.”; rozdz. 3: „a system with an availability target of 99.99% can be down for up to 52.56 minutes in a year and stay within its availability target” | przeczytane w pełni (rozdz. 3–4, wyd. 1) | [rozdz. 4](https://sre.google/sre-book/service-level-objectives/) |
| `sre-workbook` | [weryfikacja.md](weryfikacja.md) cz. 3 akapit 1: dostępność liczona z żądań; [technologie.md](technologie.md) cz. 4 akapit 1 (opcjonalnie) | rozdz. 2, „What to Measure: Using SLIs”: „we generally recommend treating the SLI as the ratio of two numbers: the number of good events divided by the total number of events.”; „Reliability Targets and Error Budgets”: „Our experience has shown that 100% reliability is the wrong target”; tab. 2-2: zapytanie PromQL na `http_requests_total` | przeczytane w pełni (rozdz. 2) | [rozdz. 2](https://sre.google/workbook/implementing-slos/) |
| `bhamm-lab` | [wstep.md](wstep.md) cz. 3 akapity 5–6: podobne rozwiązanie z najbliższym stosem (Proxmox, Talos, Argo CD) | README: „the primary goal is to guarantee that any component can be rebuilt from code.”; „Offsite replication to Cloudflare R2”; „Regular disaster recovery testing with test/prod cluster” | przeczytane w pełni (README) | [GitHub](https://github.com/blake-hamm/bhamm-lab) |
| `onedr0p-home-ops` | [wstep.md](wstep.md) cz. 3 akapit 5: kontrast (Flux), część usług zostaje w chmurze | README: „I try to follow Infrastructure as Code (IaC) and GitOps practices.”; „Most of my infrastructure and workloads are self-hosted, but I rely on the cloud for some key parts of my setup.” | przeczytane w pełni (README) | [GitHub](https://github.com/onedr0p/home-ops) |
| `pw-nazarewski-2018` | [wstep.md](wstep.md) cz. 3 akapit 5: praca dyplomowa o własnym klastrze (Kubespray, Ansible) jako przykład w literaturze | streszczenie (s. 3 PDF): „Celem pracy jest implementacja klastra Kubernetes w sieci komputerowej bazującej na maszynach bezdyskowych.” | tylko streszczenie (praca starsza niż 5 lat) | [GitHub](https://github.com/nazarewk/diskless-kubernetes-docs) |

## Dokumentacja narzędzi

Do [technologie.md](technologie.md) cz. 3. Status każdego wiersza: wymaga lektury autora, bo research przeczytał tylko sekcję podaną przy cytacie. Na akapit wystarczą 1–2 klucze; wiersze z „(alternatywa)” są potrzebne tylko wtedy, gdy piszesz o tej alternatywie.

| narzędzie (akapit) | klucz | co wspiera (cytat, sekcja) | link |
| --- | --- | --- | --- |
| Kubernetes (akapit 3, zamiast `kubernetes-docs`) | `kubernetes-overview` | konfiguracja deklaratywna, pętle sterowania: „…Kubernetes comprises a set of independent, composable control processes that continuously drive the current state towards the provided desired state.” (§ „What Kubernetes is not”) | [kubernetes.io](https://kubernetes.io/docs/concepts/overview/) |
| Proxmox VE (akapit 2) | `proxmox-intro` | KVM i LXC na jednym hoście, otwarte źródła: „For maximum flexibility, Proxmox VE provides two virtualization technologies—Kernel-based Virtual Machine (KVM) and Linux Containers (LXC).” (Introduction); licencja AGPL v3 | [pve.proxmox.com](https://pve.proxmox.com/pve-docs/chapter-pve-intro.html) |
| Talos (akapit 3) | `talos-what` | jedno deklaratywne API: „Talos is managed by a single, declarative gRPC API.” (§ „API managed”) | [docs.siderolabs.com](https://docs.siderolabs.com/talos/v1.14/overview/what-is-talos) |
| Talos (akapit 3, niezmienność) | `talos-philosophy` | obraz SquashFS, brak SSH: „…always runs from a SquashFS image, meaning that even if a directory is mounted to be writable, the image itself is never modified.” (§ „Immutable”); „We have no shell. We have no SSH.” (§ „Minimal”) | [docs.siderolabs.com](https://docs.siderolabs.com/talos/v1.14/learn-more/philosophy) |
| k3s (akapit 3, alternatywa) | `k3s-docs` | „K3s is a fully compliant Kubernetes distribution with the following enhancements:” (strona główna) | [docs.k3s.io](https://docs.k3s.io/) |
| Cilium (akapit 4) | `cilium-kpr` | zastępstwo kube-proxy i adres klienta: „Cilium’s eBPF kube-proxy replacement implements various options to avoid performing SNAT on NodePort requests where the client source IP address would otherwise be lost on its path to the service endpoint.” (§ „Client Source IP Preservation”) | [docs.cilium.io](https://docs.cilium.io/en/stable/network/kubernetes/kubeproxy-free/) |
| Cilium (akapit 4, eBPF) | `cilium-intro` | eBPF; polityka według tożsamości: „…based on service / pod / container identity (in contrast to IP address identification in traditional systems)…” (§ „Why Cilium & Hubble?”); Hubble (§ „What is Hubble?”) | [docs.cilium.io](https://docs.cilium.io/en/stable/overview/intro/) |
| Cilium (akapit 4, opcjonalnie) | `cilium-l2` | odpowiedzi ARP dla adresów LoadBalancer: „When used, this feature will respond to ARP/NDP queries for ExternalIPs and/or LoadBalancer IPs.”; funkcja oznaczona jako Beta | [docs.cilium.io](https://docs.cilium.io/en/stable/network/l2-announcements/) |
| Terraform (akapit 5) | `terraform-intro` | deklaratywność, plan przed zmianą, stan: „It also keeps track of your real infrastructure in a state file, which acts as a source of truth for your environment.” (§ „Track your infrastructure”) | [developer.hashicorp.com](https://developer.hashicorp.com/terraform/intro) |
| Terraform (akapit 5, licencja) | `terraform-license` | zmiana licencji na BUSL: „Licensed Work: Terraform Version 1.6.0 or later.” (nagłówek pliku) | [LICENSE](https://raw.githubusercontent.com/hashicorp/terraform/main/LICENSE) |
| OpenTofu (akapit 5, alternatywa) | `opentofu-backends` | lista wbudowanych backendów bez `oci` (stan na 2026-12-11; brak zdania do cytowania, tylko lista) | [opentofu.org](https://opentofu.org/docs/language/settings/backends/configuration/) |
| Argo CD (akapit 6) | `argocd-docs` | kontroler porównuje stan z gitem: „Argo CD is implemented as a Kubernetes controller which continuously monitors running applications and compares the current, live state against the desired target state (as specified in the Git repo).” (§ „Architecture”) | [argo-cd.readthedocs.io](https://argo-cd.readthedocs.io/en/stable/) |
| Argo CD (akapit 6, alternatywa „push z CI”) | `argocd-auto-sync` | „A benefit of automatic sync is that CI/CD pipelines no longer need direct access to the Argo CD API server to perform the deployment.” (§ „Automated Sync Policy”); usuwanie i samonaprawa domyślnie wyłączone (§ „Automatic Pruning”, § „Automatic Self-Healing”) | [argo-cd.readthedocs.io](https://argo-cd.readthedocs.io/en/stable/user-guide/auto_sync/) |
| ESO (akapit 7) | `eso-docs` | „The goal of External Secrets Operator is to synchronize secrets from external APIs into Kubernetes.” | [external-secrets.io](https://external-secrets.io/latest/) |
| ESO + Bitwarden (akapit 7) | `eso-bitwarden` | oficjalny dostawca, wymaga osobnej usługi: „This service is the Bitwarden SDK Server.” (§ Prerequisites) | [external-secrets.io](https://external-secrets.io/latest/provider/bitwarden-secrets-manager/) |
| Bitwarden SM (akapit 7) | `bitwarden-sm` | szyfrowanie po stronie klienta: „All encryption and decryption of secrets data is done client-side, meaning no sensitive data ever hits our servers unencrypted.”; konta maszynowe | [bitwarden.com](https://bitwarden.com/help/secrets-manager-overview/) |
| SOPS (akapit 7, alternatywa) | `sops-docs` | zaszyfrowane pliki w repozytorium: „SOPS is an editor of encrypted files…” (początek strony) | [getsops.io](https://getsops.io/docs/) |
| Borg (akapit 8) | `borg-docs` | deduplikacja, szyfrowanie z uwierzytelnieniem, niezaufany cel: „The authenticated encryption technique makes it suitable for backups to not fully trusted targets.” (§ „What is BorgBackup?”); „Data is encrypted client-side.” | [borgbackup.readthedocs.io](https://borgbackup.readthedocs.io/en/stable/) |
| Longhorn (akapit 8, alternatywa) | `longhorn-concepts` | kopie przyrostowe, deduplikacja bloków 2 MB w obrębie wolumenu (§ 3.1 „How Backups Work”); przeczy powodowi z repozytorium, patrz Luki | [longhorn.io](https://longhorn.io/docs/1.13.0/concepts/) |
| Tailscale (akapit 9) | `tailscale-how` | WireGuard, siatka: „The data plane is a mesh.” (§ „The control plane: key exchange and coordination”) | [tailscale.com](https://tailscale.com/blog/how-tailscale-works) |
| Tailscale (akapit 9, ACL) | `tailscale-acl` | „Both methods follow a deny-by-default principle and are defined in the tailnet policy file using a declarative huJSON syntax.” | [tailscale.com](https://tailscale.com/docs/features/access-control/acls) |
| Authentik (akapit 9) | `authentik-proxy` | forward-auth dla aplikacji bez OIDC: „The proxy provider protects applications that do not support native authentication protocols such as OIDC, SAML, or LDAP.” | [docs.goauthentik.io](https://docs.goauthentik.io/add-secure-apps/providers/proxy/) |

Do akapitu 6 dochodzi `opengitops-v1`, do akapitu 9 `nist-sp800-207` (oba w tabeli wyżej).

## Luki

1. Reguła 3-2-1 nie ma źródła normowego: NIST i ENISA nic nie dały, zostają poradniki instytucji i tekst Krogha. Książki Krogha (*The DAM Book*, wyd. 2, 2009, s. 207, na którą powołuje się US-CERT) nikt nie przeczytał; O'Reilly zwraca 403. Brzmienia różnią się w punkcie „2”: dwa typy nośników (Krogh, US-CERT), dwa urządzenia (NCSC), „hard drive and the cloud” (CISA). Krogh dopuszcza kopię „offsite (or at least offline)”. NCSC pisze, że reguła nie wymaga kopii offline ([NCSC 2019](https://www.ncsc.gov.uk/blog-post/offline-backups-in-an-online-world), wpis `ncsc-2019` niżej). Zrób: wybierz brzmienie, które sprawdzasz w inwentarzu kopii ([weryfikacja.md](weryfikacja.md) cz. 5 akapit 1), i podaj, czyje to brzmienie; od niego zależy wynik (2-2-1 albo 2-1-1).
2. Książki. W tabeli są trzy: Morris (przeczytany tylko rozdz. 1), SRE Book i SRE Workbook (online, bez numerów stron, więc cytujesz rozdział i podrozdział). Zrób: resztę Morrisa przeczytaj z biblioteki SGGW. Gdyby zabrakło książek, *Building Secure and Reliable Systems* jest legalnie za darmo (CC BY 4.0); research przeczytał rozdz. 5 (zero trust), 9 (kopie) i 14 (konfiguracja jako kod), wpis `bsrs-2020` niżej.
3. Repatriacja częściowa nie ma recenzowanej definicji. Roslan i in. podają tylko przykłady („partial”, „selective”). Grabski i Schmidt 2025 mówią o „retained cloud environments”; przeczytano tylko streszczenie, PDF jest w wolnym dostępie, ale automat dostał stronę weryfikacji przeglądarki ([DOI](https://doi.org/10.24251/HICSS.2025.713), wpis `grabski-schmidt-2025` niżej, bez zakresu stron). Zrób: pobierz w przeglądarce i przeczytaj albo pisz o repatriacji częściowej tylko na przykładach z Roslana.
4. Gröber 2023 i Gröber 2024 nie zgadzają się co do prywatności jako motywu. Praca z 2024 r. (s. 6057, streszczenie): „we find that self-hosters are not more privacy-sensitive than the general population.” Zrób: jeśli piszesz o prywatności jako motywie, cytuj obie (wpis `grober-2024` niżej, przeczytane tylko streszczenie).
5. Beetz, Harrer 2022 (`beetz-harrer-2022` w [03-przeglad-literatury.md](zrodla/03-przeglad-literatury.md)) to jedyne recenzowane źródło o GitOps, ale pełnego tekstu nie ma w wolnym dostępie, a model push/pull nie został sprawdzony. Zrób: biblioteka SGGW (IEEE Software); do tego czasu GitOps tylko z OpenGitOps.
6. Bez źródła zostały te miejsca:
   - [wstep.md](wstep.md) cz. 1 akapit 2, „snowflake server”: kandydat `fowler-snowflake` w [03-przeglad-literatury.md](zrodla/03-przeglad-literatury.md), sprawdzony 2026-12-08, dziś nie;
   - [technologie.md](technologie.md) cz. 1 akapit 3, wymagania funkcjonalne i niefunkcjonalne: potrzebny podręcznik inżynierii oprogramowania, żadnego nie sprawdzono;
   - [technologie.md](technologie.md) cz. 3 akapit 2, hypervisor typu 1: nie znaleziono strony do cytowania, `proxmox-intro` mówi tylko o KVM i LXC;
   - [technologie.md](technologie.md) cz. 3 akapit 3, definicja niezmiennej infrastruktury: `talos-philosophy` opisuje tylko Talosa; kandydaci `morris-immutable` i `fowler-phoenix` w [03-przeglad-literatury.md](zrodla/03-przeglad-literatury.md), dziś niesprawdzone;
   - [technologie.md](technologie.md) cz. 3 akapit 5, komunikat o zmianie licencji: blog HashiCorp zwrócił 429, stąd plik LICENSE; manifest OpenTofu jest stroną stronniczą i nie ma wpisu;
   - [weryfikacja.md](weryfikacja.md) cz. 1 akapit 1, testowanie niezawodności: z SRE Book przeczytano tylko rozdz. 3–4;
   - [weryfikacja.md](weryfikacja.md) cz. 2 akapit 1, suwerenność danych i inwentarz przepływu danych: w tej liście brak źródła; kandydaci (RODO, `nist-privacy-framework`) w [03-przeglad-literatury.md](zrodla/03-przeglad-literatury.md), temat 12, do sprawdzenia;
   - [weryfikacja.md](weryfikacja.md) cz. 3 akapit 3, SLA usługi chmurowej: nic nie pobrano;
   - [koszty.md](koszty.md) wszystkie cztery wiersze: TCO (kandydaci `walker-2009`, `kashef-altmann-2012` w [03-przeglad-literatury.md](zrodla/03-przeglad-literatury.md), dziś niesprawdzone), taryfa URE, cennik Hetzner Storage Box, kurs NBP, cenniki subskrypcji; pobierasz je sam z datą dostępu;
   - [implementacja.md](implementacja.md) cz. 4 akapit 1: `\cite{mise}` stoi w `chapters/implementacja.md` (wiersz 89), a w `bibliography.bib` nie ma klucza `mise`; strony mise nikt nie pobrał.
7. Longhorn a Borg ([technologie.md](technologie.md) cz. 3 akapit 8). Commit `59a11a8` uzasadnia Borga tym, że kopie Longhorna „store full volume data per backup”. Dokumentacja Longhorna (§ 3.1, wydanie z adresu w tabeli) mówi, że kopie są przyrostowe. Dokumentacja potwierdza inną różnicę: Longhorn deduplikuje stałe bloki 2 MB w jednym wolumenie, Borg porównuje fragmenty w całym repozytorium. Zrób: nie pisz powodu z commita; jeśli zostaje Longhorn jako alternatywa, opieraj się na tej różnicy.
8. OpenTofu bez backendu `oci` to fakt z listy z 2026-12-11, nie zapisany w repo motyw. Powodów odrzucenia OpenTofu, SOPS i ograniczania dostępu po IP dokumentacja nie rozstrzyga. Zrób: odpowiedz jako autor, potem dobierz cytat.
9. Liczba pozycji. [DOD] zaleca 15–20 pozycji, a [README.md](README.md) §5 wymaga cytowania przy każdym twierdzeniu o narzędziu. 14 używanych pozycji z tabeli głównej i 22 strony dokumentacji to 36 wpisów. Zrób: w każdym akapicie technologii zostaw pierwszy klucz z wiersza narzędzia, resztę tylko pod konkretne zdanie; wychodzi ok. 22–24 wpisów.
10. Polskie źródła recenzowane. O GitOps i repatriacji nie znaleziono polskiego artykułu. W tabeli są Zajączkowska 2025 (artykuł po angielsku z polskiej uczelni) i Nazarewski 2018 (PW). Do akapitu o Cilium pasuje Miziński, Przyłucki 2025, JCSI, porównanie iptables i eBPF, polskie streszczenie ([DOI](https://doi.org/10.35784/jcsi.7110)); wpisu tu nie ma, research go przeczytał częściowo.

## Do usunięcia z bibliography.bib

Żaden z tych kluczy nie jest cytowany w `chapters/` ani w `main.tex` (sprawdzone 2026-12-11).

| klucz | ocena | zamiennik |
| --- | --- | --- |
| `devops-directive-terraform` | kurs komercyjny bez autora i daty, nie źródło pierwotne | `terraform-intro` |
| `devops-directive-kubernetes` | jak wyżej | `kubernetes-overview` |
| `kubernetes-docs` | strona z samouczkami, nie wspiera żadnego twierdzenia | `kubernetes-overview` |
| `github-actions-quickstart` | nie należy do żadnego akapitu minimum; adres przekierowuje na `/en/actions/get-started/quickstart` | usunąć, chyba że cytujesz CI |
| `ansible-getting-started` | nie należy do żadnego akapitu minimum; adres przekierowuje na `https://docs.ansible.com/projects/ansible/latest/getting_started/index.html` | usunąć albo poprawić adres |

## Wpisy BibTeX

Format jak w [03-przeglad-literatury.md](zrodla/03-przeglad-literatury.md) i [`SGGW-thesis.bst`](../SGGW-thesis.bst). Wpisy, które już są w pliku 03, skopiowano bez zmian, z datą dostępu 2026.12.08. Przy przenoszeniu do `bibliography.bib` zmień ją na 2026.12.11, bo tego dnia źródła sprawdzono ponownie. Research proponuje trzy poprawki do tych wpisów: `morris-iac-3` z podtytułem *Designing and Delivering Dynamic Systems for the Cloud Age* i adresem darmowego rozdziału w `note`, `opengitops-v1` z adresem PRINCIPLES.md w tagu v1.0.0 zamiast opengitops.dev, `bhamm-lab` z adresem Codeberg (źródło prawdy, GitHub jest kopią). Wpisy pod `% Luki` dodajesz tylko po decyzji z sekcji Luki.

```bibtex
% Z pliku 03, bez zmian
@article{roslan-2026,
  key = {Roslan2026},
  author = {Roslan, Amzari Mohd and Ali, Fazlina Mohd and Qamar, Faizan and Zaabar, Liyana Safra and Yunus, Nur Arzilawati Md},
  title = {{From Cloud to On-Premises: A Systematic Review of Cloud Repatriation Drivers, Strategies, and Governance Challenges}},
  journal = {International Journal of Advanced Computer Science and Applications},
  volume = {17},
  number = {7},
  pages = {410--423},
  year = {2026},
  doi = {10.14569/IJACSA.2026.0170737},
}

@article{rahman-2019,
  key = {Rahman2019},
  author = {Rahman, Akond and Mahdavi-Hezaveh, Rezvan and Williams, Laurie},
  title = {{A systematic mapping study of infrastructure as code research}},
  journal = {Information and Software Technology},
  volume = {108},
  pages = {65--77},
  year = {2019},
  doi = {10.1016/j.infsof.2018.12.004},
}

@book{morris-iac-3,
  key = {Morris2025},
  author = {Morris, Kief},
  title = {{Infrastructure as Code}},
  edition = {3},
  publisher = {O'Reilly Media},
  address = {Sebastopol, CA},
  year = {2025},
  note = {ISBN 978-1-098-15035-8},
}

@misc{opengitops-v1,
  key = {OpenGitOps2021},
  author = {{OpenGitOps}},
  title = {{GitOps Principles v1.0.0}},
  howpublished = {specyfikacja, tag v1.0.0, 8.10.2021},
  year = {2021},
  note = {\url{https://opengitops.dev/} [Dostęp: 2026.12.08]},
}

@techreport{nist-sp800-34,
  key = {Swanson2010},
  author = {Swanson, Marianne and Bowen, Pauline and Phillips, Amy Wohl and Gallup, Dean and Lynes, David},
  title = {{Contingency Planning Guide for Federal Information Systems}},
  institution = {National Institute of Standards and Technology},
  type = {NIST Special Publication},
  number = {800-34 Rev. 1},
  address = {Gaithersburg, MD},
  year = {2010},
  doi = {10.6028/NIST.SP.800-34r1},
}

@misc{ruggiero-2012,
  key = {Ruggiero2012},
  author = {Ruggiero, Paul and Heckathorn, Matthew A.},
  title = {{Data Backup Options}},
  howpublished = {US-CERT, Carnegie Mellon University},
  year = {2012},
  note = {\url{https://www.cisa.gov/sites/default/files/publications/data_backup_options.pdf} [Dostęp: 2026.12.08]},
}

@techreport{nist-sp800-207,
  key = {Rose2020},
  author = {Rose, Scott and Borchert, Oliver and Mitchell, Stu and Connelly, Sean},
  title = {{Zero Trust Architecture}},
  institution = {National Institute of Standards and Technology},
  type = {NIST Special Publication},
  number = {800-207},
  address = {Gaithersburg, MD},
  year = {2020},
  doi = {10.6028/NIST.SP.800-207},
}

@book{sre-book,
  key = {Beyer2016},
  editor = {Beyer, Betsy and Jones, Chris and Petoff, Jennifer and Murphy, Niall Richard},
  title = {{Site Reliability Engineering: How Google Runs Production Systems}},
  publisher = {O'Reilly Media},
  address = {Sebastopol, CA},
  year = {2016},
  note = {ISBN 978-1-491-92912-4; wersja online: \url{https://sre.google/sre-book/table-of-contents/} [Dostęp: 2026.12.08]},
}

@misc{bhamm-lab,
  key = {BhammLab},
  author = {{blake-hamm}},
  title = {{bhamm-lab}},
  howpublished = {repozytorium GitHub, licencja BSD-3-Clause},
  note = {\url{https://github.com/blake-hamm/bhamm-lab} [Dostęp: 2026.12.08]},
}

@misc{onedr0p-home-ops,
  key = {Onedr0pHomeOps},
  author = {{onedr0p}},
  title = {{home-ops}},
  howpublished = {repozytorium GitHub, licencja WTFPL},
  note = {\url{https://github.com/onedr0p/home-ops} [Dostęp: 2026.12.08]},
}

@mastersthesis{pw-nazarewski-2018,
  key = {Nazarewski2018},
  author = {Nazarewski, Krzysztof},
  title = {{Implementacja i testy wydajności środowiska Kubernetes na maszynach bezdyskowych}},
  type = {Praca inżynierska},
  school = {Politechnika Warszawska, Wydział Elektryczny},
  address = {Warszawa},
  year = {2018},
  note = {\url{https://github.com/nazarewk/diskless-kubernetes-docs} [Dostęp: 2026.12.08]},
}

% Nowe: pojęcia
@inproceedings{grober-2023,
  key = {Grober2023},
  author = {Gr{\"o}ber, Lea and Mrowczynski, Rafael and Vijay, Nimisha and Muller, Daphne A. and Dabrowski, Adrian and Krombholz, Katharina},
  title = {{To Cloud or not to Cloud: A Qualitative Study on Self-Hosters' Motivation, Operation, and Security Mindset}},
  booktitle = {32nd USENIX Security Symposium (USENIX Security 23)},
  publisher = {USENIX Association},
  address = {Anaheim, CA},
  pages = {2491--2508},
  year = {2023},
  note = {\url{https://www.usenix.org/conference/usenixsecurity23/presentation/grober} [Dostęp: 2026.12.11]},
}

@article{zajaczkowska-2025,
  key = {Zajaczkowska2025},
  author = {Zaj{\k{a}}czkowska, Patrycja},
  title = {{Modern Application Lifecycle Management Approaches}},
  journal = {Studia Informatica. Systems and Information Technology},
  volume = {32},
  number = {1},
  pages = {31--45},
  year = {2025},
  doi = {10.34739/si.2025.32.03},
}

@misc{krogh-dpbestflow,
  key = {KroghDpBestflow},
  author = {Krogh, Peter},
  title = {{Backup Overview}},
  howpublished = {dpBestflow, American Society of Media Photographers; kopia w Internet Archive z 20.11.2009},
  note = {\url{https://web.archive.org/web/20091120012807/http://dpbestflow.org:80/backup/backup-overview} [Dostęp: 2026.12.11]},
}

@book{sre-workbook,
  key = {Beyer2018},
  editor = {Beyer, Betsy and Murphy, Niall Richard and Rensin, David K. and Kawahara, Kent and Thorne, Stephen},
  title = {{The Site Reliability Workbook: Practical Ways to Implement SRE}},
  publisher = {O'Reilly Media},
  address = {Sebastopol, CA},
  year = {2018},
  note = {ISBN 978-1-492-02950-2; wersja online na licencji CC BY-NC-ND 4.0: \url{https://sre.google/workbook/table-of-contents/} [Dostęp: 2026.12.11]},
}

% Nowe: dokumentacja narzędzi
@misc{kubernetes-overview,
  key = {KubernetesOverview},
  author = {{The Kubernetes Authors}},
  title = {{Overview}},
  howpublished = {Dokumentacja internetowa},
  note = {\url{https://kubernetes.io/docs/concepts/overview/} [Dostęp: 2026.12.11]},
}

@misc{proxmox-intro,
  key = {ProxmoxIntro},
  author = {{Proxmox Server Solutions GmbH}},
  title = {{Proxmox VE Administration Guide: Introduction}},
  howpublished = {Dokumentacja internetowa, wersja 9.3.1},
  year = {2026},
  note = {\url{https://pve.proxmox.com/pve-docs/chapter-pve-intro.html} [Dostęp: 2026.12.11]},
}

@misc{talos-what,
  key = {TalosWhat},
  author = {{Sidero Labs}},
  title = {{What is Talos Linux?}},
  howpublished = {Dokumentacja internetowa, Talos v1.14},
  note = {\url{https://docs.siderolabs.com/talos/v1.14/overview/what-is-talos} [Dostęp: 2026.12.11]},
}

@misc{talos-philosophy,
  key = {TalosPhilosophy},
  author = {{Sidero Labs}},
  title = {{Philosophy}},
  howpublished = {Dokumentacja internetowa, Talos v1.14},
  note = {\url{https://docs.siderolabs.com/talos/v1.14/learn-more/philosophy} [Dostęp: 2026.12.11]},
}

@misc{k3s-docs,
  key = {K3sDocs},
  author = {{K3s Project Authors}},
  title = {{K3s - Lightweight Kubernetes}},
  howpublished = {Dokumentacja internetowa},
  note = {\url{https://docs.k3s.io/} [Dostęp: 2026.12.11]},
}

@misc{cilium-kpr,
  key = {CiliumKPR},
  author = {{Cilium Authors}},
  title = {{Kubernetes Without kube-proxy}},
  howpublished = {Dokumentacja internetowa, Cilium 1.20},
  note = {\url{https://docs.cilium.io/en/stable/network/kubernetes/kubeproxy-free/} [Dostęp: 2026.12.11]},
}

@misc{cilium-intro,
  key = {CiliumIntro},
  author = {{Cilium Authors}},
  title = {{Introduction to Cilium \& Hubble}},
  howpublished = {Dokumentacja internetowa, Cilium 1.20},
  note = {\url{https://docs.cilium.io/en/stable/overview/intro/} [Dostęp: 2026.12.11]},
}

@misc{cilium-l2,
  key = {CiliumL2},
  author = {{Cilium Authors}},
  title = {{L2 Announcements / L2 Aware LB (Beta)}},
  howpublished = {Dokumentacja internetowa, Cilium 1.20},
  note = {\url{https://docs.cilium.io/en/stable/network/l2-announcements/} [Dostęp: 2026.12.11]},
}

@misc{terraform-intro,
  key = {TerraformIntro},
  author = {{HashiCorp}},
  title = {{What is Terraform?}},
  howpublished = {Dokumentacja internetowa},
  note = {\url{https://developer.hashicorp.com/terraform/intro} [Dostęp: 2026.12.11]},
}

@misc{terraform-license,
  key = {TerraformLicense},
  author = {{HashiCorp}},
  title = {{Terraform: LICENSE (Business Source License 1.1)}},
  howpublished = {Plik licencji w repozytorium hashicorp/terraform},
  note = {\url{https://raw.githubusercontent.com/hashicorp/terraform/main/LICENSE} [Dostęp: 2026.12.11]},
}

@misc{opentofu-backends,
  key = {OpenTofuBackends},
  author = {{OpenTofu}},
  title = {{Backend Configuration}},
  howpublished = {Dokumentacja internetowa},
  note = {\url{https://opentofu.org/docs/language/settings/backends/configuration/} [Dostęp: 2026.12.11]},
}

@misc{argocd-docs,
  key = {ArgoCDDocs},
  author = {{Argo Project}},
  title = {{Argo CD - Declarative GitOps CD for Kubernetes}},
  howpublished = {Dokumentacja internetowa},
  note = {\url{https://argo-cd.readthedocs.io/en/stable/} [Dostęp: 2026.12.11]},
}

@misc{argocd-auto-sync,
  key = {ArgoCDAutoSync},
  author = {{Argo Project}},
  title = {{Automated Sync Policy}},
  howpublished = {Dokumentacja internetowa},
  note = {\url{https://argo-cd.readthedocs.io/en/stable/user-guide/auto_sync/} [Dostęp: 2026.12.11]},
}

@misc{eso-docs,
  key = {ESODocs},
  author = {{The external-secrets Authors}},
  title = {{External Secrets Operator: Introduction}},
  howpublished = {Dokumentacja internetowa},
  note = {\url{https://external-secrets.io/latest/} [Dostęp: 2026.12.11]},
}

@misc{eso-bitwarden,
  key = {ESOBitwarden},
  author = {{The external-secrets Authors}},
  title = {{Bitwarden Secrets Manager Provider}},
  howpublished = {Dokumentacja internetowa},
  note = {\url{https://external-secrets.io/latest/provider/bitwarden-secrets-manager/} [Dostęp: 2026.12.11]},
}

@misc{bitwarden-sm,
  key = {BitwardenSM},
  author = {{Bitwarden, Inc.}},
  title = {{Secrets Manager Overview}},
  howpublished = {Dokumentacja internetowa},
  note = {\url{https://bitwarden.com/help/secrets-manager-overview/} [Dostęp: 2026.12.11]},
}

@misc{sops-docs,
  key = {SOPSDocs},
  author = {{SOPS Authors}},
  title = {{SOPS: Secrets OPerationS}},
  howpublished = {Dokumentacja internetowa},
  note = {\url{https://getsops.io/docs/} [Dostęp: 2026.12.11]},
}

@misc{borg-docs,
  key = {BorgDocs},
  author = {{The Borg Collective}},
  title = {{Borg Documentation: What is BorgBackup?}},
  howpublished = {Dokumentacja internetowa, wersja 1.4.5},
  note = {\url{https://borgbackup.readthedocs.io/en/stable/} [Dostęp: 2026.12.11]},
}

@misc{longhorn-concepts,
  key = {LonghornConcepts},
  author = {{The Longhorn Authors}},
  title = {{Architecture and Concepts}},
  howpublished = {Dokumentacja internetowa, Longhorn 1.13.0},
  note = {\url{https://longhorn.io/docs/1.13.0/concepts/} [Dostęp: 2026.12.11]},
}

@misc{tailscale-how,
  key = {Pennarun2020},
  author = {Pennarun, Avery},
  title = {{How Tailscale works}},
  howpublished = {Blog Tailscale, 20.03.2020},
  year = {2020},
  note = {\url{https://tailscale.com/blog/how-tailscale-works} [Dostęp: 2026.12.11]},
}

@misc{tailscale-acl,
  key = {TailscaleACL},
  author = {{Tailscale Inc.}},
  title = {{Manage permissions using ACLs}},
  howpublished = {Dokumentacja internetowa},
  note = {\url{https://tailscale.com/docs/features/access-control/acls} [Dostęp: 2026.12.11]},
}

@misc{authentik-proxy,
  key = {AuthentikProxy},
  author = {{Authentik Security Inc.}},
  title = {{Proxy provider}},
  howpublished = {Dokumentacja internetowa},
  note = {\url{https://docs.goauthentik.io/add-secure-apps/providers/proxy/} [Dostęp: 2026.12.11]},
}

% Luki: dodać tylko po decyzji z sekcji Luki
@misc{ncsc-2019,
  key = {NCSC2019},
  author = {{National Cyber Security Centre}},
  title = {{Offline backups in an online world}},
  howpublished = {blog NCSC, 13.08.2019, autor: James L},
  year = {2019},
  note = {\url{https://www.ncsc.gov.uk/blog-post/offline-backups-in-an-online-world} [Dostęp: 2026.12.11]},
}

@book{bsrs-2020,
  key = {Adkins2020},
  author = {Adkins, Heather and Beyer, Betsy and Blankinship, Paul and Lewandowski, Piotr and Oprea, Ana and Stubblefield, Adam},
  title = {{Building Secure and Reliable Systems: Best Practices for Designing, Implementing, and Maintaining Systems}},
  publisher = {O'Reilly Media},
  address = {Sebastopol, CA},
  year = {2020},
  note = {ISBN 978-1-492-08312-2; wersja online na licencji CC BY 4.0: \url{https://google.github.io/building-secure-and-reliable-systems/raw/toc.html} [Dostęp: 2026.12.11]},
}

@inproceedings{grabski-schmidt-2025,
  key = {Grabski2025},
  author = {Grabski, Severin and Schmidt, Pamela},
  title = {{Multi-Cloud Environments and Governance: Repatriation or Expansion?}},
  booktitle = {Proceedings of the 58th Hawaii International Conference on System Sciences},
  year = {2025},
  doi = {10.24251/HICSS.2025.713},
  note = {ISBN 978-0-9981331-8-8; licencja CC BY-NC-ND 4.0},
}

@inproceedings{grober-2024,
  key = {Grober2024},
  author = {Gr{\"o}ber, Lea and Lenau, Simon and Weil, Rebecca and Groben, Elena and Schilling, Michael and Krombholz, Katharina},
  title = {{Towards Privacy and Security in Private Clouds: A Representative Survey on the Prevalence of Private Hosting and Administrator Characteristics}},
  booktitle = {33rd USENIX Security Symposium (USENIX Security 24)},
  publisher = {USENIX Association},
  address = {Philadelphia, PA},
  pages = {6057--6074},
  year = {2024},
  note = {\url{https://www.usenix.org/system/files/usenixsecurity24-grober-private-clouds.pdf} [Dostęp: 2026.12.11]},
}
```
