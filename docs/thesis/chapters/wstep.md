# Wstęp

## Problem

### Subskrypcje i indywidualne usługi chmurowe

Z każdym rokiem coraz bardziej można zauważyć odejście firm od tradycyjnych płatności jednorazowych za gotowy produkt na rzecz subskrypcji [@lindstrom-2024, s. 257]. Nie dość, że wymagają one ciągłych płatności, które prędzej czy później przekraczają koszt jednorazowych płatności, na przykład w Microsoft 365 [@microsoft-365-ceny], to nie dają również pewności, czy ich koszt nagle nie wzrośnie [@uokik-netflix-2025].

Ta praktyka zazębia się z drugą --- utrudnianie [@ue-2023-2854, motywy 79, 82] bądź, w szczególnych przypadkach, uniemożliwienie [@syrmoudis-2021, s. 360, 364] migracji danych pomiędzy alternatywnymi serwisami, zniechęcając użytkowników do próby rezygnacji z subskrypcji. W połączeniu ze zmiennymi cenami powoduje to sytuację, w której użytkownicy są w pewnym sensie zmuszeni do ciągłych płatności za dane, którymi nie są w stanie w pełni zarządzać [@engels-2016].

### Self-hosting, homelab i repatriacja

Self-hosting został wytłumaczony przez Gröber i in. w 2023 roku jako praktyka utrzymywania usług pod własną kontrolą zamiast usług współdzielonych od stron trzecich, której głównymi motywami są prywatność i autonomia, często koegzystujące ze sobą [@grober-2023, s. 2492, 2496]. Według późniejszej pracy osoby, które własnoręcznie zarządzają swoimi serwisami, nie są jednak bardziej wrażliwe na prywatność niż ogół populacji [@grober-2024, s. 6057].

Słowo homelab wywodzi się z połączenia słów _home_ oraz _laboratory_. W tej pracy przyjęta została definicja homelaba jako systemu w środowisku domowym do własnoręcznego hostowania serwisów oraz nauki nowych technologii i eksperymentów.

Równie ważne jest też podejście firm. Chęć własnoręcznej ochrony sekretów firmy i tematów poufnych [@roslan-2026, s. 410] oraz zwiększenie komfortu pracy poprzez zmniejszenie opóźnień sieciowych [@roslan-2026, s. 410] to coraz większy bodziec dla firm, aby, pomimo że tylko częściowo [@roslan-2026, s. 418], przejść na zasoby zarządzane samodzielnie.

## Motywacja

W liceum, testując nowego dostawcę internetu, odkryłem port USB z tyłu starego routera, dzięki któremu udało mi się stworzyć pierwszy zasób sieciowy w postaci publicznego serwera FTP. Po wczesnej euforii związanej z dyskiem dostępnym w każdym miejscu z internetem szybko się domyśliłem i przez internet upewniłem, że prosty serwer FTP za zwykłym loginem i hasłem na konsumenckim routerze nie jest bezpieczną ani trwałą opcją. W niedługim czasie zakupiłem używany mini PC z wpiętym obok dyskiem HDD na dane. Po wielokrotnych konfliktach pomiędzy ręcznie pobieranym oprogramowaniem a wymaganiami w repozytorium ówczesnego Ubuntu zmieniłem podejście z lokalnie instalowanych pakietów na kontenery Docker.

Przez brak doświadczenia z terminalem jakakolwiek chęć modyfikacji systemu kończyła się przytłoczeniem, frustracją i często utratą danych, dlatego po przeszukaniu internetu przełączyłem się na Portainera. Używa on bezpośrednio funkcjonalności Docker Compose [@portainer-stacks], umożliwiającej definiowanie serwisów w jednym czytelnym pliku `compose.yaml` [@docker-compose-docs]. Zamiast zapamiętywania i przeszukiwania serwera w poszukiwaniu uruchomionych serwisów, teraz wystarczyło wprowadzić swoje zmiany w przeglądarce i trzymać kopię tego pliku. Wygoda tego rozwiązania przerodziła się potem w chęć posiadania jak największej części logiki w kodzie, który zawarty jest w jednym folderze, gdzie trzymana jest cała historia zmian bez potrzeby pamiętania każdej komendy. Frustracja związana z odtwarzaniem danych w aplikacjach za każdym razem skłoniła mnie do poprawnego podejścia do kopii zapasowych.

