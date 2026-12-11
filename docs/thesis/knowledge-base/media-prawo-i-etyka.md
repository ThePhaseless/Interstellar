# Media: stan prawny, ocena elementów stosu i ścieżka legalnych źródeł

Materiał pomocniczy do opisu części medialnej homelabu: Jellyfin, Sonarr, Radarr, Prowlarr, qBittorrent, Seerr, Bazarr, Byparr. Zbiera przepisy, orzeczenia i poglądy doktryny, fakty z repo i przykłady zastrzeżeń z innych tekstów. To nie jest porada prawna. Przy każdym punkcie podaję, co mówi źródło, a miejsca, w których polskie prawo nie jest rozstrzygnięte, oznaczam jako sporne. Gotowego zastrzeżenia do pracy plik celowo nie zawiera.

Stan na 2026-12-08: repo na commicie [`cf37e42`](https://github.com/ThePhaseless/Interstellar/commit/cf37e42). Oznaczenia jak w [README.md](README.md): [plik …], [commit …], [źródło: …, dostęp …], [wniosek], [nieznane]. Daty dostępu do stron to 2026-12-08, o ile nie podano innej.

## 1. Stan prawny

### 1.1. Tekst ustawy

- Ustawa z dnia 4 lutego 1994 r. o prawie autorskim i prawach pokrewnych, tekst jednolity Dz.U. 2025 poz. 24 (obwieszczenie Marszałka Sejmu z 6.12.2024, ogłoszone 9.01.2025, stan prawny na 2024-12-03). Status aktu: „akt posiada tekst jednolity”, obowiązujący [źródło: <https://eli.gov.pl/api/acts/DU/1994/83>, <https://eli.gov.pl/api/acts/DU/2025/24>].
- Po tekście jednolitym ustawę zmieniły jeszcze dwie ustawy. Dz.U. 2026 poz. 1296 (w mocy od 2026-11-06) zmienia w tej ustawie tylko art. 22¹ ust. 3 (odesłanie do aktu o usługach cyfrowych). Dz.U. 2026 poz. 1477 (w mocy od 2026-11-10) zmienia art. 35¹ ust. 7 o wynagrodzeniu za użyczanie egzemplarzy przez biblioteki i dodaje art. 127² o limitach wydatków na lata 2026–2035. Żadna z nich nie zmienia przepisów cytowanych niżej [źródło: <https://eli.gov.pl/api/acts/DU/2026/1296/text/O/D20261296.pdf>, <https://eli.gov.pl/api/acts/DU/2026/1477/text/O/D20261477.pdf>].
- Cytaty przepisów pochodzą z tekstu ujednoliconego Kancelarii Sejmu (stopka „2026-10-16”, czyli sprzed obu zmian z 2026) [źródło: <https://eli.gov.pl/api/acts/DU/2025/24/text/U/D20250024Lj.pdf>]. Sprawdziłem je z tekstem obwieszczenia w wersji opublikowanej [źródło: <https://eli.gov.pl/api/acts/DU/2025/24/text/T/D20250024L.pdf>]. ISAP (isap.sejm.gov.pl) i API Sejmu zwracały stronę weryfikacji, dlatego dane wziąłem z eli.gov.pl. To ten sam akt w tym samym publikatorze.

### 1.2. Dozwolony użytek prywatny

> Art. 23. 1. Bez zezwolenia twórcy wolno nieodpłatnie korzystać z już rozpowszechnionego utworu w zakresie własnego użytku osobistego. […]
> 2. Zakres własnego użytku osobistego obejmuje korzystanie z pojedynczych egzemplarzy utworów przez krąg osób pozostających w związku osobistym, w szczególności pokrewieństwa, powinowactwa lub stosunku towarzyskiego.

> Art. 6. 1. W rozumieniu ustawy: […] 3) utworem rozpowszechnionym jest utwór, który za zezwoleniem twórcy został w jakikolwiek sposób udostępniony publicznie;

> Art. 35. Dozwolony użytek nie może naruszać normalnego korzystania z utworu lub godzić w słuszne interesy twórcy.

> Art. 77. 1. Do programów komputerowych nie stosuje się przepisów art. 16 pkt 3–5, art. 20, art. 23, […]

- Tekst art. 23 nie mówi nic o legalności źródła kopii. Wymaga tylko, żeby utwór był już rozpowszechniony za zgodą twórcy [plik ustawy, art. 23 ust. 1, art. 6 ust. 1 pkt 3].
- Programów komputerowych art. 23 nie obejmuje (art. 77 ust. 1). Ślęzak zwraca na to uwagę przy „ściąganiu” oprogramowania [źródło: Ślęzak 2022, przyp. 1, <https://journals.law.uj.edu.pl/TPP/article/download/1033/615/4514>].
- Zintegrowana Platforma Edukacyjna (gov.pl) w materiale „Stosowanie prawa autorskiego” wymienia jako dozwolony użytek m.in. „wykonać kopię płyty CD” i „pobrać plik z muzyką ze strony WWW”. Dodaje też, że „udostępnianie dzieł innych twórców w sieci […] jest zakazane”. Ten sam materiał nie omawia źródła kopii ani zabezpieczeń [źródło: <https://zpe.gov.pl/pdf/PbFjS2EKQ>]. To materiał edukacyjny, nie wykładnia.

### 1.3. Pobieranie z nielegalnego źródła

TSUE, wyrok z 10.04.2014, C-435/12 ACI Adam (ECLI:EU:C:2014:254). Spór dotyczył opłaty od czystych nośników w Niderlandach, ale Trybunał wyłożył przy tym sam wyjątek kopii prywatnej:

> 41 Z powyższych rozważań wynika, że art. 5 ust. 2 lit. b) dyrektywy 2001/29 należy interpretować w ten sposób, że nie obejmuje on przypadków sporządzania kopii na użytek prywatny z nielegalnego źródła.

Sentencja, pkt 1: prawo Unii „stoi […] na przeszkodzie obowiązywaniu uregulowania krajowego takiego jak omawiane w postępowaniu głównym, które nie rozróżnia sytuacji, w której źródło służące za podstawę sporządzenia kopii na użytek prywatny jest legalne, od sytuacji, w której źródło to jest nielegalne” [źródło: <https://eur-lex.europa.eu/legal-content/PL/TXT/?uri=CELEX:62012CJ0435>; tekst czytany przez <http://publications.europa.eu/resource/celex/62012CJ0435.POL>, bo EUR-Lex odpowiadał wyzwaniem WAF], [komunikat prasowy TSUE nr 58/14: <https://curia.europa.eu/jcms/upload/docs/application/pdf/2014-04/cp140058pl.pdf>].

W sprawie innego wyjątku, tymczasowego zwielokrotnienia z art. 5 ust. 1 dyrektywy, podobnie orzekł TSUE w wyroku z 26.04.2017, C-527/15 Stichting Brein (Filmspeler), sentencja pkt 2: tymczasowe zwielokrotnienie przy strumieniowaniu „z witryny internetowej należącej do osoby trzeciej, oferującej te utwory bez zgody podmiotów praw autorskich, nie spełnia przesłanek” wyjątku z art. 5 ust. 1 i 5 dyrektywy [źródło: <https://eur-lex.europa.eu/legal-content/PL/TXT/?uri=CELEX:62015CJ0527>].

W Polsce kwestia jest nierozstrzygnięta, a doktryna podzielona, bo art. 23 nie odróżnia źródeł legalnych od nielegalnych (pkt 1.2).

- Gołba i Rodak (2017): gramatyczna wykładnia sentencji ACI Adam „wydaje się wskazywać jedynie interpretację restrykcyjną”. Autorzy uznają, że na gruncie obecnej ustawy „rozsądniejsze […] wydaje się przyjęcie w Polsce (w tym momencie) obowiązywania wykładni zgodnej z poglądem restrykcyjnym” [źródło: Ł. Gołba, W. Rodak, „Nowa przesłanka dozwolonego użytku prywatnego? Legalność kopii źródłowej w świetle art. 23…”, Transformacje Prawa Prywatnego 1/2017, s. 39–73, cytaty s. 66, <https://journals.law.uj.edu.pl/TPP/article/download/612/330/3409>].
- Ślęzak (2022): „Póki wskazany przepis nie zostanie znowelizowany, należy przyjmować, że dozwolony użytek prywatny obejmuje także »ściąganie« nielegalnych kopii z Internetu”. Do zmiany prawa potrzebna jest jego zdaniem nowelizacja art. 23 ust. 1. Spór opisuje tak: „Sporu tego nie zakończyło nawet wydanie przez TSUE orzeczenia w sprawie ACI Adam BV”. Jako zwolenników nowelizacji wymienia m.in.: R. Markiewicz, J. Barta i R. Markiewicz, B. Błońska, S. Stanisławska-Kloc, A. Żyrek. Jako zwolenników poglądu, że nowelizacja nie jest potrzebna: O. Tułodziecki, M. Czerniawski [źródło: P. Ślęzak, „Głos w sprawie wymogu legalności kopii filmowych w ramach instytucji dozwolonego użytku prywatnego”, Transformacje Prawa Prywatnego 1/2022, s. 77–90, cytaty s. 77 i 86, <https://journals.law.uj.edu.pl/TPP/article/download/1033/615/4514>]. Nazwiska z jego przypisów podaję za nim. Tych prac nie czytałem.
- Ślęzak zaznacza też, że filmu jeszcze nierozpowszechnionego art. 23 nie obejmuje w żadnym wariancie (s. 80–81, ten sam artykuł).
- Polskiego orzeczenia, które rozstrzygałoby kwestię źródła przy art. 23, nie znalazłem [nieznane: przeszukano SAOS i wyszukiwarkę WWW; komentarzy w Legalis/LEX nie sprawdzałem].
- Przykład niepewności w praktyce: w 2012 r. Policja Podlaska napisała: „Samo ściąganie filmów z internetu nie jest nielegalne”. Potem zdjęła ten tekst, a naczelnik wydziału gospodarczego KWP w Białymstoku odpisał redakcji, że artykuł „w niektórych aspektach jest zdeaktalizowany” [sic] [źródło wtórne: <https://niebezpiecznik.pl/post/policja-sciaganie-filmow-z-internetu-nie-jest-nielegalne-i-nie-grozi-za-to-odpowiedzialnosc-karna/>; wpis sprzed wyroku ACI Adam].

### 1.4. Udostępnianie i seedowanie w BitTorrent

> Art. 50. Odrębne pola eksploatacji stanowią w szczególności: […] 3) w zakresie rozpowszechniania utworu w sposób inny niż określony w pkt 2 – publiczne wykonanie, wystawienie, wyświetlenie, odtworzenie oraz nadawanie i reemitowanie, a także publiczne udostępnianie utworu w taki sposób, aby każdy mógł mieć do niego dostęp w miejscu i w czasie przez siebie wybranym.

> Art. 116. 1. Kto bez uprawnienia albo wbrew jego warunkom rozpowszechnia cudzy utwór w wersji oryginalnej albo w postaci opracowania, artystyczne wykonanie, fonogram, wideogram lub nadanie, podlega grzywnie, karze ograniczenia wolności albo pozbawienia wolności do lat 2.
> 2. Jeżeli sprawca dopuszcza się czynu określonego w ust. 1 w celu osiągnięcia korzyści majątkowej, podlega karze pozbawienia wolności do lat 3. […]
> 4. Jeżeli sprawca czynu określonego w ust. 1 działa nieumyślnie, podlega grzywnie, karze ograniczenia wolności albo pozbawienia wolności do roku.

> Art. 117. 1. Kto bez uprawnienia albo wbrew jego warunkom w celu rozpowszechnienia utrwala lub zwielokrotnia cudzy utwór […], podlega grzywnie, karze ograniczenia wolności albo pozbawienia wolności do lat 2.

> Art. 122. Ściganie przestępstw określonych w art. 116 ust. 1, 2 i 4, art. 117 ust. 1, art. 118 ust. 1, art. 118¹ oraz art. 119 następuje na wniosek pokrzywdzonego.

Odpowiedzialność cywilną (zaniechanie, usunięcie skutków, naprawienie szkody, wydanie korzyści) przewiduje art. 79 ust. 1 [plik ustawy].

TSUE, wyrok z 17.06.2021, C-597/19 Mircom, sentencja pkt 1: podawaniem do publicznej wiadomości jest „zamieszczanie z urządzenia końcowego użytkownika sieci równorzędnej (peer-to-peer), na urządzeniu końcowym innych użytkowników tej sieci, uprzednio pobranych przez tego użytkownika segmentów pliku medialnego zawierającego chroniony utwór”. Trybunał dodaje: „Bez znaczenia jest przy tym to, że ze względu na konfigurację oprogramowania do wymiany plików BitTorrent client zamieszczanie to odbywa się automatycznie w sytuacji, gdy użytkownik zarejestrował to oprogramowanie […] po należytym poinformowaniu go o jego właściwościach” [źródło: <https://eur-lex.europa.eu/legal-content/PL/TXT/?uri=CELEX:62019CJ0597>].

TSUE, wyrok z 14.06.2017, C-610/15 Stichting Brein (Ziggo, The Pirate Bay): publicznym udostępnianiem jest prowadzenie platformy, która indeksuje metadane i udostępnia wyszukiwarkę torrentów. Pojęcie „publiczności” „dotyczy nieokreślonej liczby potencjalnych odbiorców i dodatkowo zakłada dość szeroki krąg osób” (pkt 27) [źródło: <https://eur-lex.europa.eu/legal-content/PL/TXT/?uri=CELEX:62015CJ0610>]. Wyrok dotyczy operatorów platform. O prywatnym użytkowniku wyszukiwarki indeksów, takim jak Prowlarr, nic nie mówi, więc każde przeniesienie go na tę sytuację to [wniosek].

Polskie sądy:

- SO w Gliwicach, VI Ka 815/13, wyrok z 24.01.2014. Sąd odwoławczy wytknął sądowi I instancji pominięcie tego, że oskarżony pobierał przez torrenty, „których istotą działania jest to, że użytkownik w czasie pobierania wysyła fragmenty pliku innym użytkownikom” [źródło: <https://www.saos.org.pl/judgments/55968>].
- SO Warszawa-Praga w Warszawie, VI Ka 1056/17. Utrzymano w mocy skazanie z art. 116 ust. 1 za rozpowszechnianie przez program p2p 10 473 plików mp3 (kara ograniczenia wolności i nawiązka 4000 zł). Data: w treści wyroku 17.05.2018, w bazie SAOS 30.05.2018. Sąd pisze, że „przeciętny użytkownik komputera i Internetu jest świadom tego, że pobierając pliki za pośrednictwem takich programów, równocześnie je udostępnia”, i przypisuje oskarżonemu zamiar ewentualny [źródło: <https://www.saos.org.pl/judgments/356777>]. Sąd napisał też, że przestępstwo z art. 116 ust. 1 „może być popełnione jedynie umyślnie”. Działanie nieumyślne to osobny typ z art. 116 ust. 4 [plik ustawy].

Z tych źródeł wynika, że pobieranie przez BitTorrent zwykle oznacza jednoczesne udostępnianie. Przy udostępnianiu spór o źródło z pkt 1.3 nie ma znaczenia, bo art. 23 nie obejmuje udostępniania poza kręgiem osobistym. Podobnie pisze Ślęzak o umieszczaniu kopii na serwerze: „środowisko internautów jest nazbyt szerokie, aby uznać je za ludzi związanych więziami towarzyskimi” (s. 81) [wniosek z Mircom, SO Warszawa-Praga i art. 23 ust. 2].

### 1.5. Zabezpieczenia techniczne (DRM, zabezpieczenia płyt)

> Art. 6. 1. […] 10) technicznymi zabezpieczeniami są wszelkie technologie, urządzenia lub ich elementy, których przeznaczeniem jest zapobieganie działaniom lub ograniczenie działań umożliwiających korzystanie z utworów lub artystycznych wykonań z naruszeniem prawa;
> 11) skutecznymi technicznymi zabezpieczeniami są techniczne zabezpieczenia umożliwiające podmiotom uprawnionym kontrolę nad korzystaniem z chronionego utworu lub artystycznego wykonania poprzez zastosowanie kodu dostępu lub mechanizmu zabezpieczenia, w szczególności szyfrowania, zakłócania lub każdej innej transformacji utworu lub artystycznego wykonania lub mechanizmu kontroli zwielokrotniania, które spełniają cel ochronny;

> Art. 79. […] 6. Przepis ust. 1 stosuje się odpowiednio w przypadku usuwania lub obchodzenia technicznych zabezpieczeń przed dostępem, zwielokrotnianiem lub rozpowszechnianiem utworu, jeżeli działania te mają na celu bezprawne korzystanie z utworu.

> Art. 118¹. 1. Kto wytwarza urządzenia lub ich komponenty przeznaczone do niedozwolonego usuwania lub obchodzenia skutecznych technicznych zabezpieczeń przed odtwarzaniem, przegrywaniem lub zwielokrotnianiem utworów lub przedmiotów praw pokrewnych albo dokonuje obrotu takimi urządzeniami lub ich komponentami, albo reklamuje je w celu sprzedaży lub najmu, podlega grzywnie, karze ograniczenia wolności albo pozbawienia wolności do lat 3.
> 2. Kto posiada, przechowuje lub wykorzystuje urządzenia lub ich komponenty, o których mowa w ust. 1, podlega grzywnie, karze ograniczenia wolności albo pozbawienia wolności do roku.

> Art. 77¹. Uprawniony może domagać się od użytkownika programu komputerowego zniszczenia posiadanych przez niego środków technicznych (w tym programów komputerowych), których jedynym przeznaczeniem jest ułatwianie niedozwolonego usuwania lub obchodzenia technicznych zabezpieczeń programu.

Co mówi prawo UE: dyrektywa 2001/29, art. 6 ust. 4 akapit pierwszy, nakazuje państwom zapewnić korzystanie z niektórych wyjątków mimo zabezpieczeń. Kopii prywatnej (art. 5 ust. 2 lit. b) dotyczy akapit drugi, według którego państwo „może także podjąć tego rodzaju środki”, czyli nie musi [źródło: <https://eur-lex.europa.eu/legal-content/PL/TXT/?uri=CELEX:32001L0029>, art. 6 ust. 1–4].

W polskiej ustawie nie ma przepisu wykonującego art. 6 ust. 4, czyli takiego, który pozwalałby albo nakazywał umożliwić kopię prywatną mimo zabezpieczenia. Słowo „zabezpiecze…” w znaczeniu technicznym występuje w tekście jednolitym tylko w art. 6 ust. 1 pkt 10–11, art. 77¹, art. 79 ust. 6 i art. 118¹ [wniosek z przeszukania tekstu ujednoliconego].

Wykładnia jest sporna:

- Za tym, że polska ustawa kopii prywatnej nie blokuje: art. 79 ust. 6 wymaga celu „bezprawne korzystanie”, a art. 6 ust. 1 pkt 10 definiuje zabezpieczenia jako środki przeciw korzystaniu „z naruszeniem prawa”. Kępiński i Kleban uważają, że odwołanie do bezprawności „gwarantuje równowagę” i że polskie przepisy „nie ograniczają także uprawnień użytkownika utworu przysługujących mu na podstawie przepisów o dozwolonym użytku” [źródło wtórne: E. Konopczyńska, „Granice dozwolonego użytku prywatnego”, Centrum Cyfrowe 2013, s. 22–23, <https://centrumcyfrowe.pl/wp-content/uploads/2013/02/Granice-dozwolonego-u%C5%BCytku-prywatnego.pdf>, streszcza M. Kępiński, B. Kleban w: „Granice prawa autorskiego”, 2010].
- Przeciw temu: Kawecki i Kozieł piszą, że „zgodnie z przepisami ustawy […] obchodzenie zabezpieczeń przed kopiowaniem jest nielegalne”, a art. 118¹ ust. 2 karze samo wykorzystanie urządzeń. Widzą w tym sprzeczność z prawem do kopii zakupionego filmu i proponują wyłączenie odpowiedzialności dla osób korzystających z ustawowego uprawnienia [źródło: M. Kawecki, K. Kozieł, „Systemy DRM a dozwolony użytek – propozycje zmian”, Internetowy Przegląd Prawniczy TBSP UJ 2012 nr 2(9), s. 15–20, cytaty s. 18 i 20, <https://ruj.uj.edu.pl/xmlui/handle/item/50463>].
- Czy art. 118¹ obejmuje programy komputerowe: według Kaweckiego i Kozieła nie, bo przepis mówi o „urządzeniach lub ich komponentach”, czyli o rzeczach materialnych, a przepisu karnego nie wolno wykładać rozszerzająco (przyp. 16). Art. 77¹ wymienia programy wprost („środków technicznych (w tym programów komputerowych)”), a art. 118¹ tego nie robi [plik ustawy]. Orzeczenia, które by to rozstrzygało, nie znalazłem [nieznane].
- Centrum Cyfrowe w stanowisku z 31.01.2014: „nie jest jasne, czy prawo dopuszcza obchodzenia zabezpieczeń w celu wykonania uprawnień z tytułu dozwolonego użytku”, a „jak zauważa Ministerstwo Kultury przepis art. 118¹ jest nazbyt restrykcyjny” [źródło wtórne: <https://centrumcyfrowe.pl/czytelnia/stanowisko-w-sprawie-przepisow-karnych-z-ustawy-o-prawie-autorskim-i-prawach-pokrewnych/>]. Dokumentu ministerstwa nie odnalazłem [nieznane].

### 1.6. Kopia własnej płyty

- Kupiona płyta to egzemplarz utworu rozpowszechnionego za zgodą uprawnionych, więc spór o nielegalne źródło (pkt 1.3) jej nie dotyczy. Zrobienie kopii na własny użytek mieści się w brzmieniu art. 23 ust. 1, a jej oglądanie przez domowników w art. 23 ust. 2 [wniosek z art. 23 i art. 6 ust. 1 pkt 3]. ZPE podaje wprost przykład „wykonać kopię płyty CD” (pkt 1.2).
- Granice: „pojedyncze egzemplarze”, krąg osób w związku osobistym i art. 35 [plik ustawy]. Wystawienie kopii poza ten krąg to już udostępnianie (pkt 1.4) [wniosek].
- Komercyjne DVD i Blu-ray mają zwykle szyfrowanie (CSS, AACS, BD+). MakeMKV pisze o sobie, że „Reads Blu-ray discs protected with latest versions of AACS and BD+” [źródło: <https://www.makemkv.com/>]. Każdy rip takiej płyty wchodzi więc w spór z pkt 1.5. Czy dane zabezpieczenie jest „skuteczne” w rozumieniu art. 6 ust. 1 pkt 11, jest kwestią faktów i nie sprawdzałem tego dla CSS ani AACS [nieznane].
- Płyty bez zabezpieczeń (np. własne nagrania, część wydań CD) tego problemu nie mają [wniosek].

## 2. Co z tego wynika dla elementów stosu

Tabela ocenia czynności i nie pozwala na wnioski o autorze. Repo pokazuje konfigurację, ale nie mówi, co pobrano (pkt 3).

| Element | Czynność | Ocena według źródeł | Źródło |
| --- | --- | --- | --- |
| Sonarr, Radarr, Prowlarr, qBittorrent, Jellyfin, Seerr, Bazarr | samo oprogramowanie | Projekty o otwartym kodzie i ogólnym przeznaczeniu. Opisy własne: Sonarr „Smart PVR for newsgroup and bittorrent users.”, Radarr „Movie organizer/manager for usenet and torrent users.”, Prowlarr „indexer manager/proxy […] supporting management of both Torrent Trackers and Usenet Indexers.”, qBittorrent „qBittorrent BitTorrent client”, Jellyfin „The Free Software Media System”. Licencje: GPL-3.0 (Sonarr, Radarr, Prowlarr, Bazarr), GPL-2.0 (Jellyfin), MIT (Seerr), qBittorrent GPLv2+/GPLv3+ z wyjątkiem w COPYING. Ustawa nie zakazuje narzędzi ogólnego przeznaczenia. Szczególny przepis o narzędziach dotyczy tylko urządzeń do obchodzenia zabezpieczeń (art. 118¹), a te aplikacje zabezpieczeń nie obchodzą [wniosek] | GitHub API, opisy repozytoriów [źródło: <https://github.com/Sonarr/Sonarr>, <https://github.com/Radarr/Radarr>, <https://github.com/Prowlarr/Prowlarr>, <https://github.com/qbittorrent/qBittorrent>, <https://github.com/jellyfin/jellyfin>, <https://github.com/seerr-team/seerr>, <https://github.com/morpheus65535/bazarr>]; licencje też w [KB [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.1] |
| qBittorrent | pobieranie treści udostępnionych legalnie (dystrybucje Linuksa, licencje CC, domena publiczna) | zgodne z prawem, bo udostępnienie i dalsze dzielenie się odbywa się za zgodą uprawnionych [wniosek] | art. 17, art. 23 |
| qBittorrent | pobieranie utworu wrzuconego bez zgody uprawnionych | sporne w Polsce: według TSUE wyjątek nie obejmuje nielegalnych źródeł, a polska doktryna jest podzielona (pkt 1.3) | ACI Adam pkt 41; Gołba, Rodak 2017; Ślęzak 2022 |
| qBittorrent | seedowanie, czyli wysyłanie fragmentów innym uczestnikom roju | publiczne udostępnienie, także przy wysyłaniu automatycznym; bez zgody uprawnionych to naruszenie (art. 79) i możliwy czyn z art. 116 | Mircom, sentencja pkt 1; SO Warszawa-Praga VI Ka 1056/17; SO Gliwice VI Ka 815/13 |
| Prowlarr | wyszukiwanie w indeksach torrentów i Usenetu | ocena zależy od indeksu i treści. Ziggo dotyczy operatora platformy, nie użytkownika wyszukiwarki [wniosek] | Ziggo, sentencja |
| Sonarr, Radarr | wybór wydania, wysłanie do klienta, import, zmiana nazw | automatyzują czynności z wierszy o qBittorrent. Przy własnych ripach to tylko porządkowanie plików (pkt 4) [wniosek] | Servarr Wiki (pkt 4) |
| Seerr | prośba użytkownika z grupy `watchers` uruchamia wyszukiwanie w Radarr lub Sonarr | sam nie pobiera, ocena jak w wierszach wyżej. Prośbę może złożyć osoba spoza domu (pkt 3.4) [wniosek] | [plik [`Terraform/apps/authentik.tf`](../../../Terraform/apps/authentik.tf)] |
| Bazarr | pobieranie napisów | napisy do filmu to zwykle tłumaczenie dialogów, czyli opracowanie w rozumieniu art. 2 ust. 1 [wniosek]. Legalność zależy od źródła napisów, którego repo nie podaje [nieznane] | art. 2 ust. 1–2 |
| Byparr | rozwiązywanie wyzwań antybotowych Cloudflare dla Prowlarra | Cloudflare chroni stronę przed botami, nie utwór przed korzystaniem z naruszeniem prawa (art. 6 ust. 1 pkt 10), więc to raczej nie „techniczne zabezpieczenie” z ustawy [wniosek, nierozstrzygnięte]. Byparr pochodzi z przestrzeni nazw właściciela repo i opisuje się jako „Get your valid antibot cookies yourself!” | [plik [`Kubernetes/apps/byparr/deployment.yaml`](../../../Kubernetes/apps/byparr/deployment.yaml)], [źródło: <https://github.com/ThePhaseless/Byparr>] |
| Jellyfin | odtwarzanie biblioteki domownikom | art. 23 ust. 2: krąg osób pozostających w związku osobistym | art. 23 ust. 2 |
| Jellyfin | strumieniowanie przez internet znajomym z grupy `watchers` | sporne: czy to jeszcze „stosunek towarzyski” z art. 23 ust. 2, czy już publiczne udostępnianie (art. 50 pkt 3; „publiczność” według Ziggo pkt 27). Źródła rozstrzygającego zamknięty krąg znajomych nie znalazłem [nieznane] | art. 23 ust. 2, art. 50 pkt 3, Ziggo pkt 27; Ślęzak 2022 s. 81 |
| MakeMKV (narzędzie spoza repo) | rip płyty z AACS lub BD+ | sporne: kopia mieści się w art. 23, ale obejście zabezpieczeń ocenia się różnie (pkt 1.5) | art. 79 ust. 6, art. 118¹; Kawecki, Kozieł 2012; Konopczyńska 2013 |
| HandBrake (narzędzie spoza repo) | transkodowanie ripu bez zabezpieczeń | HandBrake „does not defeat or circumvent copy protection of any kind”, więc sam nie wchodzi w art. 118¹ [wniosek] | [źródło: <https://handbrake.fr/docs/en/1.7.0/introduction/about.html>] |

## 3. Fakty z repo

### 3.1. Czy qBittorrent seeduje

- Kontener startowy ustawia limity udostępniania: `Session\GlobalMaxRatio = 2`, `Session\GlobalMaxSeedingMinutes = 10080` (7 dni), `Session\ShareLimitAction = Stop` [plik [`Kubernetes/apps/qbittorrent/scripts/config-init.sh`](../../../Kubernetes/apps/qbittorrent/scripts/config-init.sh)]. Seedowanie jest więc włączone i trwa do osiągnięcia limitu.
- W qBittorrent 5.3.0 (obraz `linuxserver/qbittorrent:5.3.0` [plik [`Kubernetes/apps/qbittorrent/deployment.yaml`](../../../Kubernetes/apps/qbittorrent/deployment.yaml)]) domyślny tryb `ShareLimitsMode` to `MatchAny`. Torrent zatrzymuje się po osiągnięciu którejkolwiek granicy: ratio 2 albo 7 dni od ukończenia. Repo nie ustawia tego klucza [źródło: <https://raw.githubusercontent.com/qbittorrent/qBittorrent/release-5.3.0/src/base/bittorrent/sessionimpl.cpp>, `SessionImpl::processTorrentShareLimits` i konstruktor `m_shareLimitsMode`].
- Historia limitów (wszystkie zmiany z 2026-07-21): najpierw ratio 3, 60 minut i akcja `Remove`, z opisem „stop seeding after import to reduce Storage pool idle reads” [commit [`ab5882d`](https://github.com/ThePhaseless/Interstellar/commit/ab5882d), 2026-07-21], [commit [`5512bb7`](https://github.com/ThePhaseless/Interstellar/commit/5512bb7), 2026-07-21]. Tego samego dnia „relax seeding ratio to 2, week limit, Stop action” [commit [`80d4997`](https://github.com/ThePhaseless/Interstellar/commit/80d4997), 2026-07-21]. Skrypt przeniesiono do pliku bez zmiany wartości [commit [`7f552f8`](https://github.com/ThePhaseless/Interstellar/commit/7f552f8), 2026-08-31]. Powód zmiany pierwszych limitów na łagodniejsze repo podaje tylko w tytule commita [nieznane].
- Sonarr i Radarr mają `remove_completed_downloads = true` [plik [`Terraform/apps/servarr.tf`](../../../Terraform/apps/servarr.tf)]. Według Servarr Wiki opcja ta usuwa pobranie z klienta, gdy torrent jest „stopped/complete”, czyli po osiągnięciu limitów udostępniania [źródło: <https://wiki.servarr.com/radarr/settings>].
- Limity faktyczne mogą być inne niż globalne [nieznane]. Repo nie zawiera limitów na torrent, limitów kategorii qBittorrenta (Sonarr i Radarr przypisują kategorie `tv_category` i `movie_category`) ani „Seed Ratio”/„Seed Time” per indeks w Sonarr i Radarr, które według Servarr Wiki nadpisują ustawienia klienta [źródło: <https://wiki.servarr.com/radarr/settings>].
- Prędkość wysyłania: repo ustawia tylko alternatywny limit 36621 KiB/s (ok. 300 Mbit/s), który działa wyłącznie w trybie alternatywnym. Zwykłego limitu wysyłania repo nie ustawia [plik [`config-init.sh`](../../../Kubernetes/apps/qbittorrent/scripts/config-init.sh)]. Ustawienia z interfejsu WWW nie są w repo [nieznane].
- Port przychodzący: Service `qbittorrent` jest typu ClusterIP z portem 6881 TCP/UDP [plik [`Kubernetes/apps/qbittorrent/service.yaml`](../../../Kubernetes/apps/qbittorrent/service.yaml)]. W przestrzeni `media` obowiązuje `default-deny-ingress`, a do qBittorrenta wpuszczany jest tylko port 8080 (Traefik oraz Sonarr, Radarr i Decluttarr) [plik [`Kubernetes/apps/networkpolicies/media.yaml`](../../../Kubernetes/apps/networkpolicies/media.yaml)]. Inni uczestnicy roju nie mogą więc nawiązać połączenia z zewnątrz [wniosek]. Wysyłanie i tak się odbywa, bo połączenia wychodzące do innych uczestników też służą do przesyłania fragmentów [wniosek z działania protokołu opisanego w Mircom pkt 1 i w wyroku SO Gliwice].
- Seedowanie widać też w dokumentacji repo. „Mark as failed” w Sonarr i Radarr „on a torrent that is still seeding” zostawia sieroty `.nfs*` [plik [`AGENTS.md`](../../../AGENTS.md)], a konfiguracja copyparty ostrzega przed usuwaniem pliku, który „a torrent still seeds” [plik [`Kubernetes/apps/copyparty/copyparty.conf`](../../../Kubernetes/apps/copyparty/copyparty.conf)].

### 3.2. VPN dla ruchu torrentów

- Repo nie zawiera VPN dla qBittorrenta. W `Kubernetes/apps` nie ma Gluetuna, WireGuarda ani OpenVPN, a `git log main -i -S` dla `gluetun`, `VPN_ENABLED` i `openvpn` nic nie zwraca. WireGuard występuje w historii `main` tylko jako tunel VPS → DMZ z 2024 r. i serwer `wg-easy` w `compose.proxy.yaml` (od commitu `aa165aea` z 2025-09-14 do `bc916664` z 2025-12-17), czyli dostęp zdalny, nie trasa dla torrentów [wniosek: przeszukanie repo i historii `main`]. Brak w repo nie wyklucza VPN skonfigurowanego poza nim (np. na routerze) [nieznane].
- Przestrzeń `media` nie ma polityki ruchu wychodzącego (reguły `Egress` są tylko w [`Kubernetes/apps/networkpolicies/pelican.yaml`](../../../Kubernetes/apps/networkpolicies/pelican.yaml)). Ruch BitTorrent wychodzi więc z węzła przez NAT routera i ma publiczny adres domu [wniosek; o NAT i adresie domowym zob. [`CLAUDE.md`](../../../CLAUDE.md), Key Gotchas].
- Exit node Tailscale na `carbon` służy klientom (telefon, laptop), a nie podom [KB [odtwarzanie-i-koszty.md](odtwarzanie-i-koszty.md)], [wniosek].

### 3.3. Indeksy

- Indeksów w Prowlarrze nie konfiguruje Terraform. [`Terraform/apps/servarr.tf`](../../../Terraform/apps/servarr.tf) zawiera tylko proxy `prowlarr_indexer_proxy_flaresolverr` (Byparr), aplikacje Sonarr i Radarr oraz powiadomienia. Indeksy dodawano „via UI/API” [commit [`7855699`](https://github.com/ThePhaseless/Interstellar/commit/7855699), 2026-08-08].
- Nazwy w repo: 1337x i EZTV. Commit [`7855699`](https://github.com/ThePhaseless/Interstellar/commit/7855699) (2026-08-08) dodał dla nich własne definicje i proxy, commit [`c854fe2`](https://github.com/ThePhaseless/Interstellar/commit/c854fe2) (2026-11-05) zastąpił je wbudowanymi definicjami Prowlarra. [`Kubernetes/AGENTS.md`](../../../Kubernetes/AGENTS.md) wymieniał te indeksy z nazwy jeszcze 2026-12-07 [plik [`Kubernetes/AGENTS.md`](https://github.com/ThePhaseless/Interstellar/blob/e51499c/Kubernetes/AGENTS.md) w `e51499c`]; PR porządków z 2026-12-11 (#820, [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a)) usunął to zdanie, więc po nim nazwy zostają tylko w historii commitów. Pełnej listy indeksów repo nie zawiera, bo leży w bazie Prowlarra [nieznane].
- Repo jest publiczne („visibility: PUBLIC” według `gh repo view`), więc nazwy indeksów i historia commitów są jawne [wniosek].
- [KB [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §2.1] celowo pomija nazwy indeksów. Ten plik je podaje, bo stoją w publicznym repo. Czy pokazać je w pracy, to decyzja autora (pkt 6).

### 3.4. Kto ma dostęp do biblioteki

- Jellyfin jest publicznie pod `watch.nerine.dev`, z łańcuchem `streaming-chain` (bouncer CrowdSec i timeouty), bez forward-auth Authentika [plik [`Kubernetes/apps/jellyfin/ingress.yaml`](../../../Kubernetes/apps/jellyfin/ingress.yaml)], [plik [`Kubernetes/bootstrap/traefik/middlewares.yaml`](../../../Kubernetes/bootstrap/traefik/middlewares.yaml)]. Logowanie odbywa się przez OIDC Authentika z `allowed_groups = ["watchers", "vips", "admins"]` i `auto_create_users = true`. Hasło lokalne zostało jako droga awaryjna, a od 2026-12-11 (PR porządków, #820, [`459b17a`](https://github.com/ThePhaseless/Interstellar/commit/459b17a)) loguje się nim także provider Terraform jako `admin`, więc to konto nie może mieć drugiego składnika [plik [`Terraform/apps/jellyfin.tf`](../../../Terraform/apps/jellyfin.tf)], [plik [`Terraform/apps/providers.tf`](../../../Terraform/apps/providers.tf)]. Aplikację Jellyfin w Authentiku wiąże polityka `watchers_vips_or_admins` [plik [`Terraform/apps/authentik.tf`](../../../Terraform/apps/authentik.tf)].
- Konto w Authentiku może założyć każdy przez Google (`google_enrollment`), ale do Jellyfina wejdzie tylko członek wymienionych grup. Członkostwo zmienia się w interfejsie Authentika (`ignore_changes = [users]`), więc repo nie mówi, kto jest w grupach [plik [`authentik.tf`](../../../Terraform/apps/authentik.tf)], [nieznane]. Według KB z homelabu korzystają „autor, domownicy i znajomi”, a liczba osób to pytanie do autora [KB [technologie/05](technologie/05-aplikacje-i-repatriacja.md), wstęp], [KB [pytania-do-autora.md](pytania-do-autora.md)].
- Seerr (`add.nerine.dev`) jest dostępny dla tej samej grupy (`seerr_access`, `watchers_vips_or_admins`) [plik [`authentik.tf`](../../../Terraform/apps/authentik.tf)].
- Sonarr, Radarr, Prowlarr, Bazarr i qBittorrent stoją za współdzielonym `private-proxy` z polityką `vips_or_admins` [plik [`authentik.tf`](../../../Terraform/apps/authentik.tf), `private_service_apps`], [plik [`Kubernetes/apps/qbittorrent/ingress.yaml`](../../../Kubernetes/apps/qbittorrent/ingress.yaml)].
- Zapis do `/media` przez copyparty mają tylko `@admins` [plik [`copyparty.conf`](../../../Kubernetes/apps/copyparty/copyparty.conf)].

## 4. Ścieżka legalnych źródeł: własne płyty

Kolejne kroki od płyty do biblioteki Jellyfina:

1. Rip powstaje poza klastrem, np. MakeMKV albo HandBrake (pkt 4.1). Repo żadnego z tych narzędzi nie zawiera [wniosek: przeszukanie repo].
2. Biblioteka to `/Storage/Media` na `carbon`, montowana przez NFS jako `media-pvc` [plik [`Kubernetes/apps/common/media-pv.yaml`](../../../Kubernetes/apps/common/media-pv.yaml)]. Katalogi `/Storage/Media/Movies` i `/Storage/Media/TVShows` tworzy Ansible [plik [`Ansible/vars/proxmox.yaml`](../../../Ansible/vars/proxmox.yaml), `media_managed_paths`], a Jellyfin ma na nich biblioteki „Movies” (`/media/Movies`) i „TV Shows” (`/media/TVShows`) [plik [`Terraform/apps/jellyfin.tf`](../../../Terraform/apps/jellyfin.tf)]. Plik można wgrać przez copyparty (wolumin `/media`, tylko admini) albo bezpośrednio na NFS [plik [`copyparty.conf`](../../../Kubernetes/apps/copyparty/copyparty.conf)], [wniosek].
3. Jellyfin oczekuje takich nazw. Filmy: folder „Movie Name (year) [metadata provider id]”, np. `Movies/Movie (2021) [imdbid-tt12801262]`. „`VIDEO_TS` and `BDMV` folders are supported for movies”, a o obrazach ISO: „`.iso` files and other disc image formats should work, but are not supported”. Zalecany jest remux do `mkv` [źródło: <https://jellyfin.org/docs/general/server/media/movies/>]. Seriale: `Series Name (year)/Season 01/Series Name S01E01.mkv`, przy czym „Do not abbreviate the `Season` name to `S01`” [źródło: <https://jellyfin.org/docs/general/server/media/shows/>].
4. Radarr lub Sonarr przejmują plik: najpierw dodaje się tytuł, potem import. Radarr: „Manual Import (Movie Index) - Manually import a movie file for a movie you have added to Radarr from any folder that Radarr can access”, a „Interactive Import” pozwala przejrzeć dopasowania i wybrać „Move or Copy/Hardlink” [źródło: <https://wiki.servarr.com/radarr/library>]. Sonarr ma odpowiednik w menu Wanted, pozycja Manual Import („arbitrarily import media files from any destination Sonarr can access for series that already exist in Sonarr”) [źródło: <https://wiki.servarr.com/sonarr/wanted>]. Root folder to „a root path for a place to either place new imported downloads into this folder or to allow Radarr to scan existing media” [źródło: <https://wiki.servarr.com/radarr/settings>]. Root folderów Terraform nie ustawia, więc ich wartości w działającej instancji są [nieznane]. Pody Radarr i Sonarr montują `media-pvc` w `/media` [plik [`Kubernetes/apps/radarr/deployment.yaml`](../../../Kubernetes/apps/radarr/deployment.yaml)], [plik [`Kubernetes/apps/sonarr/deployment.yaml`](../../../Kubernetes/apps/sonarr/deployment.yaml)], więc ścieżki `/media/Movies` i `/media/TVShows` są przypuszczalne [wniosek].
5. Nazewnictwo przy imporcie ustawia Recyclarr: Radarr `folder: jellyfin-imdb`, `standard: jellyfin-imdb`, `rename: true`; Sonarr `series: jellyfin-tvdb`, `rename: true` [plik [`Kubernetes/apps/recyclarr/configs/radarr.yaml`](../../../Kubernetes/apps/recyclarr/configs/radarr.yaml)], [plik [`Kubernetes/apps/recyclarr/configs/sonarr.yaml`](../../../Kubernetes/apps/recyclarr/configs/sonarr.yaml)]. Radarr nazywa jakości ripów „Remux-1080p” („a rip of a Blu-ray or HD DVD disc to another container format […] keeping the contents of its audio and video streams intact”) i „BR-DISK” („The complete, unmodified Blu-ray disc structure”) [źródło: <https://wiki.servarr.com/radarr/settings>].
6. Radarr i Sonarr wysyłają do Jellyfina powiadomienie z `update_library = true` przy imporcie, zmianie nazwy i usunięciu, więc Jellyfin odświeża bibliotekę [plik [`Terraform/apps/servarr.tf`](../../../Terraform/apps/servarr.tf), `radarr_notification_emby`, `sonarr_notification_emby`].
7. Tytuł monitorowany i brakujący trafia do „Wanted” [źródło: <https://wiki.servarr.com/radarr/library>, filtry „Monitored”, „Wanted”]. Że Radarr szuka go wtedy w indeksach, to [wniosek]. Przy samych własnych płytach wyszukiwanie w indeksach nie jest potrzebne [wniosek].

### 4.1. Narzędzia do ripowania

| Narzędzie | Co to jest | Licencja i status | Uwaga prawna |
| --- | --- | --- | --- |
| MakeMKV (GuinpinSoft) | „converts the video clips from proprietary (and usually encrypted) disc into a set of MKV files”, Windows, macOS, Linux, wersja 2.0.0 | Własnościowa umowa licencyjna (EULA). „All features (including Blu-ray decryption and processing) are free during BETA”, „Functionality to open DVD discs is free and will always stay free”. Pakiet `makemkv-oss` zawiera też pliki na licencjach otwartych, m.in. LGPL 2.1 (Appendix A i B w `License.txt`) [źródło: <https://www.makemkv.com/>, <https://www.makemkv.com/download/makemkv-oss-2.0.0.tar.gz>, plik `License.txt`] | EULA: „you may only use the Software to make copies of works where you either hold the copyright or have obtained permission to copy from the copyright owner or where you [sic] allowed to make a copy by applicable law” oraz „By the nature of audio/video format conversion the Software may bypass certain copy protection mechanisms […] You, the user, must check your local laws”. Dla Polski zob. pkt 1.5 |
| HandBrake | „an open-source video transcoder available for Linux, Mac, and Windows” | „Most files in HandBrake are under the GNU General Public License Version 2 (GPLv2)” [źródło: <https://github.com/HandBrake/HandBrake>, plik `LICENSE`] | „HandBrake also does not defeat or circumvent copy protection of any kind” [źródło: <https://handbrake.fr/docs/en/1.7.0/introduction/about.html>]. Sam z zaszyfrowanej płyty nie zrobi kopii [wniosek] |

## 5. Jak inne teksty formułują zastrzeżenia

Pracy dyplomowej z zastrzeżeniem o celu badawczym nie znalazłem w wyszukiwarce WWW, a repozytoria Theseus i DiVA zwracały wyzwanie Cloudflare [nieznane]. Poniżej są przykłady z innych rodzajów tekstów. Cytaty porównałem z surowym tekstem źródeł.

| Tekst | Rodzaj | Co zawiera (cytat w oryginale) | Źródło |
| --- | --- | --- | --- |
| Chothia, Cova, Novakovic, González Toro, „The Unbearable Lightness of Monitoring: Direct Monitoring in BitTorrent”, University of Birmingham, 2012 | artykuł naukowy, rozdział „1.2 Ethical Statement” | „we do not take a side in this arms race”; ochrona prywatności: „we do not disclose the IP addresses of individual peers”; „we were careful not to upload or download any shared files” | <https://tomchothia.gitlab.io/Papers/P2PSecComm2012.pdf> |
| Fishbowl (README, sekcja „Compliance & Legal Disclosures”) | projekt open source z *arr | „The maintainers do not endorse, facilitate, or condone copyright infringement or digital piracy.”; „Users assume sole and exclusive legal responsibility […]” | <https://github.com/Suz41/Fishbowl> |
| Jellyfin, Community Standards | zasady projektu | „Do not engage in, encourage, facilitate or discuss piracy in any Jellyfin communities.”; „how you obtain media is not our concern and is not to be discussed in our communities in any form.” | <https://jellyfin.org/docs/general/community-standards/> |
| MakeMKV, EULA | licencja narzędzia | „You may not use the Software for any unlawful activity.” | `License.txt` w `makemkv-oss-2.0.0` (pkt 4.1) |
| Zarządzenie nr 100 Rektora SGGW z 22.09.2021 | wytyczne uczelni | „cel i zakres pracy” jako element pracy. O zastrzeżeniach prawnych lub etycznych nic nie ma [wniosek: przeszukanie tekstu] | [KB [struktura-pracy.md](struktura-pracy.md)], [Z100] |
| Chrząszcz, „Jak napisać i obronić pracę dyplomową”, II PW | poradnik | „Określając zakres pracy należy wskazać oczekiwane rezultaty teoretyczne i praktyczne oraz realistycznie ocenić możliwość ich osiągnięcia”. O zastrzeżeniach nic nie ma [wniosek: przeszukanie tekstu] | <https://ii.pw.edu.pl/content/download/228/1342/file/JNiOPD_230130.pdf> |

Wzorce widoczne w tych przykładach [wniosek]:

- neutralność wobec stron sporu (Chothia i in.);
- opis tego, co autorzy sami zrobili, a czego nie (Chothia i in.: „we were careful not to upload or download any shared files”);
- oddzielenie narzędzia od sposobu użycia i przeniesienie odpowiedzialności na użytkownika (Fishbowl, MakeMKV);
- zakaz rozmowy o źródle treści (Jellyfin). To przeciwieństwo opisu w pracy, który musi pokazać, skąd biorą się dane;
- w wytycznych uczelni zastrzeżeniu najbliżej do zakresu, czyli tego, „czego praca nie obejmuje” [KB [struktura-pracy.md](struktura-pracy.md) §4, za U1 i U2].

## 6. Pytania do promotora

1. Czy część o *arr i qBittorrencie ma być w zakresie pracy, opisana tylko technicznie, czy pominięta? Ta sama decyzja jest w [KB [pytania-do-autora.md](pytania-do-autora.md)], „Najpierw”.
2. Czy w pracy zostają nazwy indeksów (1337x, EZTV), skoro stoją w publicznym repo (pkt 3.3)? A może praca ma wskazywać repo tylko na konkretnym commicie albo bez historii?
3. Czy praca ma zajmować stanowisko w sporze o legalność źródła (pkt 1.3) i obchodzenie zabezpieczeń (pkt 1.5), czy tylko odnotować, że spór istnieje i podać źródła?
4. Czy konfigurację seedowania (ratio 2, 7 dni, pkt 3.1) i brak VPN (pkt 3.2) opisywać w pracy? To fakty techniczne z repo, ale bezpośrednio dotykają pkt 1.4.
5. Czy udostępnianie biblioteki grupie `watchers` spoza domu (pkt 3.4) opisywać jako „domownicy i znajomi” w rozumieniu art. 23 ust. 2? Źródła rozstrzygającego tę kwestię nie znalazłem.
6. Czy repatriacja VOD (zastąpienie Netfliksa i podobnych serwisów Jellyfinem) ma być liczona tylko dla treści z legalnych źródeł, np. własnych płyt [KB [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §4]? Wpływa to na tabelę kosztów.
7. Czy wydział lub promotor oczekuje osobnego punktu o aspektach etycznych i prawnych, skoro Z100 go nie wymaga?

## 7. Źródła

Akty prawne i orzeczenia (źródła pierwotne):

- Ustawa o prawie autorskim i prawach pokrewnych, Dz.U. 2025 poz. 24 (t.j.), zm. Dz.U. 2026 poz. 1296 i 1477: <https://eli.gov.pl/api/acts/DU/2025/24/text/U/D20250024Lj.pdf>, <https://eli.gov.pl/api/acts/DU/2025/24/text/T/D20250024L.pdf>, <https://eli.gov.pl/api/acts/DU/1994/83>
- Dyrektywa 2001/29/WE, art. 5 ust. 2 lit. b, art. 6: <https://eur-lex.europa.eu/legal-content/PL/TXT/?uri=CELEX:32001L0029>
- TSUE C-435/12 ACI Adam, 10.04.2014: <https://eur-lex.europa.eu/legal-content/PL/TXT/?uri=CELEX:62012CJ0435>; komunikat 58/14: <https://curia.europa.eu/jcms/upload/docs/application/pdf/2014-04/cp140058pl.pdf>
- TSUE C-527/15 Stichting Brein (Filmspeler), 26.04.2017: <https://eur-lex.europa.eu/legal-content/PL/TXT/?uri=CELEX:62015CJ0527>
- TSUE C-610/15 Stichting Brein (Ziggo), 14.06.2017: <https://eur-lex.europa.eu/legal-content/PL/TXT/?uri=CELEX:62015CJ0610>
- TSUE C-597/19 Mircom, 17.06.2021: <https://eur-lex.europa.eu/legal-content/PL/TXT/?uri=CELEX:62019CJ0597>
- SO w Gliwicach, VI Ka 815/13, 24.01.2014: <https://www.saos.org.pl/judgments/55968>
- SO Warszawa-Praga, VI Ka 1056/17, 17.05.2018 (SAOS: 30.05.2018): <https://www.saos.org.pl/judgments/356777>

Teksty wyroków TSUE czytałem przez Publications Office (`http://publications.europa.eu/resource/celex/<CELEX>.POL`), bo EUR-Lex i curia.europa.eu nie zwracały treści.

Doktryna i materiały wtórne:

- Ł. Gołba, W. Rodak, Transformacje Prawa Prywatnego 1/2017: <https://journals.law.uj.edu.pl/TPP/article/download/612/330/3409>
- P. Ślęzak, Transformacje Prawa Prywatnego 1/2022: <https://journals.law.uj.edu.pl/TPP/article/download/1033/615/4514>
- M. Kawecki, K. Kozieł, Internetowy Przegląd Prawniczy TBSP UJ 2012 nr 2(9): <https://ruj.uj.edu.pl/xmlui/handle/item/50463>
- E. Konopczyńska, „Granice dozwolonego użytku prywatnego”, Centrum Cyfrowe 2013 (wtórne): <https://centrumcyfrowe.pl/wp-content/uploads/2013/02/Granice-dozwolonego-u%C5%BCytku-prywatnego.pdf>
- Centrum Cyfrowe, stanowisko z 31.01.2014 (wtórne): <https://centrumcyfrowe.pl/czytelnia/stanowisko-w-sprawie-przepisow-karnych-z-ustawy-o-prawie-autorskim-i-prawach-pokrewnych/>
- ZPE, „Stosowanie prawa autorskiego” (materiał edukacyjny gov.pl): <https://zpe.gov.pl/pdf/PbFjS2EKQ>
- Niebezpiecznik o komunikacie Policji Podlaskiej, 2012 (wtórne): <https://niebezpiecznik.pl/post/policja-sciaganie-filmow-z-internetu-nie-jest-nielegalne-i-nie-grozi-za-to-odpowiedzialnosc-karna/>

Dokumentacja narzędzi:

- Servarr Wiki: <https://wiki.servarr.com/radarr/settings>, <https://wiki.servarr.com/radarr/library>, <https://wiki.servarr.com/sonarr/wanted>, <https://wiki.servarr.com/sonarr/settings>
- Jellyfin: <https://jellyfin.org/docs/general/server/media/movies/>, <https://jellyfin.org/docs/general/server/media/shows/>, <https://jellyfin.org/docs/general/community-standards/>
- qBittorrent 5.3.0, logika limitów udostępniania: <https://raw.githubusercontent.com/qbittorrent/qBittorrent/release-5.3.0/src/base/bittorrent/sessionimpl.cpp>
- MakeMKV: <https://www.makemkv.com/>, `License.txt` w <https://www.makemkv.com/download/makemkv-oss-2.0.0.tar.gz>
- HandBrake: <https://handbrake.fr/docs/en/1.7.0/introduction/about.html>, <https://github.com/HandBrake/HandBrake>
- Przykłady zastrzeżeń: <https://tomchothia.gitlab.io/Papers/P2PSecComm2012.pdf>, <https://github.com/Suz41/Fishbowl>

Czego nie sprawdziłem: komentarzy do ustawy w Legalis i LEX (dostęp płatny), orzecznictwa SN dotyczącego art. 23 i art. 118¹, dokumentu Ministerstwa Kultury o art. 118¹, „skuteczności” CSS i AACS w rozumieniu art. 6 ust. 1 pkt 11 oraz ustawień qBittorrenta, Prowlarra i Authentika poza repo.

## Do której części pracy

| Część planu | Co z tego pliku |
| --- | --- |
| Cel i zakres, [plan/02](../plan/zrodla/02-cel-i-zakres.md) (wiersz „Media: Jellyfin + *arr”, temat „zakres, granice, wyłączenia”) | pkt 1.3–1.5 jako tło dla tego, czego praca nie obejmuje; pkt 5 (wzorce zastrzeżeń); pytania 1, 3, 7 z pkt 6 |
| Założenia, wymagania, technologie, [plan/04](../plan/zrodla/04-zalozenia-wymagania-technologie.md) (F4) | tabela w pkt 2 (opis narzędzi i licencji); oddzielenie narzędzia od sposobu użycia |
| Implementacja, [plan/06](../plan/zrodla/06-implementacja.md) | pkt 3 (seedowanie, brak VPN, dostęp), pkt 4 (ścieżka importu własnych płyt); pytania 2 i 4 |
| Koszty i repatriacja, [plan/08](../plan/zrodla/08-koszty.md) oraz [KB [technologie/05](technologie/05-aplikacje-i-repatriacja.md) §4] | pkt 1.6 i pkt 4: zamiennik VOD jest pełny tylko dla legalnych źródeł; pytanie 6 |
| Wnioski, [plan/09](../plan/zrodla/09-wnioski.md) | ograniczenia wynikające z pkt 1.3–1.5 (nierozstrzygnięty stan prawny) |
