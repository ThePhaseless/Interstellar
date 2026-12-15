# Wstęp

## Problem

### Subskrypcje i indywidualne usługi chmurowe

Z każdym rokiem coraz bardziej można zauważyć odejście firm od tradycyjnych płatności jednorazowych za gotowy produkt na rzecz subskrypcji [@lindstrom-2024, s. 257]. Nie dość, że wymagają one ciągłych płatności, które prędzej czy później przekraczają koszt poprzednio dostępnych jednorazowych płatności [@microsoft-365-ceny], to nie dają również pewności, czy ich koszt nagle nie wzrośnie [@uokik-netflix-2025].

Ta praktyka zazębia się z drugą --- utrudnianie bądź, w szczególnych przypadkach, uniemożliwienie kontroli nad własnymi danymi lub ich migracji pomiędzy alternatywnymi serwisami, zniechęcając użytkowników do próby rezygnacji z subskrypcji [@ue-2023-2854, motyw 88]. W połączeniu ze zmiennymi cenami powoduje to sytuację, w której użytkownicy są w pewnym sensie zmuszeni do ciągłych płatności za dane, którymi nie są w stanie w pełni zarządzać [@engels-2016].

### Self-hosting i repatriacja

Self-hosting został wytłumaczony przez Gröber i in. w 2023 roku jako usługi utrzymywane pod własną kontrolą zamiast usług współdzielonych od stron trzecich, których głównymi motywami są prywatność i autonomia, często koegzystujące ze sobą [@grober-2023, s. 2492, 2496]. Jest to bezpośrednia alternatywa dla serwisów.

Równie ważne jest też podejście firm. Chęć własnoręcznej ochrony sekretów firmy i tematów poufnych oraz zwiększenie komfortu pracy poprzez zmniejszenie opóźnień sieciowych to coraz większy bodziec dla firm, aby, pomimo że tylko częściowo [@roslan-2026, s. 418], przejść na zasoby zarządzane samodzielnie.

## Motywacja

W liceum, testując nowego dostawcę internetu, odkryłem port USB z tyłu starego routera, dzięki któremu udało mi się stworzyć pierwszy zasób sieciowy w postaci publicznego serwera FTP. Po wczesnej euforii związanej z dyskiem dostępnym w każdym miejscu z internetem, szybko się domyśliłem i przez internet upewniłem, że prosty serwer FTP za zwykłym loginem i hasłem na konsumenckim routerze nie jest bezpieczną ani trwałą opcją. W niedługim czasie zakupiłem używany mini PC z wpiętym obok dyskiem HDD na dane. Po wielokrotnych konfliktach pomiędzy ręcznie pobieranym oprogramowaniem z wymaganiami w repozytorium ówczesnego Ubuntu, zmieniłem podejście z lokalnie instalowanych pakietów na kontenery Docker.

Przez brak doświadczenia z terminalem jakakolwiek chęć modyfikacji systemu kończyła się przytłoczeniem, frustracją i często utratą danych, dlatego po przeszukaniu internetu przełączyłem się na Portainera. Używa on bezpośrednio funkcjonalności Docker Compose, umożliwiającej definiowanie serwisów w jednym czytelnym pliku `compose.yaml`. Zamiast zapamiętywania i przeszukiwania serwera w poszukiwaniu uruchomionych serwisów, teraz wystarczyło wprowadzić swoje zmiany w przeglądarce i trzymać kopię tego pliku. Wygoda tego rozwiązania przerodziła się potem w chęć posiadania jak największej części logiki w kodzie, który zawarty jest w jednym folderze, gdzie trzymana jest cała historia zmian bez potrzeby pamiętania każdej komendy. Frustracja związana z odtwarzaniem danych w aplikacjach za każdym razem skłoniła mnie do poprawnego podejścia do kopii zapasowych.

## Układ pracy

Praca została podzielona na następujące rozdziały:

1. Wstęp --- motywacja i cel projektu
2. Technologie --- wymagania, argumentacja doboru technologii oraz kryteria sukcesu projektu
3. Projekt --- aktualny stan systemu
4. Implementacja --- przygotowanie, budowa i utrzymanie systemu
5. Weryfikacja --- sprawdzenie warunków postawionych w rozdziale _Technologie_
6. Koszty --- porównanie kosztów utrzymania miesięcznego usług lokalnych z sumą odpowiadających im subskrypcji
7. Podsumowanie --- ocena celów i ich ograniczenia

## Cel

Jak przenieść jak największą część usług na zasoby własne, minimalizując koszty, zwiększając prywatność, jednocześnie zachowując dostępność, trwałość danych oraz bezpieczeństwo dostępu, kontrolując całość kodem?

Cel obejmuje dwa zadania. Pierwszym z nich jest _częściowa repatriacja_, czyli uniezależnienie się od usług zewnętrznych na rzecz własnych --- w tym projekcie jest to przechowywanie zdjęć i plików, serwery gier oraz lokalny DNS.
Drugim zadaniem jest utrzymanie wszystkiego jako _Infrastructure as Code_, co zapewnia deklaratywność systemu oraz jedno źródło prawdy.

