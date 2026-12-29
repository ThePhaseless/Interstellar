# Plan pracy i przewodniki

Ten katalog zbiera plan pisania: przewodnik do każdego pliku pracy (co napisać, z jakich faktów, ile słów) i materiał źródłowy, z którego przewodniki biorą fakty. Nie ma tu tekstu pracy, gotowych zdań ani tytułów rozdziałów. Pracę piszesz w [`../chapters/`](../chapters).

## 0. Minimum

Piszesz minimum potrzebne do zaliczenia, na termin 31.01.2027: części z [Z100] §7 ust. 1 pkt 1, jedynego wiążącego przepisu o treści pracy, w plikach, które już są w `../chapters/`. Skróty aktów: [struktura-pracy.md](../knowledge-base/struktura-pracy.md), sekcja 1.

### Przewodniki i budżet

Ta tabela jest jedynym miejscem z budżetami; nagłówki przewodników podają te same liczby.

| Przewodnik | Plik w pracy | Słowa | Strony | Rysunki, tabele, listingi |
| --- | --- | --- | --- | --- |
| [wstep.md](wstep.md) | `chapters/wstep.md` (część 1), `chapters/koncepcja.md` (część 2), `chapters/pojecia.md` i `chapters/podobne-rozwiazania.md` (część 3) | 1550 + rozbudowa opisu podobnych rozwiązań | 6–8 | tabela porównania, obrazy z opisywanych repozytoriów |
| [technologie.md](technologie.md) | `chapters/technologie.md` | 1900 | 7–8 | tabela wymaganie → sprawdzenie |
| [projekt.md](projekt.md) | `chapters/projekt.md` | 1750 | 7 | 3 rysunki |
| [implementacja.md](implementacja.md) | `chapters/implementacja.md` | 1320 | 6 | 2 listingi |
| [weryfikacja.md](weryfikacja.md) | `chapters/weryfikacja.md` | 1170 | 5–6 | 4 tabele (jedna mała) albo wykres |
| [koszty.md](koszty.md) | `chapters/koszty.md` | 550 | 2–3 | 2 tabele |
| [podsumowanie.md](podsumowanie.md) | `chapters/podsumowanie.md` | 445 | 2 | tabela celów |
| [streszczenie.md](streszczenie.md) | `main.tex`, `bibliography.bib` | 2 × ≤ 1000 znaków | strona 5 | — |
| Razem | | 8685 | 36–39 | |

Strony to szacunek z około 280 słów na stronę. Pierwszy build (2026-12-12) dał mniej: wstęp z 1920 słowami zajmuje strony 9–16, czyli około 250 słów na stronę przy 12 pt, interlinii 1,5 i nagłówkach klasy SGGW [pomiar]. Przy 250 słowach 7075 słów to około 28 stron samego tekstu, plus rysunki i tabele, więc kolumna „Strony” jest zaniżona o około 10%. Jeśli wyjdzie za dużo, tnij najpierw część 3 wstępu i część 3 technologii.

### Harmonogram

| Tydzień | Daty | Co | Przewodnik | Plik | Strony |
| --- | --- | --- | --- | --- | --- |
| 1 | 11–14.12 | Cel i zakres w wersji roboczej. Pytania do promotora (§1). Pierwszy przebieg dryfu | [wstep.md](wstep.md) część 2; [weryfikacja.md](weryfikacja.md) część 6 | `wstep.md` | 1–2 |
| 2 | 15–21.12 | Wymagania, założenia, technologie, metoda. Inwentarz prywatności. Inwentarz kopii i próbne odtworzenie z Borga (poza oknem kopii 03:00–04:46 UTC), żeby nieudane odtworzenie zostawiło czas na naprawę. Subskrypcje z cenami, faktura za prąd | [technologie.md](technologie.md); [weryfikacja.md](weryfikacja.md) części 2 i 5; [koszty.md](koszty.md) | `technologie.md` | 5 |
| 3 | 22–28.12 | Architektura z dwoma rysunkami | [projekt.md](projekt.md) | `projekt.md` | 5 |
| 4 | 29.12–04.01 | Implementacja: poprawki, kroki ręczne, listingi, ewolucja E1–E5 | [implementacja.md](implementacja.md) | `implementacja.md` | 6 |
| 5 | 05–11.01 | Drugi przebieg dryfu, eksport z Mimira. Weryfikacja, koszty, przegląd pojęć i podobnych rozwiązań | [weryfikacja.md](weryfikacja.md); [koszty.md](koszty.md); [wstep.md](wstep.md) część 3 | `weryfikacja.md`, `koszty.md`, `wstep.md` | 9–11 |
| 6 | 12–18.01 | Wnioski, reszta wstępu, streszczenia, bibliografia. Cała wersja do promotora | [podsumowanie.md](podsumowanie.md); [wstep.md](wstep.md) część 1; [streszczenie.md](streszczenie.md) | `podsumowanie.md`, `wstep.md`, `main.tex`, `bibliography.bib` | 3 |
| 7 | 19–25.01 | Poprawki, JSA, druk, płyta | [streszczenie.md](streszczenie.md) część 6 | — | — |
| — | do 31.01 | Złożenie w dziekanacie | | | |

