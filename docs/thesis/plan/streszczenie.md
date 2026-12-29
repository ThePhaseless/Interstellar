# Przewodnik: main.tex (streszczenia, bibliografia i elementy formalne)

Rola: ten przewodnik obejmuje wszystko, co w pracy nie jest rozdziałem: stronę 5 ze streszczeniem po polsku i angielsku oraz słowami kluczowymi, bibliografię, stronę tytułową, oświadczenia, zgodę na udostępnienie, wykaz narzędzi GSI i oddanie pracy w dziekanacie. Streszczenie to skrót całej pracy w kilku zdaniach: cel, co powstało, wynik pomiarów, wniosek; dlatego piszesz je na samym końcu, po `podsumowanie.md`. Reszta to dane do wpisania w `main.tex` i czynności do odhaczenia.
Budżet: dwa streszczenia po ≤ 1000 znaków (~5 zdań, ~130 słów), razem ~260 słów, poza słowami rozdziałów; reszta to dane i czynności.
Kiedy: tydzień 1 (11–14.12): pytania do promotora o wydział, krój pisma i liczenie znaków (część 4, pytanie 3); od razu, bez czekania: zapis danych GSI z transkrypcji (część 5). Tydzień 6 (12–18.01): streszczenia i słowa kluczowe, bibliografia; najpierw muszą być gotowe `weryfikacja.md`, `koszty.md` (tydzień 5) i `podsumowanie.md` (tydzień 6), bo streszczenie bierze z nich liczby i wniosek. Tydzień 7 (19–25.01): poprawki, JSA, druk, płyta. Złożenie w dziekanacie do 31.01.2027.

## Część 1: streszczenie po polsku (~130 słów, ≤ 1000 znaków)

### Akapit 1: treść streszczenia PL (5 zdań, ~130 słów)

**Po co:** czytelnik (recenzent, komisja, katalog biblioteki) dostaje całą pracę na jednej stronie: jakie pytanie, co zbudowano, jak sprawdzono i z jakim wynikiem. Wzór strony 5 z [Z100] (zarządzenie nr 100 Rektora SGGW, wytyczne prac dyplomowych) daje limit 1000 znaków osobno dla każdego streszczenia (zał. 2). Streszczenie, które opisuje tylko projekt, bez wyniku i wniosku, to typowa usterka.

**Treść do przekazania:**
- Miejsce: `main.tex`, wiersz 70, dziś `{TODO: streszczenie po polsku.}`. Wiersz 69 to tytuł PL na stronie streszczeń, kopia `\title` z wiersza 12 bez łamań `\\`.
- Pytanie pracy: [autor uzupełnia: brzmienie z `chapters/wstep.md`, część 2, akapit 1]; obejmuje oba człony tytułu: IaC i częściowa repatriacja.
- Przeniesione do domu (usługa w chmurze → usługa w domu):
  - Zdjęcia Google (miejsce z Google One) → Immich;
  - udostępnianie plików z Dysku Google → copyparty;
  - NextDNS → AdGuard Home (DNS z blokowaniem reklam);
  - hosting serwera gry → Pelican (odpowiednik w koszyku: G-Portal Valheim).
- W chmurze zostają: kopie zapasowe (Hetzner Storage Box), DNS domeny (Cloudflare), logowanie kontem Google (Authentik), sieć administracyjna (Tailscale).
- Cel główny w skrócie: oba człony tytułu, IaC i częściowa repatriacja, plus cechy w kolejności autora: prywatność, potem dostępność i trwałość danych, potem bezpieczeństwo dostępu; do tego kryterium kosztu: koszt utrzymania ≤ 2 × suma subskrypcji o podobnym efekcie.
- Co powstało, hasłami:
  - jeden fizyczny serwer domowy z Proxmox VE → trzy maszyny wirtualne z Talos Linux → klaster Kubernetes;
  - cała konfiguracja w publicznym repozytorium Git (ThePhaseless/Interstellar);
  - Terraform: maszyny i zasoby w chmurze; Argo CD: aplikacje z gita (GitOps, klaster sam pobiera stan z repozytorium).