## Układ pracy

Praca została podzielona na następujące rozdziały:

1. Wstęp --- motywacja i cel projektu
2. Technologie --- wymagania, argumentacja doboru technologii oraz kryteria sukcesu projektu
3. Projekt --- aktualny stan systemu
4. Implementacja --- przygotowanie, budowa i utrzymanie systemu
5. Weryfikacja --- sprawdzenie warunków postawionych w rozdziale _Technologie_
6. Koszty --- porównanie kosztów utrzymania rocznego usług lokalnych z sumą odpowiadających im subskrypcji
7. Podsumowanie --- ocena celów i ich ograniczenia

## Użycie generatywnej sztucznej inteligencji

Podczas tworzenia tej pracy użyto narzędzia Claude Code \citegsi{claude-code} jako wsparcia do jej pisania. Narzucono jednak pewne zasady, aby upewnić się, że projekt jest ciągle stworzony z prawdziwego problemu oraz autor pracy miał odpowiedzialność twórczą, podejmował decyzje świadomie i osobiście oraz rozumiał, co dzieje się w pracy.

Narzędzie brało udział w:

- planowaniu podziału materiału na rozdziały i podrozdziały
- tworzeniu i używaniu bazy wiedzy
  - każdy fakt z bazy został zweryfikowany z historią repozytorium
- wyszukiwaniu oraz wstępnym doborze literatury
  - wszystkie cytowane fragmenty zostały przeczytane
- wstępnym recenzowaniu rozdziałów
- poprawianiu literówek oraz interpunkcji

Natomiast narzędzie miało kompletny zakaz:

- pisania całych zdań
- dokładania nowej zawartości projektu bez powodu, np. żeby dopełnić pracę
- tworzenia całych akapitów
- wypełniania tabel oraz tworzenia wykresów

Pozostałe informacje dostępne są w wykazie narzędzi generatywnej sztucznej inteligencji na końcu pracy.

## Cel

Jak przenieść jak największą część usług na zasoby własne, minimalizując koszty, zwiększając prywatność, jednocześnie zachowując dostępność, trwałość danych oraz bezpieczeństwo dostępu, kontrolując całość kodem?

Cel obejmuje dwa zadania. Pierwszym z nich jest _częściowa repatriacja_, czyli uniezależnienie się od usług zewnętrznych na rzecz własnych --- w tym projekcie jest to przechowywanie zdjęć i plików, serwery gier oraz lokalny DNS.
Drugim zadaniem jest utrzymanie jak największej części systemu jako _Infrastructure as Code_ (IaC), co zapewnia odtwarzalność systemu oraz jedno źródło prawdy.

Odpowiedź na postawione pytanie uzyskano przez weryfikację wymagań dotyczących prywatności, dostępności, trwałości danych, bezpieczeństwa dostępu, kosztu oraz zgodności z kodem (rozdział _Technologie_, tabela wymagań).
W tym przypadku priorytetem była prywatność danych osobistych.

**Pozostałe motywacje**

Przy zarządzaniu takim systemem własnoręcznie, aby przejście było jak najbardziej bezbolesne, trzeba było również spełnić wymagania dotyczące dostępności serwisów używanych na co dzień. Przerwy w dostępie lub niewygodne wymagania do spełnienia przed dostępem mogą poważnie zniechęcić nawet najbardziej zdeterminowane osoby.
Niezależnie jednak od tego, jak dostępne będą takie serwisy, trwałość danych i samych usług jest nie mniej ważna. Tematem bliskim trwałości danych jest również sposób, w jaki uzyskuje się dostęp oraz trzyma się te dane. Trzeba się upewnić, że tylko osoby, które powinny mieć dostęp, są w stanie odczytać tylko przeznaczone dla nich dane, a w przypadku włamania na przykład do kopii zapasowej taka kopia jest zaszyfrowana.
Ostatnim punktem, który pojawiał się podczas tworzenia tego projektu, była ekonomia. Celem było utrzymanie --- nie wliczając wstępnego kosztu zakupu komponentów --- rocznej ceny utrzymania całego systemu poniżej lub jak najbliżej sumy cen subskrypcji, które dałyby porównywalne rezultaty.
Wszystko to powinno również zawierać się, zgodnie z tytułem pracy, w jak największej części w kodzie, aby zminimalizować ryzyko błędu ludzkiego podczas utrzymania systemu.

