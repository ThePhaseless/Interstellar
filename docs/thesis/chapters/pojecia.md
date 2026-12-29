# Podstawowe pojęcia {#sec:pojecia}

## Repatriacja chmurowa --- częściowa i pełna

Repatriacja chmurowa jest definiowana jako przeniesienie obciążeń z chmury publicznej do chmury prywatnej, własnej infrastruktury albo chmury hybrydowej [@roslan-2026, s. 410]. W tej pracy czynność ta została podzielona na podkategorie:

- pełna --- niezależność całkowita: cała infrastruktura bądź system działa bez polegania na usługach zewnętrznych, niezależnie od tego, jak obciążające jest takie podejście.
- częściowa --- podejście przyjęte w tym projekcie: użytkownik sam wybiera, w których częściach systemu może polegać na usługach innych firm, a w których zależy mu na samodzielności.
  - w cytowanej pracy określona jako „selektywna” [@roslan-2026, s. 418] --- tam przenoszenie wynika z opóźnień, a w tym projekcie ze względów kosztowych i prywatnościowych

Pomimo że wspomniana repatriacja jest używana w kontekście firm, te same motywy --- m.in. bezpieczeństwo i suwerenność danych oraz uzależnienie od dostawcy [@roslan-2026, s. 410] --- są również obecne w kontekście użytkowników indywidualnych [@grober-2023, s. 2496].

## Infrastruktura jako kod (IaC)

Wyjaśnienie tej praktyki znajduje się w książce Morrisa, gdzie IaC oznacza infrastrukturę tworzoną i zmienianą kodem, nie ręcznie w konsoli ani w panelu graficznym. Sama praktyka odnosi się również do podejścia, narzędzi, wersjonowania i testowania infrastruktury [@morris-iac-3, s. 2--3].

Druga definicja opisuje tę praktykę jako automatyczne tworzenie instancji lokalnych oraz zdalnych, zależności oraz ich konfigurowanie [@rahman-2019, s. 65].

Pojęciami związanymi z tą praktyką są:

- deklaratywność --- oznacza określanie samego stanu docelowego, gdzie kroki, które go osiągają, są definiowane wcześniej w samym narzędziu [@kumara-2021, rozdz. 5.2.2].
- idempotencja --- uzyskiwanie tego samego wyniku przy wielokrotnym uruchomieniu tych samych kroków [@kumara-2021, rozdz. 5.2.1].

## GitOps

GitOps to zbiór praktyk zdefiniowanych przez grupę GitOps Working Group (OpenGitOps) [@opengitops-v1], które określają sposób, w jaki zmiany z repozytorium Git są przenoszone i utrzymywane w systemie (rysunek \ref{fig:gitops}).

![Pętla uzgadniania stanu w GitOps \protect\citegsi{claude-code}](figures/gitops.tex){#fig:gitops}

Najważniejszymi pojęciami w tym temacie są:

- przesyłanie/pobieranie zmian (_push_/_pull_) --- wprowadzenie zmian w kodzie odpowiednio na serwer zdalny oraz do wersji lokalnej. W przypadku tego projektu pobieranie zmian odbywa się dzięki GitOps, a przesyłanie na infrastrukturę przez CI/CD (_Continuous Integration/Continuous Delivery_)
- stan pożądany --- cała konfiguracja wystarczająca do odtworzenia systemu, poza danymi aplikacji (np. przestrzeń dyskowa bazy danych bez jej zawartości) [@opengitops-glossary]
- dryf --- różnica między aktualnym stanem systemu a tym zdefiniowanym [@opengitops-glossary]

Definicja OpenGitOps składa się z czterech głównych zasad:

- deklaratywności
- wersjonowania i niezmienności
- automatycznie pobieranego stanu
- stale utrzymywanego stanu z cofaniem dryfu

## SLI i SLO

- SLI (_Service Level Indicator_, wskaźnik poziomu usługi) --- mierzalna forma działania usługi [@sre-book, rozdz. 4]
- SLO (_Service Level Objective_, cel poziomu usługi) --- cel SLI, który ma zostać osiągnięty [@sre-book, rozdz. 4]

## Zasada przechowywania danych 3-2-1

Zasada 3-2-1 to podstawowa metoda zmniejszania ryzyka utraty danych, opisana liczbami w jej nazwie [@ruggiero-2012, s. 1, 5]:

- 3 kopie chronionych danych
- na 2 różnych typach nośników danych
- gdzie 1 powinna być w innym fizycznym miejscu, na przykład w chmurze

Podczas tworzenia projektu, w związku z nagłym wzrostem kosztów przestrzeni dyskowej [@computerbase-2026], podjęto decyzję o utrzymaniu pochodnego typu 2-2-1 (rysunek \ref{fig:kopie-321}). Istnieją w nim 2 kopie danych --- jedna na domowych dyskach HDD i SSD, a druga na zasobach chmurowych --- pomijając dodatkową kopię lokalną.

![Zasada 3-2-1 i jej wariant użyty w projekcie \protect\citegsi{claude-code}](figures/kopie-321.tex){#fig:kopie-321}
