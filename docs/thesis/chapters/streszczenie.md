Jak przenieść jak największą część usług na zasoby własne, tracąc przy tym jak najmniej czasu, pieniędzy oraz funkcji, umożliwiając kontrolę całości kodem?
Celem pracy jest przejście na własnoręcznie zarządzane serwisy odpowiadające m.in. za serwery gier, DNS, przechowywanie zdjęć oraz plików, używając serwisów zewnętrznych tylko jako funkcji poprawiających jakość tych serwisów.
Całość udało się zbudować dzięki systemowi Kubernetes, systemowi operacyjnemu Talos Linux oraz oprogramowaniu Terraform.
Osiągnięto dostępność ponad 99,8%, bezbłędnie odtworzono próbkę danych z kopii zapasowej, a koszt jest porównywalny z subskrypcjami. Podczas utrzymywania systemu nie pojawił się żaden niepożądany rozjazd spowodowany naszą implementacją, a dostęp do danych jest zgodny z intencją i regułami administratora.
W efekcie uzyskaliśmy stabilny i deklaratywny system, odzyskując kontrolę nad danymi, choć największym z ograniczeń jest jedna maszyna fizyczna.