### Decyzje

Autora, wiążące:

1. (2026-12-11) Minimum to elementy z [Z100] §7 ust. 1 pkt 1, około 30–33 stron, termin 31.01.2027.
2. (2026-12-11) Pliki w `../chapters/` zostają, z jedną zmianą: `odtwarzanie.md` nazywa się teraz `weryfikacja.md` (także w `\include` w `main.tex`), bo odtwarzalność wypadła z celu (decyzja 3); układ wolno zmieniać, jeśli coś jeszcze nie pasuje. Uzupełnienie `TODO`, streszczeń, słów kluczowych, flagi wydziału i wykazu GSI robi autor normalnie (doprecyzowane 2026-12-11, [streszczenie.md](streszczenie.md)).
3. (2026-12-11) Cel nie obejmuje odtwarzalności od zera. Zastępuje wcześniejszą decyzję z tego dnia (test odbudowy w minimum, wariant S2: cały klaster z odtworzeniem danych z Borga). Test odbudowy, RTO jako miara i liczba kroków ręcznych wypadają z pracy; próbne odtworzenie próbki danych z Borga do katalogu tymczasowego nie jest odbudową i od 2026-12-12 jest w minimum (decyzja 10). Cechy celu: prywatność, dostępność i trwałość danych, bezpieczeństwo dostępu, kryterium kosztu. IaC z tytułu sprawdza dryf: `terraform plan` bez zmian, Argo CD Synced/Healthy ([weryfikacja.md](weryfikacja.md), część 6). Brak testu odbudowy to ograniczenie we wnioskach ([podsumowanie.md](podsumowanie.md), część 2).
4. (2026-12-11) Prywatność to motyw i cel szczegółowy z miarą: inwentarz przepływu danych ([07-weryfikacja.md](zrodla/07-weryfikacja.md) temat 1). Kryterium zaliczenia: [technologie.md](technologie.md), pytanie 2.
5. (2026-12-11) Kryterium kosztu (≤ 2 × subskrypcje o podobnym efekcie) zostaje, więc `koszty.md` jest w minimum. Doprecyzowane 2026-12-12: cel kosztowy to koszt jak najbliżej sumy subskrypcji (r ≈ 1, tak mówi wstęp), a próg zaliczenia zostaje r ≤ 2 (N5 w `technologie.md`); wynik 2026-12-12: r ≈ 0,99 spełnia oba.
6. (2026-12-11) Tekst autora w `chapters/implementacja.md` zostaje w rozdziale i jest poprawiany, nie trafia do dodatku.
7. (2026-12-08) Dostępność z Grafany i Mimira, bez sondy spoza klastra.
8. (2026-12-08) W tekście pracy bez wersji narzędzi.
9. (2026-12-11) Koszyk subskrypcji: dzisiejsze mocne odpowiedniki usług z homelabu (Google AI Plus 2 TB, NextDNS Pro, G-Portal Valheim), 1187,12 zł/rok, próg 2374,24 zł ([koszty.md](koszty.md), część 4). Słabe odpowiedniki (Netflix, Home Assistant Link, Mullvad) tylko jednym zdaniem jako wariant szerszy.
10. (2026-12-12) Trwałość danych (F5) wraca do minimum z miarą ([weryfikacja.md](weryfikacja.md), część 5): (a) inwentarz kopii według 3-2-1 dla każdej kategorii danych (liczba kopii, różne nośniki, kopia poza domem; RAIDZ1 i repliki Longhorna to nadmiarowość, nie kopie; migawki Storage Boxa są u tego samego dostawcy co repozytorium Borga); (b) próbne odtworzenie próbki z Borga do katalogu tymczasowego, nigdy do żywego systemu, z porównaniem SHA-256 z oryginałami, poza oknem kopii. Kryterium: dane osobiste spełniają 3-2-1 albo luka jest nazwana, a odtworzona próbka zgadza się z oryginałem bajt w bajt. Budżet weryfikacji 1020 → 1170 słów; próba w tygodniu 2, pisanie w tygodniu 5.
11. (2026-12-12) Kolejność cech i sprawdzeń w całej pracy jak w szkicu autora: prywatność → dostępność → (awarie) → trwałość → koszt → IaC i dryf. Części `weryfikacja.md` mają tę kolejność: 1 przebieg pomiarów, 2 prywatność, 3 dostępność, 4 awarie, 5 trwałość, 6 dryf.
12. (2026-12-12) Stała zmiana `adguard_config.main` w planie `Terraform/apps` to znany błąd providera `gmichels/adguard` (DHCP i puste listy dostępu), nie błąd projektu; aktualizacja providera ani AdGuarda jej nie usuwa. Zostaje bez naprawy i bez obejścia w kodzie, a przebieg dryfu raportuje ją z przyczyną ([dryf-przebieg-1.md](../knowledge-base/dane/dryf-przebieg-1.md)).
13. (2026-12-12) Trzeciej kopii nie dokładasz: system zostaje przy 2 kopiach (oryginał w domu, Borg w Storage Boxie), a brak trzeciej to nazwana luka, czyli świadome odstępstwo od 3-2-1 z uzasadnieniem: koszt i skala domowa ([weryfikacja.md](weryfikacja.md), część 5, akapit 1). Kryterium F5 („albo luka jest nazwana”, decyzja 10) to dopuszcza. Migawki Storage Boxa, RAIDZ1 i repliki Longhorna nadal nie liczą się jako kopie. Pytanie 11 w `weryfikacja.md` (kopia na telefonach) zostaje otwarte, bo może dać trzecią kopię bez zmian w systemie.
14. (2026-12-15) Długości nie skracasz do pierwotnych budżetów: technologie mają ok. 1900 słów, wstęp ok. 1550. Budżety w tabeli wyżej podniesione do stanu tekstu; minimum z decyzji 1 to dolna granica, górnej regulamin nie podaje. Prognoza całości: ok. 58–60 stron PDF ze stroną tytułową, spisami i bibliografią.
15. (2026-12-22) Projekt też nie jest skracany: budżet 1000 → 1750 słów, czyli do stanu tekstu. W jednoosobowych pracach inżynierskich z `../examples/` rozdział z projektem ma około 800–2300 słów.