Odpowiedź na postawione pytanie uzyskano przez weryfikację wymagań dotyczących prywatności, dostępności, trwałości danych, bezpieczeństwa dostępu, kosztu oraz zgodności z kodem.

### Priorytet

_W tym przypadku priorytetem była prywatność danych osobistych._

### Pozostałe motywacje

Przy zarządzaniu takim systemem własnoręcznie, aby przejście było jak najbardziej bezbolesne, trzeba było również spełnić wymagania dotyczące dostępności serwisów używanych na co dzień. Niezależnie od tego, jak bardzo byśmy chcieli się uniezależnić, przerwy w dostępie lub niewygodne wymagania do spełnienia przed dostępem mogą poważnie zniechęcić nawet najbardziej zdeterminowane osoby.
Niezależnie jednak od tego, jak dostępne będą takie serwisy, trwałość danych i samych usług jest nie mniej ważna. Tematem bliskim trwałości danych jest również sposób, w jaki uzyskuje się dostęp oraz trzyma się te dane. Trzeba się upewnić, że tylko osoby, które powinny mieć dostęp, są w stanie odczytać tylko przeznaczone dla nich dane, a w przypadku włamania na przykład do kopii zapasowej taka kopia jest zaszyfrowana.
Ostatnim punktem, który pojawiał się podczas tworzenia tego projektu, była ekonomia. Celem było utrzymanie --- nie wliczając wstępnego kosztu zakupu komponentów --- miesięcznej ceny utrzymania całego systemu poniżej lub jak najbliżej sumy cen subskrypcji, które dałyby porównywalne rezultaty.
Wszystko to powinno również zawierać się, zgodnie z tytułem pracy, w jak największej części w kodzie, aby zminimalizować ryzyko błędu ludzkiego podczas utrzymania systemu.

### Sprawdzenie wyników

Aby całość można było zweryfikować, trzeba było znaleźć odpowiednie metryki. Ostatecznie jako odpowiednie zostały wybrane:

1. Prywatność: pokategoryzować dane ze względu na typ (np. zdjęcia, pliki, zapytania DNS, kopie zapasowe). Potem każdą z kategorii prześledzić, w którym miejscu w systemie i dla kogo jest jawna, zaszyfrowana, ma widoczne tylko metadane lub jest niedostępna.
2. Dostępność: monitorować i zapisywać czasy pozytywnego testu dostępności strony przez wyznaczoną liczbę dni, przekraczając poziom określonej dostępności w tym okresie.
3. Trwałość danych: pomyślne kopie zapasowe, powiadamianie o problemach w zdrowiu dysków oraz macierzy RAIDZ.
4. Bezpieczeństwo dostępu: niezalogowane zapytania do serwisów domyślnie przekierowują na stronę logowania, wykluczając wyjątki, a dostęp do API Kubernetesa, panelu Proxmoxa i SSH tylko z sieci prywatnej.
5. Koszt: mierzenie zużycia prądu z gniazdka oraz podliczanie opłat za zewnętrzne serwisy pomocnicze, podzielone przez koszt roczny subskrypcji o porównywalnych funkcjach i limitach.
6. Infrastruktura jako kod: wielokrotne przebiegi integracyjne w systemie powinny zawsze zwracać brak zmian lub tylko zamierzone zmiany, bez rozbieżności systemu z kodem w czasie.

## Zakres

Projekt miał kilka założeń, które musiały być spełnione, żeby zakres nie rósł bez końca. Te ograniczenia, jednocześnie tworzące wyłączenia i zakres tej pracy, to:

- Stan kodu oraz implementacji jest aktualny na dzień 2026-12-12
- Tylko jedna fizyczna maszyna jako host z Proxmoxem, który zawiera 3 maszyny wirtualne na klaster Kubernetes
- Użytek zewnętrznych serwisów jest dozwolony, gdy:
  - aplikacje lub ich dane je wymuszają, aby przetrwać lokalną awarię logiczną lub fizyczną
  - pozostałe systemy zewnętrzne wymagają reputacji, której odtworzenie jest trudne lub niemożliwe, bądź mają listę zaufanych systemów, które mogą z nimi wchodzić w interakcje --- na przykład wysyłanie wiadomości e-mail
- Brak pełnego testu odbudowy spowodowany brakiem możliwości odtworzenia identycznych warunków bez tracenia aktualnych danych
- Brak wielu fizycznych maszyn jako forma wysokiej dostępności przez swój duży nakład finansowy
- Celowe unikanie trzymania konfiguracji routera jako kodu, motywowane chęcią uniknięcia narażania pozostałych użytkowników sieci lokalnej przez nieautoryzowany dostęp do zapisu w repozytorium

## Pojęcia

### Repatriacja chmurowa --- częściowa i pełna

Roslan i in. definiują repatriację chmurową jako przeniesienie obciążeń z chmury publicznej do chmury prywatnej, własnej infrastruktury albo chmury hybrydowej [@roslan-2026, s. 410]. Czynność ta może zostać podzielona na skalę takiego przeniesienia:

