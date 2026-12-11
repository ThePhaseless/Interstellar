# Przewodnik: chapters/podsumowanie.md

Rola: każdy cel szczegółowy z `wstep.md` → osiągnięty albo nie, na podstawie `odtwarzanie.md` i `koszty.md`; 2–3 ograniczenia; 2–3 kierunki dalszych prac. Bez nowych faktów, tylko odesłanie i ocena.
Budżet: około 550 słów (350 + 100 + 100), 30–35 zdań; cel obejmuje odtwarzalność od zera, prywatność i koszt (decyzja 2026-12-11, [README.md](README.md), sekcja 0).
Kiedy pisać: po `odtwarzanie.md` i `koszty.md`, przed resztą `wstep.md` (tydzień 6).
Literatura: klucze z [literatura.md](literatura.md); cytujesz po przeczytaniu.

Oznaczenia: [wniosek] — rozumowanie, nie pomiar; [nieznane] — nikt tego nie podaje; [pytanie do autora].

## Część 1: cele szczegółowe a wyniki (~350 słów)

Nazwy wierszy przepisz słowo w słowo z celów w `wstep.md` (zakres: [wstep.md](wstep.md), pytania 5–7).

### Akapit 1: cel główny w skrócie (3 zdania, ~50 słów)
- Powiedz: cel główny słowami ze wstępu → ocena ogólna → zapowiedź tabeli.
- Fakty: kolejność cech: prywatność → odtwarzalność → dostępność i trwałość → bezpieczeństwo dostępu; koszt ≤ 2 × subskrypcje ([02-cel-i-zakres.md](02-cel-i-zakres.md), „Ustalenia autora”).
- Nie pisz: streszczenia rozdziałów; „w pełni osiągnięty”, gdy wiersz ma „nie zmierzono”.

### Akapit 2: odtwarzalność od zera (3–4 zdania, ~60 słów)
- Powiedz: wariant (S1/S2), data → RTO + kroki ręczne → ocena wobec progu → główne źródło kroków ręcznych.
- Fakty: progi RTO i kroków nieustalone ([07-weryfikacja.md](07-weryfikacja.md), „Od ciebie” pkt 1); wynik: [do uzupełnienia z `odtwarzanie.md`].
- Nie pisz: „odtwarzalna od zera” po S1 bez zastrzeżenia (jeden węzeł, nie klaster).
- Decyzja: S1 czy S2 (rekomendacja S2) i okno przestoju [pytanie do autora].

### Akapit 3: zgodność z gitem (2–3 zdania, ~40 słów)
- Powiedz: plan Terraformu bez zmian + app-of-apps zsynchronizowane → ocena.
- Fakty: `terraform plan -detailed-exitcode` w CI ([`terraform.yaml`](../../../.github/workflows/terraform.yaml)); `selfHeal`, `prune` ([`app-of-apps.yaml`](../../../Kubernetes/bootstrap/argocd/app-of-apps.yaml)); wynik: [do uzupełnienia z `odtwarzanie.md`].
- Nie pisz: dryfu jako dowodu odbudowy.

### Akapit 4: dostępność (3 zdania, ~45 słów)
- Powiedz: % za okres → próg → luki i okno testu odbudowy.
- Fakty: metryki Traefika w Mimirze, retencja 90 dni ([`mimir.yaml`](../../../Kubernetes/bootstrap/observability/config/mimir.yaml)); SLO nieustalone; wynik: [do uzupełnienia z `odtwarzanie.md`].
- Nie pisz: „wysoka dostępność” bez liczby i progu.
- Decyzja: próg SLO czy wynik bez wartości docelowej [pytanie do autora].

