# Minimum: co napisać w każdym pliku i ile

Wersja minimum z [README.md](README.md) §0, termin 31.01.2027. Każdy plik z [`../chapters/`](../chapters) ma tu: co w nim ma być (hasła, nie tekst), skąd brać fakty i ile pisać. Pozostałe tematy ściąg to dodatki na lepszą ocenę.

Przeliczenie: 1 strona tekstu to około 250 słów, jedno zdanie w tekście naukowym to około 15–20 słów. Szacunek, nie wymóg; [Z100] objętości nie określa. Razem około 6900 słów, czyli około 28 stron tekstu plus rysunki: blisko 30 stron z [DOD].

Zasady dla wszystkich plików: jedna forma osoby w całej pracy; bez wersji narzędzi; każde twierdzenie o narzędziu z cytowaniem (`\cite{...}`, klucze w [`../bibliography.bib`](../bibliography.bib)); niczego nie powtarzasz między plikami, tylko odsyłasz.

## `wstep.md`: około 1450 słów (80–90 zdań)

Trzy części w tej kolejności.

1. **Wstęp właściwy, około 350 słów (20 zdań):**
   - skąd temat: abonamenty w chmurze, chęć trzymania usług i danych u siebie ([01](01-wstep.md) temat 1);
   - skąd problem w Twoim przypadku: serwer stawiany ręcznie, utrata danych, konfiguracja, której nie da się odtworzyć ([01](01-wstep.md) temat 3);
   - układ pracy: jedno zdanie na każdy rozdział ([01](01-wstep.md) temat 5);
   - użycie GSI: obowiązkowe, jeśli GSI pomagało w planie albo analizie ([PO9] §5; [01](01-wstep.md) temat 6, [ai-w-pisaniu-pracy.md](../knowledge-base/ai-w-pisaniu-pracy.md)).
2. **Cel i zakres, około 350 słów (20 zdań):**
   - problem w 1–2 zdaniach ([02](02-cel-i-zakres.md) temat 1);
   - cel główny w jednym zdaniu, wyróżniony;
   - cele szczegółowe: 3–5 punktów ([02](02-cel-i-zakres.md) temat 2);
   - jak sprawdzisz osiągnięcie celu: tylko miary, które zmierzysz w `odtwarzanie.md` (dryf, dostępność, ewentualnie moc). Nie obiecuj tu odtwarzalności „od zera”, jeśli nie zrobisz testu odbudowy;
   - zakres i wyłączenia, w tym jedno zdanie o stosie mediów ([02](02-cel-i-zakres.md) tematy 3–4).
3. **Przegląd literatury, krótki, około 750 słów (40–45 zdań):**
   - 5 pojęć, każde z definicją i źródłem: repatriacja z chmury, IaC, GitOps, RTO/RPO, reguła kopii 3-2-1 ([03](03-przeglad-literatury.md) tematy 2, 4, 5, 6, 7);
   - 2–3 podobne rozwiązania i czym Twoje się różni ([03](03-przeglad-literatury.md) temat 11);
   - około 10–15 pozycji w bibliografii na całą pracę; [DOD] podaje 15–20, ale to nie jest przepis.

## `technologie.md`: około 1400 słów (75–80 zdań)

1. **Wymagania, około 250 słów:** lista funkcjonalnych (co system robi) i niefunkcjonalnych (jakie cechy), po 4–5 punktów, każdy jednym zdaniem ([04](04-zalozenia-wymagania-technologie.md) tematy 2–3).
2. **Założenia i ograniczenia, około 100 słów:** jeden serwer w domu, jedno łącze, budżet ([04](04-zalozenia-wymagania-technologie.md) temat 4).
3. **Wybór technologii, około 900 słów:** 7–8 akapitów po około 120 słów; w każdym: co wybrano, jedna alternatywa, dlaczego wybór ([04](04-zalozenia-wymagania-technologie.md) tematy 6–7). Kandydaci: Proxmox, Talos, Cilium, Terraform, Argo CD, Bitwarden + ESO, Borg, Tailscale + Authentik.
4. **Metoda weryfikacji, około 150 słów + tabela:** wymaganie → czym je sprawdzasz w `odtwarzanie.md` ([04](04-zalozenia-wymagania-technologie.md) temat 9). Ta tabela łączy wymagania z wnioskami.