- pełna --- niezależność całkowita: cała infrastruktura bądź system działa bez polegania na serwisach zewnętrznych, niezależnie od tego, jak obciążające jest takie podejście,
- częściowa --- podejście przyjęte w tym projekcie: użytkownik sam wybiera, w których częściach systemu może polegać na usługach innych firm, a w których zależy mu na samodzielności.

Pomimo że według Roslana i in. wspomniana repatriacja jest używana w kontekście firm, te same motywy --- m.in. koszt, bezpieczeństwo i suwerenność danych oraz uzależnienie od dostawcy --- są coraz częściej pożądane w kontekście użytkowników indywidualnych [@roslan-2026].

Ten temat będzie wspomniany w późniejszej części pracy między innymi w kosztach.

### Infrastruktura jako kod (Infrastructure as Code)

Wyjaśnienie tej praktyki znajduje się w książce Morrisa, gdzie IaC znaczy tyle, co infrastruktura tworzona i zmieniana kodem, nie ręcznie w konsoli ani klikaniem w panelu [@morris-iac-3, s. 2]. Sama praktyka odnosi się również do podejścia, narzędzi, wersjonowania i testowania infrastruktury [@morris-iac-3, s. 3].

Druga definicja została opisana przez Rahmana i in. jako automatyczne tworzenie maszyn wirtualnych, zasobów, zależności oraz ich konfigurowanie [@rahman-2019].

Pojęciami nieodłącznymi od tej praktyki są:

- deklaratywność --- oznacza określanie samego stanu docelowego, gdzie kroki, które osiągają ten stan, są definiowane wcześniej w samym narzędziu, więc użytkownik nie musi posiadać wiedzy potrzebnej do uzyskania tego stanu.
- idempotencja --- uzyskiwanie tego samego wyniku przy wielokrotnym uruchomieniu tych samych kroków.

### GitOps

GitOps to zbiór praktyk zdefiniowanych przez szeroką społeczność, które nazywają sposób, w jaki zmiany z repozytorium Git są przenoszone i utrzymywane w klastrze.

Najważniejszymi pojęciami w tym temacie są:

- wypychanie/zaciąganie zmian --- wprowadzenie zmian w kodzie odpowiednio na serwer zdalny oraz na wersję trzymaną lokalnie
- stan pożądany --- konfiguracja, która zawiera tylko rzeczy stałe podczas użytkowania zasobu, poza danymi aplikacji (np. przestrzeń dyskowa bazy danych bez jej zawartości)

Najdokładniejszą specyfikacją GitOps jest wersja grupy GitOps Working Group nazwana OpenGitOps, składająca się z czterech głównych zasad [@opengitops-v1].

### Zasada przechowania danych 3-2-1

To podstawowa zasada upewnienia się, że niezależnie od przyczyny nie dojdzie do utraty danych poprzez trzymanie się liczb w nazwie praktyki [@ruggiero-2012, s. 1]:

- 3 kopie chronionych danych
- na 2 różnych typach nośników danych
- gdzie 1 powinna być w innym fizycznym miejscu, na przykład w innym mieście lub chmurze

Podczas tworzenia projektu w związku z nagłym wzrostem kosztów przestrzeni dyskowej [@computerbase-2026] podjęto decyzję o utrzymaniu pochodnego typu 2-2-1, gdzie istnieją tylko 2 kopie danych, pomijając drugą kopię lokalną.

## Podobne rozwiązania

Aby odpowiednio porównać to rozwiązanie z innymi, zostały wprowadzone następujące wymagania:

- utrzymuje zasadę Infrastructure as Code
- używa narzędzi GitOps
- kod zawiera logikę nadmiarowości węzłów
- deklaratywnie zarządza sekretami
- utrzymuje kopię zapasową poza domem
- umożliwia dostęp z internetu

Udało się znaleźć dwa projekty najbliższe opisywanemu:

- `bhamm-lab` [@bhamm-lab] użytkownika `blake-hamm`, którego zadaniem jest gwarancja odbudowy każdego komponentu z kodu. Używa podobnego stosu technologicznego.
- `home-ops` [@onedr0p-home-ops] użytkownika `onedr0p` --- 3 mini komputery, na których jest zainstalowany bezpośrednio Talos Linux, Flux zamiast Argo CD oraz 1Password do haseł zamiast BWS. Autor sam deklaruje, że większość infrastruktury jest zarządzana samodzielnie, choć częściowo polega na usługach chmurowych.

## Cechy unikatowe

Ten projekt ma jednak cechy, których żaden z porównanych projektów nie spełnia:

- dostęp bezpośredni z internetu przy pomocy publicznego domowego IP, gdzie dostęp do serwisów jest zarządzany przez system logowania Authentik. Pozostałe repozytoria używają Cloudflare Tunnel bądź Authelii z WireGuardem
- użycie Bitwarden Secrets Manager zamiast 1Password lub SOPS + Vault
- żaden z wymienionych projektów nie deklaruje repatriacji lub kosztu jako jednego ze swoich celów

Jedną z cech natomiast, którą można uznać za brakującą w tym projekcie, są regularne testy odtworzenia całego systemu, przeprowadzane w projekcie `bhamm-lab`.