## Zakres

Projekt miał kilka założeń, które musiały być spełnione, żeby zakres nie rósł bez końca. Te ograniczenia, jednocześnie tworzące wyłączenia i zakres tej pracy, to:

- Stan kodu oraz implementacji jest aktualny na dzień 2026-12-20
- Użycie zewnętrznych serwisów jest dozwolony, gdy:
  - aplikacje lub ich dane je wymuszają, aby przetrwać lokalną awarię logiczną lub fizyczną
  - pozostałe systemy zewnętrzne wymagają reputacji lub jakości, której odtworzenie jest trudne lub niemożliwe, bądź mają listę zaufanych systemów, które mogą z nimi wchodzić w interakcje --- na przykład wysyłanie wiadomości e-mail
  - serwis używa danych, które już posiada
- Brak pełnego testu odbudowy spowodowany brakiem możliwości odtworzenia identycznych warunków bez tracenia aktualnych danych

## Pojęcia

### Repatriacja chmurowa --- częściowa i pełna

Roslan i in. definiują repatriację chmurową jako przeniesienie obciążeń z chmury publicznej do chmury prywatnej, własnej infrastruktury albo chmury hybrydowej [@roslan-2026, s. 410]. W tej pracy czynność ta została podzielona na podkategorie:

- pełna --- niezależność całkowita: cała infrastruktura bądź system działa bez polegania na serwisach zewnętrznych, niezależnie od tego, jak obciążające jest takie podejście.
- częściowa --- podejście przyjęte w tym projekcie: użytkownik sam wybiera, w których częściach systemu może polegać na usługach innych firm, a w których zależy mu na samodzielności.
  - Roslan określa ją jako „selektywna” [@roslan-2026, s. 418] --- tam przenoszenie wynika z opóźnień, a w tej pracy przenoszenie ze względów kosztowych i prywatnościowych

Pomimo że według Roslana i in. wspomniana repatriacja jest używana w kontekście firm, te same motywy --- m.in. bezpieczeństwo i suwerenność danych oraz uzależnienie od dostawcy [@roslan-2026, s. 410] --- są również pożądane w kontekście użytkowników indywidualnych [@grober-2023, s. 2496].

### Infrastruktura jako kod (Infrastructure as Code)

Wyjaśnienie tej praktyki znajduje się w książce Morrisa, gdzie IaC znaczy tyle, co infrastruktura tworzona i zmieniana kodem, nie ręcznie w konsoli ani klikaniem w panelu [@morris-iac-3, s. 2]. Sama praktyka odnosi się również do podejścia, narzędzi, wersjonowania i testowania infrastruktury [@morris-iac-3, s. 2--3].

Druga definicja została opisana przez Rahmana i in. jako automatyczne tworzenie instancji lokalnych oraz zdalnych, zależności oraz ich konfigurowanie [@rahman-2019, s. 65].

Pojęciami związanymi z tą praktyką są:

- deklaratywność --- oznacza określanie samego stanu docelowego, gdzie kroki, które osiągają ten stan, są definiowane wcześniej w samym narzędziu [@kumara-2021, rozdz. 5.2.2].
- idempotencja --- uzyskiwanie tego samego wyniku przy wielokrotnym uruchomieniu tych samych kroków [@kumara-2021, rozdz. 5.2.1].

### GitOps

GitOps to zbiór praktyk zdefiniowanych przez grupę GitOps Working Group (OpenGitOps) [@opengitops-v1], które nazywają sposób, w jaki zmiany z repozytorium Git są przenoszone i utrzymywane w systemie.

Najważniejszymi pojęciami w tym temacie są:

- wypychanie/zaciąganie zmian --- wprowadzenie zmian w kodzie odpowiednio na serwer zdalny oraz na wersję trzymaną lokalnie. W przypadku tego projektu zaciąganie zmian odbywa się dzięki GitOps i CI/CD (_Continuous Integration/Continuous Delivery_) implementowanym przez oprogramowanie
- stan pożądany --- konfiguracja, która zawiera tylko rzeczy stałe podczas użytkowania zasobu, poza danymi aplikacji (np. przestrzeń dyskowa bazy danych bez jej zawartości) [@opengitops-glossary]
- dryf --- różnica między aktualnym stanem systemu a tym zdefiniowanym [@opengitops-glossary]