Ustalenia planu z 2026-12-11, wynikające z decyzji wyżej (autor może je zmienić):

- Układ po uwagach promotora z 2026-12-29: Wstęp i Podsumowanie bez numeru i bez podrozdziałów, potem 1 Koncepcja pracy, 2 Podstawowe pojęcia, 3 Podobne rozwiązania, 4 Technologie, 5 Projekt, 6 Implementacja, 7 Weryfikacja, 8 Koszty. Trzeci stopień nagłówków (`###`) tylko w Technologiach. Lista tego, co zostało autorowi: [uwagi-promotora-2026-12-29.md](uwagi-promotora-2026-12-29.md).
- Historia: okres sprzed repozytorium we wstępie, okresy E1–E5 i CGNAT tylko w [implementacja.md](implementacja.md), część 7 (około 180 słów, bez tabeli).
- Użycie GSI przy pisaniu pracy i udział agentów AI w kodzie opisujesz we wstępie ([wstep.md](wstep.md), część 1, akapit 4); osobnej części o wkładzie własnym nie ma (decyzja autora 2026-12-27).
- Awarie z historii: dwie; trzecia tylko kosztem innej części.
- Przewodniki wiążą; pliki `01`–`10` w `zrodla/` to materiał źródłowy (§3).

## 1. Do uzgodnienia z promotorem