- Nazwy narzędzi bez wersji (decyzja autora 2026-12-08); w streszczeniu najwyżej 2–3 [wniosek: limit 1000 znaków].
- Jak sprawdzono, 5 miar z `weryfikacja.md` i `koszty.md`, w kolejności cech ze szkicu autora (decyzja 11):
  - prywatność: inwentarz, kto poza domem widzi dane jawnie, kto tylko zaszyfrowane, kto metadane; kryterium N1: żadne treści (pliki, zdjęcia, bazy) jawnie u obcych, metadane (logowanie Google, DNS w Cloudflare) dozwolone, ale spisane;
  - dostępność: z metryk Traefika w Mimirze (pierwsza próbka 2026-11-17), wobec SLO 99%;
  - trwałość danych: kopie liczone według reguły 3-2-1 i próbne odtworzenie próbki z kopii Borg, porównane z oryginałami (decyzja 10);
  - koszt: r = koszt utrzymania / koszyk subskrypcji; koszyk = Google AI Plus 2 TB 469,99 zł + NextDNS Pro 88,32 zł + G-Portal Valheim 628,81 zł = 1187,12 zł/rok, próg 2374,24 zł.
  - dryf: dwa przebiegi (tydzień 1 i 5), `terraform plan` bez zmian i Argo CD w stanie Synced/Healthy; to jedyne sprawdzenie IaC z tytułu;
- Liczby do streszczenia (1–2, nie więcej):
  - [autor uzupełnia: dostępność w % za okres od 2026-11-17 do dnia eksportu z Mimira, z `weryfikacja.md` część 3];
  - [autor uzupełnia: r z `koszty.md` część 5]; dziś tylko szacunek r ≈ 1,00–1,10 bez czasu autora, przed fakturą za prąd [wniosek], więc go nie wpisujesz.
- Wniosek: [autor uzupełnia: ocena celu głównego z `podsumowanie.md` część 1 akapit 1 i główne ograniczenie z części 2, np. jeden host albo brak testu odbudowy].
- Limit: ~130 słów to mniej więcej 1000 znaków ze spacjami [wniosek: polskie słowo ma średnio 6–7 liter plus spacja], więc mieścisz się na styk. Licz znaki na czystym tekście, nie na źródle LaTeX-a (`z~wykorzystaniem` ma tyldę zamiast spacji, polecenia też dokładają znaki); `wc -m` liczy spacje i znaki końca wiersza.

**Rozkład na zdania:**
1. Bez pytania (decyzja autora 2026-12-29: pytanie zostaje tylko we wstępie, sekcja „Cel”).
2. Od razu cel główny: oba człony tytułu, przykłady usług hasłami („zdjęcia, pliki, DNS, gra”); zadanie + trzy cechy w kolejności autora + kryterium kosztu jako „≤ 2 × subskrypcje”.
3. Co powstało: jeden serwer, klaster, repozytorium jako jedyny opis konfiguracji, model GitOps; 2–3 nazwy narzędzi.
4. Weryfikacja: wyliczenie miar (prywatność, dostępność, trwałość, koszt, dryf) i 1–2 liczby z wynikiem wobec progu.
5. Wniosek: czy cel osiągnięty i z jakim zastrzeżeniem, tymi samymi słowami kluczowymi co w `podsumowanie.md`.

**Nie pisz:**
- liczb przed pomiarem i przed fakturą za prąd, bo dostępność i r powstają dopiero w tygodniu 5;
- zdań przepisanych ze wstępu albo z wniosków; te same pojęcia tak, te same zdania nie, bo streszczenie ma być skrótem, nie wycinkiem;
- odtwarzalności, odbudowy od zera, RTO i liczby kroków ręcznych jako celu albo wyniku, bo wypadły z celu (decyzja autora 2026-12-11); brak testu odbudowy wolno podać tylko jako ograniczenie, tak jak w `podsumowanie.md`, część 2;
- bezpieczeństwa dostępu jako cechy spełnionej, bo nie ma pomiaru w minimum (`podsumowanie.md`, część 1, akapit 4); trwałość danych tylko z wynikiem i zastrzeżeniem, że sprawdzono próbkę;
- wersji narzędzi, bo w całej pracy ich nie podajesz;
- historii projektu (etapy E1–E5, CGNAT), bo to `implementacja.md`, część 7;
- cytowań: strona streszczeń nie ma bibliografii [wniosek].

**Cytuj:** nic.

