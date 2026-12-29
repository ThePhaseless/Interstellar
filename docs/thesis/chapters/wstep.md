# Wstęp {.unnumbered}

Z każdym rokiem coraz częściej można zauważyć odejście firm od tradycyjnych płatności jednorazowych za gotowy produkt na rzecz subskrypcji [@lindstrom-2024, s. 257]. Wymagają one ciągłych płatności, które w dłuższym okresie przekraczają koszt jednorazowego zakupu, na przykład w Microsoft 365 [@microsoft-365-ceny], i nie dają pewności, że ich koszt nie wzrośnie [@uokik-netflix-2025].

Ta praktyka łączy się z drugą --- utrudnianiem bądź, w szczególnych przypadkach, uniemożliwianiem migracji danych pomiędzy alternatywnymi usługami [@ue-2023-2854, motywy 79, 82] [@syrmoudis-2021, s. 360, 364], co zniechęca użytkowników do rezygnacji z subskrypcji. W połączeniu ze zmiennymi cenami powoduje to sytuację, w której użytkownicy są w pewnym stopniu zmuszeni do ciągłych płatności za dane, którymi nie są w stanie w pełni zarządzać [@engels-2016].

Self-hosting został wytłumaczony już w 2023 roku [@grober-2023, s. 2492, 2496] jako praktyka utrzymywania usług pod własną kontrolą zamiast usług współdzielonych od stron trzecich. Głównymi motywami tej praktyki są prywatność i autonomia, często współistniejące ze sobą. Osoby, które własnoręcznie zarządzają swoimi usługami, nie są jednak, według późniejszej pracy [@grober-2024, s. 6057], bardziej wrażliwe na prywatność niż ogół populacji.

Równie ważne jest podejście firm. Chęć własnoręcznej ochrony sekretów firmy i tematów poufnych oraz zwiększenie komfortu pracy poprzez zmniejszenie opóźnień sieciowych to coraz większy bodziec, aby, choć tylko częściowo, przejść na zasoby zarządzane samodzielnie [@roslan-2026, s. 410, 415, 418].

W tej pracy przyjęta została definicja homelaba jako systemu w środowisku domowym (_home_) do własnoręcznego utrzymywania usług oraz nauki nowych technologii i eksperymentów (_lab_ --- _laboratory_).

Motywacją do realizacji projektu były wcześniejsze doświadczenia autora związane z samodzielnym utrzymywaniem usług sieciowych w środowisku domowym. Pierwsze rozwiązanie opierało się na serwerze FTP uruchomionym na routerze konsumenckim. Zidentyfikowane ograniczenia dotyczące bezpieczeństwa i niezawodności tego rozwiązania doprowadziły do wykorzystania dedykowanego komputera, a następnie technologii konteneryzacji.

Z powodu braku doświadczenia z terminalem modyfikacje systemu kończyły się często utratą danych, dlatego wybrano narzędzie Portainer. Używa ono bezpośrednio funkcjonalności Docker Compose, umożliwiającej definiowanie usług w jednym czytelnym pliku `compose.yaml` [@portainer-stacks; @docker-compose-docs]. Zamiast zapamiętywania uruchomionych usług i szukania ich na serwerze wystarczyło wprowadzić zmiany w przeglądarce i przechowywać kopię tego pliku. Wygoda tego rozwiązania przerodziła się w chęć posiadania jak największej części logiki w kodzie, zawartym w jednym katalogu wraz z całą historią zmian, bez potrzeby pamiętania każdego polecenia. Trudności z odtwarzaniem danych w aplikacjach skłoniły autora do poprawnego podejścia do kopii zapasowych.

Praca została podzielona na następujące rozdziały:

1. Koncepcja pracy --- problem badawczy, cel i zakres projektu
2. Podstawowe pojęcia --- definicje używane w pracy
3. Podobne rozwiązania --- omówienie i porównanie istniejących projektów oraz cechy unikatowe
4. Technologie --- wymagania, założenia, argumentacja doboru technologii oraz kryteria sukcesu projektu
5. Projekt --- aktualny stan systemu
6. Implementacja --- przygotowanie, budowa i utrzymanie systemu oraz historia jego rozwoju
7. Weryfikacja --- sprawdzenie warunków postawionych w rozdziale _Technologie_
8. Koszty --- porównanie rocznych kosztów utrzymania usług lokalnych z sumą odpowiadających im subskrypcji

Podczas tworzenia tej pracy użyto narzędzia Claude Code \citegsi{claude-code} jako wsparcia. Narzucono jednak zasady, aby upewnić się, że projekt wynika z rzeczywistego problemu, a autor pracy ma odpowiedzialność twórczą, podejmuje decyzje świadomie i osobiście oraz rozumie jej treść.

Narzędzie brało udział w:

- analizie kodu, zachowania systemu i historii repozytorium
- tworzeniu i używaniu bazy wiedzy o projekcie
  - każdy fakt z bazy został zweryfikowany z historią repozytorium
- wyszukiwaniu oraz wstępnym doborze literatury
  - wszystkie cytowane fragmenty zostały przeczytane
- planowaniu podziału materiału na rozdziały i podrozdziały
- tworzeniu schematów i wykresu na podstawie projektu i źródeł
- wstępnym recenzowaniu rozdziałów
- poprawianiu literówek, interpunkcji, słownictwa oraz spójności terminów

Narzędzie miało natomiast całkowity zakaz:

- pisania całych zdań
- dokładania nowej zawartości projektu bez powodu, np. żeby dopełnić pracę
- tworzenia całych akapitów
- wypełniania tabel

Pozostałe informacje dostępne są w wykazie narzędzi generatywnej sztucznej inteligencji na końcu pracy.
