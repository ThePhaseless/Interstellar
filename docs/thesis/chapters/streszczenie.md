Jak przenieść jak największą część usług na zasoby własne, minimalizując koszty, zwiększając prywatność, jednocześnie zachowując dostępność, trwałość danych oraz bezpieczeństwo dostępu, kontrolując całość kodem?
Celem pracy jest przejście na własnoręcznie zarządzane serwisy odpowiadające m.in. za serwery gier, DNS, przechowywanie zdjęć oraz plików, używając serwisów zewnętrznych tylko jako funkcji poprawiających jakość tych serwisów.
Całość udało się zbudować dzięki Kubernetes, Talos Linux, Terraform oraz Argo CD.
Osiągnięto dostępność ponad 99,8%, bezbłędnie odtworzono próbkę danych z kopii zapasowej, a koszt jest porównywalny z subskrypcjami. Podczas utrzymywania systemu nie pojawił się żaden niepożądany dryf spowodowany implementacją, a dostęp do danych jest zgodny z intencją i regułami administratora.
Uzyskano stabilny i deklaratywny system, odzyskując kontrolę nad danymi, choć największym z ograniczeń jest jedna maszyna fizyczna.