**Decyzja przed pisaniem:** czy 1000 znaków liczy się ze spacjami. Ani [Z100] zał. 2, ani wzór DOCX wydziału [WII] tego nie mówią; rozstrzyga promotor (pytanie 3). Do odpowiedzi licz ze spacjami: tak mieścisz się w obu odczytaniach [wniosek].

**Dowody:** [main.tex](../main.tex) (wiersze 12, 69–70), [SGGW-thesis.cls](../SGGW-thesis.cls) (`\abstractpage`, wiersze 446–477), [10-streszczenie-i-elementy-formalne.md](zrodla/10-streszczenie-i-elementy-formalne.md) (temat 1), [README.md](README.md) (§0, decyzje 3, 4, 7, 8, 9, 10, 11), [technologie.md](technologie.md) (N1, N4: SLO 99%, N5: koszyk i próg), [koszty.md](koszty.md) (części 4–5), [weryfikacja.md](weryfikacja.md), [wstep.md](wstep.md) (część 2, akapit 1), [podsumowanie.md](podsumowanie.md) (część 1, akapity 1 i 6; część 2), [05-aplikacje-i-repatriacja.md](../knowledge-base/technologie/05-aplikacje-i-repatriacja.md) (§4.1, co zastępuje która usługa), [Kubernetes/apps/kustomization.yaml](../../../Kubernetes/apps/kustomization.yaml), [hetzner.tf](../../../Terraform/hetzner.tf), [authentik.tf](../../../Terraform/apps/authentik.tf), [struktura-pracy.md](../knowledge-base/struktura-pracy.md) (sekcja 2, element 5)

### Akapit 2: słowa kluczowe PL (lista, ≤ 6)

**Po co:** słowa kluczowe służą do wyszukiwania pracy w katalogu. Wzór [Z100] zał. 2 pozwala na najwyżej 6 w każdym języku; o doborze nic nie mówi.

**Treść do przekazania:**
- Miejsce: `main.tex`, wiersz 71. Dziś stoi tam 6 pozycji wpisanych przy zakładaniu szablonu, nie twój wybór: Infrastructure as Code, homelab, repatriacja chmury, Kubernetes, Terraform, GitOps.
- Każde słowo powinno występować w pracy [wniosek]. Pula pojęć, które praca naprawdę ma:
  - z tytułu: Infrastructure as Code, homelab, repatriacja (w tytule „częściowa repatriacja usług chmurowych”);
  - pojęcia definiowane we wstępie: self-hosting (część 1, akapit 1), repatriacja, IaC, GitOps, reguła 3-2-1 (część 3);
  - miary z weryfikacji: prywatność, dostępność, trwałość danych (kopie), koszt, dryf konfiguracji.
- Klasa drukuje je po słowach „Słowa kluczowe --” jako jeden ciąg; rozdzielasz przecinkami, jak dziś.

**Rozkład na zdania:** (lista, nie zdania)
1. Hasła z tytułu (2–3 pozycje).
2. Hasło metody (GitOps albo dryf, zależnie od tego, co niesie streszczenie).
3. Hasło wyniku albo motywu (np. prywatność), jeśli streszczenie je wymienia.
4. Razem ≤ 6; nazwy narzędzi tylko wtedy, gdy stoją w streszczeniu.

**Nie pisz:**
- więcej niż 6 pozycji, bo to limit z [Z100] zał. 2;
- słowa, którego nie ma w tekście pracy, bo katalog obieca coś, czego praca nie ma.

**Cytuj:** nic.

**Dowody:** [main.tex](../main.tex) (wiersz 71), [SGGW-thesis.cls](../SGGW-thesis.cls) (wiersze 446–477), [10-streszczenie-i-elementy-formalne.md](zrodla/10-streszczenie-i-elementy-formalne.md) (temat 1, punkty 2 i 8), [README.md](README.md) (§2, wiersz `wstep.md`)

## Część 2: summary po angielsku (~130 słów, ≤ 1000 znaków)

### Akapit 1: treść summary EN (5 zdań, ~130 słów)

**Po co:** ta sama treść co po polsku, dla czytelnika spoza Polski. Wzór [Z100] zał. 2 ma dla niej osobny limit 1000 znaków i osobne 6 słów kluczowych.