1. Układ według [Z100] §7, z celem, zakresem i przeglądem literatury we wstępie (plan go zakłada); wzór [WII] ma osobny przegląd i „materiał i metodykę”.
2. Stopka wydziału (WII czy WZIM), krój i rozmiar pisma, liczenie 1000 znaków ([streszczenie.md](streszczenie.md), pytanie 3).
3. Czy kod IaC spełnia wymóg [DOD], że oprogramowanie ma być „głównym elementem pracy”.
4. Zasady korzystania z GSI ([Z93] §4 ust. 3), także dla kodu pisanego z agentami.
5. Stos mediów w zakresie pracy ([wstep.md](wstep.md), pytanie 5).
6. Czy odnośnik do publicznego repozytorium z hashem commita wystarczy zamiast dodatku z pełnym kodem.
7. Termin: 31.01 albo 30.06 zależnie od semestru ([RS] §34 ust. 1); przedłużenie do 6 miesięcy na wniosek zaopiniowany przez promotora ([RS] §34 ust. 2).
8. Rozstrzygnięte 2026-12-29: motywacja we wstępie jest bezosobowa.

## 2. Granice: gdzie trafia który fakt

Każdy fakt ma jedno miejsce. W innych plikach wystarczy odesłanie. Poza [implementacja.md](implementacja.md), część 7, opisujesz tylko stan obecny (`main`).

| Przewodnik | Jedyne miejsce dla | Czego tu nie ma |
| --- | --- | --- |
| [wstep.md](wstep.md) | tło i motyw prywatności, problem i okres sprzed repo, układ pracy, GSI przy pisaniu i w kodzie; problem badawczy, cel, cele szczegółowe, zakres i wyłączenia; definicje: self-hosting, repatriacja, IaC, GitOps, 3-2-1; podobne rozwiązania | E1–E5, CGNAT, opis systemu |
| [technologie.md](technologie.md) | wymagania F1–F5 i N1–N5 z progami, założenia, wybór technologii z alternatywą, definicja zero trust, tabela wymaganie → sprawdzenie | jak wdrożono, wyniki |
| [projekt.md](projekt.md) | architektura dziś: warstwy i sprzęt, przepływ zmiany, sieć i dostęp (F2, F3), dane i mechanizm kopii (F5), sekrety (N2), podział dom / chmura | historia, kroki budowy, motywy wyborów, ocena 3-2-1 i wynik odtworzenia |
| [implementacja.md](implementacja.md) | układ repo, budowa od zera (kroki A–E), kroki ręczne z powodem, listingi, ewolucja E1–E5 z CGNAT | definicje, motywy wyborów, wyniki |
| [weryfikacja.md](weryfikacja.md) | inwentarz prywatności, dostępność, awarie z historii, trwałość (inwentarz kopii według 3-2-1 z oceną, próbne odtworzenie z Borga), dryf jako sprawdzenie IaC | koszty, historia zmian, odbudowa od zera |
| [koszty.md](koszty.md) | model kosztu, moc i energia, usługi zewnętrzne, koszyk subskrypcji z parami usługa ↔ odpowiednik, kryterium N5 | uzasadnienie mnożnika 2 |
| [podsumowanie.md](podsumowanie.md) | ocena celów, ograniczenia, dalsze prace | nowe fakty |
| [streszczenie.md](streszczenie.md) | streszczenia, bibliografia, strony formalne, wykaz GSI, oddanie | — |

## 3. Materiał źródłowy

- [01-wstep.md](zrodla/01-wstep.md), [02-cel-i-zakres.md](zrodla/02-cel-i-zakres.md), [03-przeglad-literatury.md](zrodla/03-przeglad-literatury.md) → `wstep.md`; [04-zalozenia-wymagania-technologie.md](zrodla/04-zalozenia-wymagania-technologie.md) → `technologie.md`; [05-projekt.md](zrodla/05-projekt.md) → `projekt.md`; [06-implementacja.md](zrodla/06-implementacja.md) → `implementacja.md`; [07-weryfikacja.md](zrodla/07-weryfikacja.md) → `weryfikacja.md`; [08-koszty.md](zrodla/08-koszty.md) → `koszty.md`; [09-wnioski.md](zrodla/09-wnioski.md) → `podsumowanie.md`; [10-streszczenie-i-elementy-formalne.md](zrodla/10-streszczenie-i-elementy-formalne.md) → `streszczenie.md`. To pełne ściągi sprzed decyzji o minimum: fakty z dowodami, polecenia pomiarów, szablony tabel. Ich objętości, harmonogram i układ części (osobny cel, osobny przegląd, nowe `\include`) nie obowiązują; przy sprzeczności wiąże przewodnik i §0. Tematy, które przewodnik nazywa dodatkami, robisz tylko, jeśli zostanie czas.
- [literatura.md](literatura.md): źródła z kluczami, statusem lektury, lukami i wpisami BibTeX.
- [`../knowledge-base/`](../knowledge-base/README.md): historia projektu, oś czasu, komponenty, odtwarzanie i koszty, wymagania SGGW; pytania, na które odpowiedź znasz tylko ty: [pytania-do-autora.md](../knowledge-base/pytania-do-autora.md).

