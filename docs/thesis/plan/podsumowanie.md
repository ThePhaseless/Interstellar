# Przewodnik: chapters/podsumowanie.md

Rola: każdy cel szczegółowy z `wstep.md` → osiągnięty albo nie, na podstawie `odtwarzanie.md` i `koszty.md`; 2–3 ograniczenia; 2–3 kierunki dalszych prac. Bez nowych faktów. Materiał: [09-wnioski.md](09-wnioski.md) tematy 1–3. Piszesz w tygodniu 6, po `odtwarzanie.md` i `koszty.md`.
Budżet: około 500 słów (300 + 100 + 100), 27–30 zdań, plus tabela.
Literatura: klucze z [literatura.md](literatura.md); cytujesz po przeczytaniu.

## Część 1: cele szczegółowe a wyniki (~300 słów + tabela)

Wiersze tabeli przepisz słowo w słowo z celów w `wstep.md`; progi z [technologie.md](technologie.md), pytanie 2.

### Akapit 1: cel główny w skrócie (2 zdania, ~40 słów)
- Powiedz: cel główny słowami ze wstępu → ocena ogólna → zapowiedź tabeli.
- Nie pisz: streszczenia rozdziałów; „w pełni osiągnięty”, gdy któryś wiersz ma „nie zmierzono”.

### Akapit 2: odtwarzalność od zera (3 zdania, ~55 słów)
- Powiedz: wariant (S1 / S2) i data → RTO + kroki ręczne → ocena wobec progu → główne źródło kroków ręcznych.
- Fakty: wynik z [odtwarzanie.md](odtwarzanie.md), część 4.
- Nie pisz: „odtwarzalna od zera” po S1 bez zastrzeżenia (jeden węzeł, nie klaster).

### Akapit 3: zgodność z gitem (2 zdania, ~35 słów)
- Powiedz: plan Terraformu bez zmian + `app-of-apps` Synced, przed testem i po nim → ocena F4.
- Nie pisz: dryfu jako dowodu odbudowy.

### Akapit 4: dostępność i awarie (3 zdania, ~70 słów)
- Powiedz: procent za okres → próg → luki i okno testu; dwie awarie: naprawione kodem czy ręcznie; historia nie mierzy przestoju.
- Fakty: wyniki z [odtwarzanie.md](odtwarzanie.md), części 5–6.
- Nie pisz: „wysoka dostępność” bez liczby; RTO z historii.

### Akapit 5: prywatność (2 zdania, ~40 słów)
- Powiedz: kategorie jawne / szyfrogram / metadane dla stron trzecich → ocena wobec kryterium N1.
- Nie pisz: „prywatność spełniona” bez kryterium; [wniosek] jako pomiaru.

### Akapit 6: koszt (2 zdania, ~40 słów)
- Powiedz: `r = K_utrz / K_sub` → spełnione czy nie, który składnik decyduje.
- Nie pisz: „taniej niż chmura” bez koszyka; liczb spoza `koszty.md`.

### Akapit 7: cechy bez wyniku (1–2 zdania, ~20 słów)
- Powiedz: „nie zmierzono” + powód: trwałość danych (jeśli test bez odtworzenia z Borga) i bezpieczeństwo dostępu (tylko opis w `projekt.md`).
- Nie pisz: „2-2-1” ani RPO ~24 h jako wyniku.

## Część 2: ograniczenia (~100 słów)

Tylko ograniczenia opisane już w `technologie.md`, `projekt.md` albo `odtwarzanie.md`; tu ich skutek dla celu.

### Akapit 1: jeden host (2 zdania, ~40 słów)
- Powiedz: etcd i Longhorn na jednym lustrze NVMe → repliki chronią przed utratą VM, nie hosta → zostaje git + Borg.
- Fakty: [`a3383c1`](https://github.com/ThePhaseless/Interstellar/commit/a3383c1); [wniosek] z [projekt.md](projekt.md), część 1.

### Akapit 2: łącze i router (2 zdania, ~30 słów)
- Powiedz: jedno łącze, dynamiczne IP, router konfigurowany ręcznie, poza testem odbudowy.
- Nie pisz: „Orange blokuje 80/443” (obalone, [`CLAUDE.md`](../../../CLAUDE.md), Key Gotchas).

### Akapit 3: granice weryfikacji (2 zdania, ~30 słów)
- Powiedz: jeden przebieg = jeden pomiar RTO; monitoring w mierzonym klastrze → luka zamiast niedostępności.
- Nie pisz: ograniczenia jako wymówki.
- Decyzja: które ograniczenia to świadoma decyzja (pytanie 1).

## Część 3: dalsze prace (~100 słów)

Tylko z ograniczenia albo wiersza „nie zmierzono”.

### Akapit 1: powtórzony test i odtworzenie z kopii (2 zdania, ~35 słów)
- Powiedz: wariant, którego nie zrobiłeś → drugi pomiar RTO; próbne odtworzenie z Borga.
- Fakty: scenariusze S1–S4 i braki `SETUP.md` ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.7–B.8).

### Akapit 2: dostępność spoza klastra (2 zdania, ~30 słów)
- Powiedz: sonda z zewnątrz (np. VPS `compute`) widzi łącze, router, DNS.
- Fakty: w repo brak sondy zewnętrznej; poza klastrem tylko alerty dyskowe hosta ([`dc32b4e`](https://github.com/ThePhaseless/Interstellar/commit/dc32b4e)).
- Nie pisz: narzędzia jako decyzji (autor wybrał Mimira 2026-12-08).

### Akapit 3: dane bez kopii (2 zdania, ~35 słów)
- Powiedz: dane bez kopii poza domem → kopia albo świadome wyłączenie; brak migawek ZFS i Longhorna.
- Fakty: lista danych bez kopii ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), B.5); które celowo: [projekt.md](projekt.md), pytanie 4.
- Literatura: `krogh-dpbestflow` — tylko gdy nie wystarcza odesłanie do wstępu.

## Pytania do autora

1. Które ograniczenia (jeden host, jedno łącze, router poza kodem, media bez kopii) to twoja świadoma decyzja, a które brak do naprawy?

## Tabela w części 1

| Cel szczegółowy | Wynik | Gdzie w pracy | Osiągnięty? |
| --- | --- | --- | --- |
| [odtwarzalność od zera] | [wariant, RTO, kroki, data] | `odtwarzanie.md` | |
| [zgodność z gitem] | [kod wyjścia, Argo CD, data] | `odtwarzanie.md` | |
| [dostępność] | [% za okres, luki] | `odtwarzanie.md` | |
| [prywatność] | [jawne / szyfrogram / metadane] | `odtwarzanie.md` | [zależy od kryterium] |
| [koszt ≤ 2 × subskrypcje] | [`r`, warunki] | `koszty.md` | |
| [trwałość danych] | nie zmierzono, jeśli bez odtworzenia z Borga | `odtwarzanie.md` | |
| [bezpieczeństwo dostępu] | nie zmierzono, tylko opis | `projekt.md` | nie oceniono |