**Treść do przekazania:**
- Miejsce: `main.tex`, wiersz 73 (`{TODO: abstract in English.}`), słowa kluczowe w wierszu 74 (dziś: Infrastructure as Code, homelab, cloud repatriation, Kubernetes, Terraform, GitOps), tytuł EN w wierszu 72.
- Wiersz 72 to kopia `\Etitle` z wiersza 13 bez łamań `\\`; wiersz 69 tak samo kopiuje `\title` z wiersza 12. Zmiana tytułu = poprawka w obu miejscach.
- Treść: te same 5 punktów i ta sama kolejność co w części 1 (pytanie, cel, co powstało, miary z 1–2 liczbami, wniosek), te same liczby.
- Słowa kluczowe EN: odpowiedniki PL w tej samej kolejności.
- Klasa składa summary z angielskim dzieleniem wyrazów (`\selecthyphenation{english}`), więc piszesz zwykły tekst, bez poleceń języka.
- Tłumaczenie: robisz sam. Jeśli tłumaczy GSI (narzędzie generatywnej sztucznej inteligencji, np. Claude), to tekst przetworzony przez GSI i musi mieć odnośnik według [PO9] §3 (pismo okólne nr 9 Rektora SGGW o oznaczaniu treści z GSI). Tłumaczenie Claude'a niesie znak wodny, bo każde słowo wybiera model (`ai-w-pisaniu-pracy.md`, sekcja 1.4).

**Rozkład na zdania:**
1. Problem: ta sama treść co zdanie 1 PL.
2. Cel główny: jak zdanie 2 PL.
3. Co powstało: jak zdanie 3 PL, te same 2–3 nazwy.
4. Weryfikacja: te same miary i te same liczby co zdanie 4 PL.
5. Wniosek: jak zdanie 5 PL.

**Nie pisz:**
- treści, której nie ma w wersji PL, bo obie wersje mówią to samo;
- tłumaczenia przez GSI bez oznaczenia, bo [Z93] §5 ust. 1 (zarządzenie nr 93 o GSI) uznaje wtedy tekst za nie twój;
- tytułu zmienionego tylko w jednym miejscu, bo strona tytułowa i strona streszczeń się rozjadą.

**Cytuj:** nic.

**Dowody:** [main.tex](../main.tex) (wiersze 13, 72–74), [SGGW-thesis.cls](../SGGW-thesis.cls) (wiersze 446–477), [10-streszczenie-i-elementy-formalne.md](zrodla/10-streszczenie-i-elementy-formalne.md) (temat 1, punkt 5), [ai-w-pisaniu-pracy.md](../knowledge-base/ai-w-pisaniu-pracy.md) (sekcje 1.4 i 3)

## Część 3: bibliografia (0 słów, czynności)

**Po co:** spis literatury to obowiązkowy element pracy ([Z100] §7 ust. 1 pkt 1 lit. g). W pliku `bibliography.bib` są wpisy, a w PDF-ie drukują się tylko te, które cytujesz w tekście.

**Stan i czynności:**
- Zrobione 2026-12-11 (commit `14b9cb8`): `bibliography.bib` ma 38 wpisów: 15 z tabeli „Minimum” w `literatura.md`, 22 strony dokumentacji narzędzi i wpis `mise`. Pięć starych wpisów usunięto: `devops-directive-terraform`, `devops-directive-kubernetes`, `kubernetes-docs`, `github-actions-quickstart`, `ansible-getting-started`.
- `nist-sp800-34` (definicje RTO i RPO) jest w pliku, choć `literatura.md` mówi, żeby go nie przenosić: odtwarzalność wypadła z celu. BibTeX drukuje tylko cytowane wpisy, więc nic nie psuje, jeśli go nie cytujesz.
- Sześć wpisów ma datę dostępu 2026.12.08 zamiast 2026.12.11, którą każe wpisać `literatura.md`: `opengitops-v1`, `ruggiero-2012`, `sre-book`, `bhamm-lab`, `onedr0p-home-ops`, `pw-nazarewski-2018`.
- Wpisy z sekcji „Luki” w `literatura.md` dodajesz tylko po decyzji: `grober-2024` (luka 4), `ncsc-2019` (luka 1), `bsrs-2020` (luka 2), `grabski-schmidt-2025` (luka 3).
- Cel liczby: około 22–24 cytowanych pozycji (luka 9); poradnik szablonu [DOD] zaleca około 20, nie mniej niż 15, w tym książki.
- Cytujesz `\cite{klucz}` w Markdownie rozdziału. Zapis Pandoca `[@klucz]` drukuje się dosłownie. Dziś w rozdziałach jest jedno cytowanie: `\cite{mise}` w `chapters/implementacja.md`, wiersz 89.
- `mise run thesis` uruchamia `bibtex main` tylko wtedy, gdy w `build/main.aux` albo `build/chapters/*.aux` jest `\citation`; bez żadnego cytowania PDF nie ma bibliografii.
- Na końcu: zbuduj PDF i sprawdź, że żadne `\cite` nie drukuje się jako „?”.

