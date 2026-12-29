# Koncepcja pracy {#sec:koncepcja}

Problem badawczy pracy: jak przenieść jak największą część usług na zasoby własne, minimalizując koszty i zwiększając prywatność, a jednocześnie zachowując dostępność, trwałość danych oraz bezpieczeństwo dostępu, kontrolując całość kodem?

Odpowiedź na postawione pytanie uzyskano przez weryfikację wymagań dotyczących prywatności, dostępności, trwałości danych, bezpieczeństwa dostępu, kosztu oraz zgodności z kodem (rozdział \ref{sec:technologie}, tabela \ref{tbl:wymagania}). Priorytetem była prywatność danych osobistych.

## Cel

Cel obejmuje dwa zadania. Pierwszym z nich jest _częściowa repatriacja_, czyli uniezależnienie się od usług zewnętrznych na rzecz własnych --- w tym projekcie jest to przechowywanie zdjęć i plików, serwery gier oraz lokalny DNS.
Drugim zadaniem jest utrzymanie jak największej części systemu jako _Infrastructure as Code_ (IaC), co ma zapewniać jego odtwarzalność oraz jedno źródło prawdy.

Aby przejście na samodzielnie zarządzany system było jak najprostsze, należało również spełnić wymagania dotyczące dostępności usług używanych na co dzień. Przerwy w dostępie lub niewygodne kroki przed użyciem mogą zniechęcić użytkowników.
Niezależnie od dostępności takich usług równie ważna jest trwałość danych i samych usług. Tematem bliskim trwałości danych jest sposób, w jaki się je przechowuje oraz uzyskuje do nich dostęp. Należy zapewnić, aby odczytać je mogły wyłącznie osoby do tego uprawnione, a kopia zapasowa była zaszyfrowana na wypadek włamania.
Ostatnim punktem była ekonomia. Celem było utrzymanie --- nie wliczając wstępnego kosztu zakupu komponentów --- rocznego kosztu całego systemu poniżej lub jak najbliżej sumy cen subskrypcji, które dałyby porównywalne rezultaty.
Całość powinna również zawierać się, zgodnie z tytułem pracy, w jak największej części w kodzie, aby zminimalizować ryzyko błędu ludzkiego podczas utrzymania systemu.

## Zakres

Projekt miał kilka założeń, które ograniczały jego zakres. Założenia te, jednocześnie tworzące wyłączenia z pracy, to:

- Stan kodu oraz implementacji jest aktualny na dzień 2026-12-20
- Użycie zewnętrznych usług jest dozwolone, gdy:
  - aplikacje lub ich dane tego wymagają, aby przetrwać lokalną awarię logiczną lub fizyczną
  - systemy zewnętrzne wymagają reputacji lub jakości, której odtworzenie jest trudne lub niemożliwe, bądź mają listę zaufanych podmiotów, które mogą z nimi wchodzić w interakcje --- na przykład wysyłanie wiadomości e-mail
  - usługa używa danych, które już posiada --- na przykład logowanie Google (imię, nazwisko, e-mail i ikona użytkownika)
- Brak pełnego testu odbudowy spowodowany niemożnością odtworzenia identycznych warunków bez utraty aktualnych danych