Wersja grupy GitOps Working Group nazwana OpenGitOps składa się z czterech głównych zasad [@opengitops-v1]:

- deklaratywności
- wersjonowania i niezmienności
- automatycznie pobieranego stanu
- ciągle utrzymywanego stanu z cofaniem dryfu

### SLI i SLO

- SLI (_Service Level Indicator_, wskaźnik poziomu serwisu) --- mierzalna forma działania usługi [@sre-book, rozdz. 4]
- SLO (_Service Level Objective_, cel poziomu serwisu) --- cel SLI, który ma zostać osiągnięty [@sre-book, rozdz. 4]

### Zasada przechowania danych 3-2-1

To podstawowa zasada upewnienia się, że szanse na utratę danych są jak najniższe, poprzez trzymanie się liczb w nazwie praktyki [@ruggiero-2012, s. 1]:

- 3 kopie chronionych danych
- na 2 różnych typach nośników danych
- gdzie 1 powinna być w innym fizycznym miejscu, na przykład w chmurze [@ruggiero-2012, s. 5]

Podczas tworzenia projektu w związku z nagłym wzrostem kosztów przestrzeni dyskowej [@computerbase-2026] podjęto decyzję o utrzymaniu pochodnego typu 2-2-1, gdzie istnieją tylko 2 kopie danych --- jedna na dyskach twardych, a druga na zasobach chmurowych [@ruggiero-2012, s. 1--3] --- pomijając drugą kopię lokalną.

## Podobne rozwiązania

Udało się znaleźć dwa projekty najbliższe opisywanemu^[Aktualne na dzień 2026-12-12]:

- `bhamm-lab` [@bhamm-lab] użytkownika `blake-hamm`, którego zadaniem jest gwarancja odbudowy każdego komponentu z kodu. Używa podobnego stosu technologicznego.
- `home-ops` [@onedr0p-home-ops] użytkownika `onedr0p` --- 3 minikomputery, na których jest zainstalowany bezpośrednio Talos Linux, Flux zamiast Argo CD oraz 1Password do haseł zamiast Bitwarden Secrets Manager (BWS). Autor sam deklaruje, że większość infrastruktury jest zarządzana samodzielnie, choć częściowo polega na usługach chmurowych.

Aby odpowiednio porównać to rozwiązanie z innymi, zostały wprowadzone następujące wymagania oraz zostało sprawdzone, jak projekty je implementują:

| Kryterium | Ten projekt | `bhamm-lab` | `home-ops` |
| --- | --- | --- | --- |
| Utrzymuje zasadę Infrastructure as Code | Terraform, Ansible | OpenTofu, Ansible | Talos, Flux |
| Używa narzędzi GitOps | Argo CD | Argo CD | Flux |
| Kod zawiera logikę nadmiarowości węzłów | 3 maszyny wirtualne na 1 hoście | 5 serwerów, Ceph | 3 komputery, Rook |
| Deklaratywnie zarządza sekretami | BWS, ESO | SOPS, Vault, ESO | 1Password, ESO |
| Utrzymuje kopię zapasową poza domem | Hetzner Storage Box | Backblaze B2 | Cloudflare R2 |
| Umożliwia dostęp z internetu | publiczne IP | Cloudflare Tunnel | Cloudflare Tunnel |

: Porównanie z podobnymi projektami

## Cechy unikatowe

Ten projekt ma jednak cechy, których żaden z porównanych projektów nie spełnia:

- dostęp bezpośredni z internetu przy pomocy publicznego domowego IP, gdzie dostęp do serwisów jest zarządzany przez system logowania Authentik. Pozostałe repozytoria używają Cloudflare Tunnel do wystawiania serwisów, a `bhamm-lab` Authelii do logowania
- żaden z wymienionych projektów nie deklaruje repatriacji lub kosztu jako jednego ze swoich celów

Jedną z cech natomiast, którą można uznać za brakującą w tym projekcie, są regularne testy odtworzenia całego systemu, przeprowadzane w projekcie `bhamm-lab`.