**Nie rób:**
- nie cytuj klucza, którego źródła nie przeczytałeś; status lektury jest w kolumnie „status” `literatura.md`;
- nie dodawaj strony WWW bez daty dostępu w `note`, bo tak wyglądają wszystkie wpisy `@misc` w pliku.

**Decyzja przed:** które brzmienie reguły 3-2-1 sprawdzasz i czyje (luka 1: Krogh i US-CERT mówią o dwóch typach nośników, NCSC o dwóch urządzeniach, CISA o „hard drive and the cloud”); czy piszesz o prywatności jako motywie (wtedy dochodzi `grober-2024`, luka 4, bo przeczy `grober-2023`).

**Dowody:** [bibliography.bib](../bibliography.bib), [literatura.md](literatura.md) (sekcje „Minimum”, „Luki”, „Do usunięcia”), [docs/.mise.toml](../../.mise.toml) (zadanie `thesis`), [README.md](../README.md) (sekcja „Cytowania i odwołania”), [chapters/implementacja.md](../chapters/implementacja.md), commit [14b9cb8](https://github.com/ThePhaseless/Interstellar/commit/14b9cb8c)

## Część 4: strona tytułowa i oświadczenia (0 słów, dane)

**Po co:** strony 1–4 pracy składa klasa `SGGW-thesis.cls` z danych w `main.tex`; ty tylko poprawiasz dane i sprawdzasz wynik w PDF-ie.

**Dane w `main.tex` (stan 2026-12-11):**
- wiersz 4: `\INZYNIERSKAtrue` (praca inżynierska), dobrze;
- wiersz 9: `\WIItrue`, stopka `stopka_WII.png` z napisem „Wydział Informatyki i Inżynierii” (WII; WZIM już nie istnieje). Pod promotorem szablon WII przewiduje jedno pole „Miejsce zatrudnienia promotora (Katedra/zakład)” ([szablon WII 2026-11](https://wii.sggw.edu.pl/wp-content/uploads/sites/15/2026/11/Wzor-Praca-inzynierska-szablon-WII.docx)).
- wiersze 12–13: tytuł PL i EN; temat zatwierdzony, nie zmieni się;
- wiersz 14: autor; wiersz 15: `\date{2027}`;
- wiersz 16: `\album{000000} % TODO: numer albumu`, do uzupełnienia;
- wiersz 18: `\course{Informatyka}`;
- wiersz 19: `\promotor{dra inż.\ Artura Krupy}`, uzupełnione 2026-12-11;
- wiersz 20: `\pworkplace{Katedra Sztucznej Inteligencji}`; promotor potwierdził 2026-12-16, że Instytutu Informatyki Technicznej już nie ma, jest tylko katedra.
- Krój: klasa ładuje `mathptmx` (Times, wiersz 198 klasy), a zaraz potem `lmodern` (wiersz 199), więc tekst wychodzi w Latin Modern; [Z100] wymaga Times New Roman 12 pt. Streszczenie wychodzi w 12 pt (klasa: `report` z `12pt`, wiersz 194), a wzór strony 5 podaje 10 pt [wniosek z kodu klasy, PDF-u nie zbudowano].
- Oświadczenia: `\statementpage` (wiersz 67) składa oświadczenie promotora i autora tymi samymi zdaniami co wzór [Z100] zał. 2 (różnica tylko w szyku: klasa „spełnia ona”, wzór „spełnia”). Żaden wzór nie ma zdania o GSI; ujawnienie GSI idzie przez wstęp, oznaczenia i wykaz (część 5).
- Zgoda: `\beforelastpage` (wiersz 93) daje zgodę na udostępnienie w czytelniach Biblioteki SGGW i Archiwum Prac Dyplomowych od razu. Z argumentem w nawiasie kwadratowym klasa dopisuje na końcu „po roku” i treść argumentu. Wzór wiąże wariant „po roku” z klauzulą tajności interesariuszy zewnętrznych. Klasa sama stawia tę stronę na nieparzystej i dokłada pustą ostatnią.
- Podpisy: oświadczenia (data, podpis) i zgodę (czytelny podpis) podpisujesz ręcznie na każdym wydruku.
- Układ stron: 1 tytułowa, 3 oświadczenia, 5 streszczenia, strony 2, 4, 6 puste; od 7 spis treści, druk dwustronny. Wzór [WII] chce wstępu na stronie nieparzystej (dziewiątej), a `main.tex` nie wywołuje `\startchapterfromoddpage` (klasa, wiersz 234) po spisie treści: sprawdź w PDF-ie.

**Nie rób:**
- nie wpisuj numeru albumu ani innych danych osobowych w `plan/`, `knowledge-base/` ani w rozmowie z agentem AI, bo [Z93] §3 ust. 2 zabrania przekazywać dane osobowe do narzędzi GSI, a agenci czytają repo [wniosek]; album trafia tylko do `main.tex`, na końcu;
- nie dopisuj zdania o GSI do oświadczenia, bo wzór [Z100] go nie ma.

**Decyzja przed:** WII czy WZIM, Times czy Latin Modern, 10 czy 12 pt w streszczeniu (pytanie 3); zgoda od razu czy „po roku” (pytanie 5).

**Dowody:** [main.tex](../main.tex), [SGGW-thesis.cls](../SGGW-thesis.cls) (wiersze 194, 198–199, 234, 286–296, 396–445, 478–498), [10-streszczenie-i-elementy-formalne.md](zrodla/10-streszczenie-i-elementy-formalne.md) (tematy 2–3), [struktura-pracy.md](../knowledge-base/struktura-pracy.md) (sekcje 1, 8, 9), commit [92d4b12](https://github.com/ThePhaseless/Interstellar/commit/92d4b125) (tytuł promotora)

## Część 5: GSI formalnie (0 słów, wykaz i oznaczenia)

**Po co:** jeśli przy pracy używałeś narzędzi GSI (Claude Code przy planie, bazie wiedzy i przewodnikach), przepisy SGGW wymagają trzech rzeczy: opisu we wstępie, oznaczeń przy fragmentach i obiektach oraz osobnego wykazu narzędzi na końcu pracy. Bez oznaczenia treść nie jest uznana za twoją ([Z93] §5 ust. 1).

**Dane i czynności:**
- Opis użycia we wstępie: [PO9] §5; piszesz go w `wstep.md`, część 1, akapit 4.
- Wykaz „Narzędzia generatywnej sztucznej inteligencji”: [PO9] §6, odrębna część spisu literatury; każda pozycja: producent lub dostawca, nazwa narzędzia i jego wersja (przykład z pisma: „OpenAI, ChatGPT-4o.”).
- Przypis przy fragmencie lub obiekcie z GSI ([PO9] §2 pkt 3): dostawca, nazwa i wersja, model niestandardowy (jeśli był), data dzienna wygenerowania. Treść przetworzona przez ciebie: odnośnik na końcu akapitu albo w podpisie obiektu ([PO9] §3).
- Szablon: `main.tex` wiersze 22–23 ładują `multibib` i tworzą listę `gsi` o tej nazwie; pozycje GSI trzymasz w `bibliography.bib` i cytujesz `\citegsi{klucz}`. Wiersze 90–91 (`\bibliographystylegsi`, `\bibliographygsi`) odkomentuj dopiero po pierwszym `\citegsi`: odkomentowane bez żadnego `\citegsi` dają błąd BibTeX-a dla `gsi.aux` (komentarz w wierszach 88–89). `mise run thesis` nie uruchamia `bibtex gsi`: uruchamiasz go ręcznie, inaczej wykaz będzie pusty.
- Co już wiadomo:
  - w kodzie projektu: commity z trailerami `Co-Authored-By: Claude` (27), `Claude-Session` (67), `Co-authored-by: Copilot` (3, od 2026-04-27) [pomiar 2026-12-11, `git log`];
  - transkrypcje Claude Code dla tego repo zapisują modele `claude-opus-5-5`, `claude-fable-5-2`, `claude-sonnet-5-5` (`ai-w-pisaniu-pracy.md`, sekcja 3) i `claude-haiku-5-5` [pomiar 2026-12-11]; najstarszy zachowany wpis jest z 2026-11-27;
  - transkrypcje Claude Code znikają domyślnie po 30 dniach (`cleanupPeriodDays` = 30), więc sesje sprzed 2026-11-27 mogły już zniknąć. Zapisz modele i daty teraz albo wydłuż `cleanupPeriodDays`.
- Przy każdym użyciu GSI zapisuj: producent, narzędzie i wersja, model, data dzienna, czego dotyczy (fragment, tabela, rysunek), czy wynik wszedł bez zmian ([PO9] §2), czy po przetworzeniu (§3). Tabela na końcu pliku.

**Nie rób:**
- nie wpisuj wersji narzędzi z pamięci, tylko z transkrypcji albo z ustawień narzędzia; w tekście rozdziałów wersji nie ma, ale wykaz GSI wersję wymaga ([PO9] §6);
- nie przekazuj agentom danych osobowych ani cudzych tekstów do tłumaczenia ([Z93] §3 ust. 2).

**Decyzja przed:** forma oznaczeń, w tym czy listingi z kodem współtworzonym z agentami AI wymagają oznaczenia (przewodnik `implementacja.md`, pytanie 3); zasady ustala promotor ([Z93] §4 ust. 3, [PO9] §7) (pytanie 4).

**Dowody:** [main.tex](../main.tex) (wiersze 22–23, 88–91), [README.md](../README.md) (sekcja „Cytowania i odwołania”), [docs/.mise.toml](../../.mise.toml), [ai-w-pisaniu-pracy.md](../knowledge-base/ai-w-pisaniu-pracy.md) (sekcje 2.1, 3, 4, 5), [10-streszczenie-i-elementy-formalne.md](zrodla/10-streszczenie-i-elementy-formalne.md) (temat 4), [struktura-pracy.md](../knowledge-base/struktura-pracy.md) (sekcja 7), [implementacja.md](implementacja.md) (pytanie 3)

## Część 6: oddanie (0 słów, czynności)

**Po co:** lista tego, co składasz i komu, żeby w ostatnim tygodniu nic nie zaskoczyło.

**Czynności, w kolejności:**
- JSA (Jednolity System Antyplagiatowy, [RA] §4): przekazujesz promotorowi jeden plik (PDF, DOC/DOCX, RTF, TXT albo ODT) do 20 MB; promotor pisemnie potwierdza przyjęcie, wynik jest w ciągu 24 h, promotor akceptuje raport, drukuje i podpisuje „Raport ogólny”. Promotor może też sprawdzić pracę detektorem GSI w JSA ([Z93] §4 ust. 5).
- Dziekanat [WII] (strona sprawdzona 2026-12-08):
  - dwa egzemplarze drukowane dwustronnie według [Z100], na szablonie WII, w nowym wzorze okładek;
  - oprawa trwała: kartki klejone albo listwa zaciskowa; bez bindowania i plastikowych wsuwek; okładka co najmniej 300 g/m²;
  - do każdego egzemplarza płyta CD z PDF-em (≤ 20 MB), opisana (imię, nazwisko, nr albumu, wydział, rodzaj pracy, temat, promotor), w papierowym opakowaniu doklejonym na końcu pracy, na wewnętrznej stronie okładki;
  - raport JSA podpisany przez promotora;
  - wniosek o dopuszczenie do egzaminu dyplomowego;
  - oświadczenie o przetwarzaniu danych osobowych, wydrukowane z eHMS (Moje dane → Przetwarzanie danych osobowych) i podpisane.
- Dokument „Dokumenty przed egzaminem” ze strony WII wymienia jeszcze kartę osiągnięć, oświadczenie o poprawności danych w eHMS i opcjonalny wniosek o dyplom po angielsku; czy dotyczy prac inżynierskich, nie wiadomo (pytanie 7).
- Termin: 31.01.2027 (decyzja autora 2026-12-11; [RS] §34 ust. 1: 31 stycznia przy studiach kończących się semestrem zimowym). Przedłużenie do 6 miesięcy daje prodziekan na wniosek zaopiniowany przez promotora ([RS] §34 ust. 2). Egzamin w ciągu dwóch miesięcy od złożenia pracy ([RS] §35 ust. 5).
- Kod: repozytorium ThePhaseless/Interstellar jest publiczne; w pracy podajesz hash commita, który praca opisuje (commit pierwszego przebiegu dryfu, `README.md` §5). Czy to wystarcza zamiast dodatku z kodem, ustala promotor (`README.md` §1 pkt 6).

**Nie rób:**
- nie zakładaj rozmiaru PDF-u przed pierwszym pełnym buildem z rysunkami; dziś `images/` jest pusty, a `main.pdf` nie istnieje;
- nie dołączaj logów ani zrzutów z domowym adresem IP, tokenem, hasłem albo danymi osobowymi; repo jest publiczne, a logi z testów przeglądasz przed dołączeniem.

**Dowody:** [10-streszczenie-i-elementy-formalne.md](zrodla/10-streszczenie-i-elementy-formalne.md) (tematy 6–7), [struktura-pracy.md](../knowledge-base/struktura-pracy.md) (sekcje 1 i 8), [README.md](README.md) (§0 decyzja 1, §1, §5)

## Pytania do autora

1. Numer albumu: 223281 (`main.tex`, wiersz 16). Jednostka promotora: sama „Katedra Sztucznej Inteligencji”, bez instytutu (promotor, 2026-12-16; wiersz 20). Tytuł promotora w dopełniaczu: ustalone 2026-12-11, „dra inż.\ Artura Krupy” (wiersz 19, commit `92d4b12`).
2. ~~Czy studia kończą się semestrem zimowym, czyli termin to 31.01.2027?~~ Ustalone 2026-12-11 (decyzja 1 w [README.md](README.md) §0): termin 31.01.2027.
3. Do promotora: WII czy WZIM, Times czy Latin Modern, 10 czy 12 pt w streszczeniu, 1000 znaków ze spacjami czy bez?
4. Do promotora: jakie zasady i forma oznaczeń GSI (tekst i kod)? Od ciebie: narzędzia GSI przy pracy (dostawca, wersja, model, daty); modele z transkrypcji są w części 5, brakuje wersji Claude Code, Copilota i dat sprzed 2026-11-27.
5. Zgoda na udostępnienie pracy: od razu czy „po roku”?
6. ~~Jak czytać „bez zmian w `main.tex`”?~~ Ustalone 2026-12-11 (decyzja 2 w [README.md](README.md) §0): pliki w `chapters/` zostają, jedyna zmiana to `odtwarzanie.md` → `weryfikacja.md` (także w `\include`); układ wolno zmieniać, jeśli coś nie pasuje; `TODO`, streszczenia, słowa kluczowe, flagę wydziału i wykaz GSI uzupełniasz.
7. Do dziekanatu: czy „Dokumenty przed egzaminem” dotyczą prac inżynierskich, kto składa „Wybór recenzenta pracy inżynierskiej” i czy dziekan WII ma dodatkowe wymagania ([Z100] §7 ust. 2)?

## Rysunki i tabele

W streszczeniach nie ma rysunków ani tabel. Jedyna tabela to twój roboczy rejestr użycia GSI (część 5), z którego powstaje wykaz i przypisy; trzymasz go poza repo albo bez danych osobowych.

| Dostawca | Narzędzie i wersja | Model | Data | Czego dotyczy | Bez zmian ([PO9] §2) czy przetworzone (§3) |
| --- | --- | --- | --- | --- | --- |
| Anthropic | Claude Code [autor uzupełnia: wersja] | `claude-opus-5-5`, `claude-fable-5-2`, `claude-sonnet-5-5`, `claude-haiku-5-5` | od 2026-11-27 według transkrypcji; wcześniej [autor uzupełnia] | plan pracy, baza wiedzy, przewodniki; kod repo (trailery `Claude-Session`) | plan i analiza: opis we wstępie ([PO9] §5) |
| GitHub | Copilot [autor uzupełnia: wersja] | [autor uzupełnia] | od 2026-04-27 według commitów | kod repo (3 commity z trailerem) | [autor uzupełnia] |
