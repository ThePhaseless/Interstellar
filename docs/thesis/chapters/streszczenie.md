Celem pracy jest przejście na własnoręcznie zarządzane serwisy z konfiguracją w kodzie, odpowiadające m.in. za serwery gier, DNS, przechowywanie zdjęć oraz plików.
Całość udało się zbudować dzięki Kubernetes, Talos Linux, Terraform oraz Argo CD.
Osiągnięto dostępność ponad 99,8%, bezbłędnie odtworzono próbkę danych z kopii zapasowej, a koszt jest porównywalny z subskrypcjami. Podczas utrzymywania systemu nie pojawił się żaden niepożądany dryf spowodowany implementacją, a dostęp do danych jest zgodny z intencją i regułami administratora.
Uzyskano stabilny i deklaratywny system, odzyskując kontrolę nad danymi, a jego największym ograniczeniem jest jedna maszyna fizyczna.