### Akapit 5: awarie z historii (3 zdania, ~45 słów)
- Powiedz: 2–3 awarie z `odtwarzanie.md` → naprawione kodem czy ręcznie → historia nie mierzy przestoju.
- Fakty: kubelet 2026-08-19 ([`59abe12`](https://github.com/ThePhaseless/Interstellar/commit/59abe12)); pula DHCP w routerze, ręcznie ([`9903e08`](https://github.com/ThePhaseless/Interstellar/commit/9903e08)); CrowdSec 3,5 dnia bez logu ([`f2d78ea`](https://github.com/ThePhaseless/Interstellar/commit/f2d78ea)).
- Nie pisz: RTO z historii; awarii spoza `odtwarzanie.md`.

### Akapit 6: prywatność (3 zdania, ~45 słów)
- Powiedz: kategorie jawne / szyfrogram / metadane dla stron trzecich → ocena wobec kryterium.
- Fakty: inwentarz z repo gotowy, pomiar ruchu niewykonany ([07-weryfikacja.md](07-weryfikacja.md), temat 1); wynik: [do uzupełnienia z `odtwarzanie.md`].
- Nie pisz: „prywatność spełniona” bez kryterium; [wniosek] jako pomiaru.
- Decyzja: kryterium prywatności przed pomiarem [pytanie do autora].

### Akapit 7: koszt (2–3 zdania, ~40 słów)
- Powiedz: `r = K_utrz / K_sub` → spełnione czy nie, który składnik decyduje.
- Fakty: koszyk subskrypcji [nieznane] ([wstep.md](wstep.md), pytanie 1); wynik: [do uzupełnienia z `koszty.md`].
- Nie pisz: „taniej niż chmura” bez koszyka; liczb spoza `koszty.md`.

### Akapit 8: cechy bez wyniku (2 zdania, ~25 słów)
- Powiedz: „nie zmierzono” + powód dla trwałości danych, jeśli test bez odtworzenia z Borga.
- Fakty: brak próbnego odtworzenia z Borga ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.5).
- Nie pisz: „2-2-1” ani RPO ~24 h jako wyniku ([wniosek]).

## Część 2: ograniczenia (~100 słów)

Tylko ograniczenia opisane już w `projekt.md`, `technologie.md` albo `odtwarzanie.md`; tu skutek dla celu.

### Akapit 1: jeden host (2–3 zdania, ~40 słów)
- Powiedz: etcd i Longhorn na jednym lustrze NVMe → repliki chronią przed utratą VM, nie hosta → zostaje git + Borg.
- Fakty: zvole na lustrze rpool ([`a3383c1`](https://github.com/ThePhaseless/Interstellar/commit/a3383c1)); repliki tylko przed utratą VM [wniosek].
- Nie pisz: faktu spoza `projekt.md`/`technologie.md`.

### Akapit 2: łącze i router (2 zdania, ~30 słów)
- Powiedz: jedno łącze, dynamiczny IP, brak split-horizon → router ręcznie, poza testem odbudowy.
- Fakty: Key Gotchas w [`CLAUDE.md`](../../../CLAUDE.md); router poza repo ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), A.3).
- Nie pisz: „Orange blokuje 80/443” (obalone).

### Akapit 3: granice weryfikacji (2 zdania, ~30 słów)
- Powiedz: jedna próba = jeden pomiar RTO [wniosek]; monitoring w mierzonym klastrze → luka zamiast niedostępności.
- Fakty: poza klastrem tylko alerty dyskowe hosta ([`dc32b4e`](https://github.com/ThePhaseless/Interstellar/commit/dc32b4e)); najpierw dopisz do `odtwarzanie.md`.
- Nie pisz: ograniczenia jako wymówki.

## Część 3: dalsze prace (~100 słów)

Tylko z ograniczenia albo wiersza „nie zmierzono”.

### Akapit 1: powtórzony test i odtworzenie z kopii (2 zdania, ~35 słów)
- Powiedz: niewykonany wariant (S2, S3) → drugi pomiar RTO; próbne odtworzenie z Borga.
- Fakty: scenariusze S1–S4 i braki `SETUP.md` ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.7–B.8).
- Nie pisz: listy wszystkich braków runbooka.

### Akapit 2: dostępność spoza klastra (2 zdania, ~30 słów)
- Powiedz: sonda z zewnątrz (np. VPS `compute`) → widzi łącze, router, DNS.
- Fakty: w repo brak sondy zewnętrznej; VM `compute` ([`oracle.tf`](../../../Terraform/oracle.tf)).
- Nie pisz: narzędzia jako decyzji (autor wybrał Mimira 2026-12-08).

### Akapit 3: dane bez kopii (2 zdania, ~35 słów)
- Powiedz: dane bez kopii poza domem → kopia albo świadome wyłączenie; brak migawek ZFS i Longhorna.
- Fakty: lista danych bez kopii ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.5).
- Literatura: `krogh-dpbestflow` — tylko gdy 3-2-1 powołujesz inaczej niż przez `wstep.md`.
- Nie pisz: „2-2-1” jako zmierzonego stanu.
- Decyzja: które dane celowo bez kopii (media?) [pytanie do autora].

## Pytania do autora

1. Brzmienie celów szczegółowych w `wstep.md`.
2. Wariant testu (S1/S2) i okno przestoju.
3. Progi przed pomiarem (RTO, kroki ręczne, SLO, prywatność) albo „bez wartości docelowej”.
4. Subskrypcje z cenami do koszyka.
5. Które ograniczenia to świadoma decyzja, a które brak?

## Tabela w części 1

| Cel szczegółowy | Wynik | Gdzie w pracy | Osiągnięty? |
| --- | --- | --- | --- |
| [odtwarzalność od zera] | [wariant, RTO, kroki, data] | `odtwarzanie.md` | |
| [zgodność z gitem] | [kod wyjścia, ArgoCD, data] | `odtwarzanie.md` | |
| [dostępność] | [% za okres, luki] | `odtwarzanie.md` | |
| [awarie] | [2–3, kodem / ręcznie] | `odtwarzanie.md` | |
| [prywatność] | [jawne / szyfrogram / metadane] | `odtwarzanie.md` | [zależy od kryterium] |
| [koszt ≤ 2 × subskrypcje] | [`r`, warunki] | `koszty.md` | |
| [trwałość danych] | nie zmierzono — [powód] | `projekt.md` | nie oceniono |

Bez nowych wykresów.