Bez opisu narzędzi „jak w dokumentacji”: tylko to, co uzasadnia wybór.

## `projekt.md`: około 1000 słów (55–60 zdań) + 2 rysunki

1. **Warstwy od sprzętu do aplikacji, około 250 słów + rysunek 1** ([05](05-projekt.md) temat 2).
2. **Przepływ zmiany: git → CI/Argo CD → klaster, około 250 słów + rysunek 2** ([05](05-projekt.md) temat 7).
3. **Sieć i dostęp: droga żądania, Traefik, Authentik, Tailscale, około 250 słów** ([05](05-projekt.md) tematy 3–4).
4. **Dane, kopie i sekrety: co gdzie leży i co jest kopiowane, około 250 słów** ([05](05-projekt.md) tematy 5–6).

Rysunki jako PNG albo PDF w [`../images/`](../images).

## `implementacja.md`: około 1400 słów (masz 1676)

Tekst zostaje; skracasz i poprawiasz.

1. **Poprawki nieaktualnych miejsc:** 8 punktów z review z 2026-12-11 (krok A z `backend_override.tf` i importem ACL, lista 17 sekretów, jedno konto maszynowe Terraform, `.env` tylko z `BWS_ACCESS_TOKEN`, `setup-env.sh` bez klastra, grupa `Administrators`, nikt w klastrze nie pisze do Bitwardena). Stan w [06](06-implementacja.md) temat 2.
2. **Przy każdym kroku ręcznym jedno zdanie „dlaczego ręcznie”:** tag Tailscale przed Terraformem, stan lokalny przed bucketem OCI, Cilium przed Argo CD, sekrety z zewnętrznych kont.
3. **1–2 listingi po najwyżej 20 linii** ([06](06-implementacja.md) temat 3).
4. **Wkład własny a cudze narzędzia, około 100 słów** ([06](06-implementacja.md) temat 6).
5. **Do usunięcia albo uzupełnienia:** „Pozostałe pliki (?) TODO” i pusta sekcja Ansible (około 100 słów albo skasować nagłówek).

## `odtwarzanie.md`: około 900 słów (50 zdań)

Tylko na danych, które już są albo są do zebrania jednym poleceniem.

1. **Metoda, około 100 słów:** co mierzysz, kiedy, czym ([07](07-weryfikacja.md) temat 0).
2. **Dryf, około 250 słów:** `terraform plan` bez zmian i Argo CD `Synced` jako dowód, że stan zgadza się z gitem ([07](07-weryfikacja.md) temat 2).
3. **Dostępność, około 300 słów + tabela albo wykres:** eksport z Mimira przed upływem 90 dni, luki i ich przyczyny ([07](07-weryfikacja.md) temat 6).
4. **Awarie z historii jako dowód, około 250 słów:** 2–3 awarie, jak wykryto, jak naprawiono, ile trwało ([07](07-weryfikacja.md) temat 8).

Każdy wynik odnosisz do wymagania z tabeli w `technologie.md`.

## `koszty.md`: 0–250 słów

- Jeśli cel nie ma kryterium kosztu: plik zostaje pusty i na końcu wypada z [`../main.tex`](../main.tex).
- Jeśli ma: średni pobór mocy i energia z pomiaru, który już jest, razy cena kWh ([08](08-koszty.md) temat 2), plus opłaty za usługi zewnętrzne ([08](08-koszty.md) temat 3).

## `podsumowanie.md`: około 500 słów (25–30 zdań)

1. **Każdy cel szczegółowy z `wstep.md`: osiągnięty czy nie, i na podstawie którego wyniku, około 250 słów** ([09](09-wnioski.md) temat 1).
2. **2–3 ograniczenia, około 125 słów:** jeden host, jedno łącze, brak testu odbudowy od zera ([09](09-wnioski.md) temat 2).
3. **2–3 kierunki dalszych prac, około 125 słów** ([09](09-wnioski.md) temat 3).

## [`../main.tex`](../main.tex): streszczenia

- Streszczenie po polsku i po angielsku, każde do 1000 znaków, do 6 słów kluczowych w każdym języku ([Z100] zał. 1; [10](10-streszczenie-i-elementy-formalne.md) temat 1).
- Piszesz na końcu, gdy reszta jest gotowa.