## 4. Pomiary z terminem

Twardy termin ma tylko eksport z Mimira.

1. Eksport dostępności z Mimira za cały okres w tygodniu 5, przed 2027-02-15: pierwsza próbka jest z 2026-11-17, retencja 90 dni, więc wtedy zaczną znikać najstarsze dane [wniosek] ([weryfikacja.md](weryfikacja.md), część 3).
2. Dryf, pierwszy przebieg w tygodniu 1, drugi w tygodniu 5 ([weryfikacja.md](weryfikacja.md), część 6).
3. Inwentarz prywatności z 24 h ruchu wychodzącego ([weryfikacja.md](weryfikacja.md), część 2).
4. Inwentarz kopii i próbne odtworzenie z Borga w tygodniu 2, poza oknem kopii 03:00–04:46 UTC i bez przerywania Borga w trakcie ([weryfikacja.md](weryfikacja.md), część 5).
5. Faktura za prąd, ceny subskrypcji, Hetznera i domeny ([koszty.md](koszty.md)). Pomiar mocy jest gotowy: 2026-11-07 → 2026-12-08, 84,85 kWh, 113,9 W ([odtwarzanie-i-koszty.md](../knowledge-base/odtwarzanie-i-koszty.md), C.1).
6. Dane do wykazu GSI z transkrypcji: znikają po 30 dniach ([streszczenie.md](streszczenie.md), część 5).

## 5. Zasady wspólne

- Każdy wybór technologii ma uzasadnienie i jedną alternatywę. Powszechnych narzędzi nie opisuje się jak w dokumentacji.
- Każde wymaganie ma test albo jawne „bez testu”, a każdy wynik ma interpretację.
- Własny kod (wtyczka Traefika) nazywasz własnym tam, gdzie go opisujesz.
- Rysunki i listingi zajmują najwyżej około 25% pracy. Pełny kod jest w repozytorium.
- Rozdział nie ma tylko jednego podrozdziału. Pod tytułem rozdziału stoi wprowadzenie, zanim zacznie się pierwszy podrozdział. Nagłówków `###` używasz tylko w Technologiach.
- Nazw własnych nie odmieniasz („w narzędziu Terraform”). Jedne terminy w całej pracy: usługa, katalog, polecenie, kopia zapasowa, przechowywać, przesyłać i pobierać zmiany.
- Rysunek, tabela i listing mają odwołanie w tekście na tej samej stronie.
- Treści, które powstały z pomocą GSI, oznaczasz według [PO9] ([struktura-pracy.md](../knowledge-base/struktura-pracy.md), §7).
- Jedna forma osoby w całej pracy: bezosobowa („założono”, „zakłada się”), decyzja autora 2026-12-13. Dotyczy też motywacji we wstępie (uwaga promotora z 2026-12-29).
- Bez wersji narzędzi w tekście (ustalenie z 2026-12-08). Wersja w materiałach to tło, gdy tłumaczy ograniczenie.
- Każde twierdzenie o narzędziu ma cytowanie; klucze są w [literatura.md](literatura.md), wpisy przenosisz do `bibliography.bib`.
- Niczego nie powtarzasz między plikami, tylko odsyłasz (§2).
- Stan opisu to jeden commit `main`, ten, na którym robisz pierwszy przebieg dryfu. Zapisz jego hash i datę.
- Oznaczenia w przewodnikach: [wniosek] to rozumowanie bazy wiedzy, nie fakt i nie twój motyw; [nieznane] znaczy, że nie mówi tego ani repo, ani twoja relacja; [autor, data] to twoja relacja bez dowodu w repo; [pomiar, data] to wartość do powtórzenia. Każdy fakt ma źródło: commit, plik repozytorium albo wiersz bazy wiedzy, który podaje dowód.
