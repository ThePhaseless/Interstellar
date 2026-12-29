# Praca inżynierska

Wzór: [lchmiel/SGGW-Thesis-LaTeX](https://github.com/lchmiel/SGGW-Thesis-LaTeX) (klasa `SGGW-thesis` 1.091, commit `7c04710`). Poradnik pisania pracy jest w `main.pdf` tego repozytorium (Dodatek A).

Budowanie:

TinyTeX razem z potrzebnymi pakietami LaTeX-a oraz Pandoc instaluje mise z `docs/.mise.toml`:

```bash
cd docs
mise trust && mise install
mise run thesis        # buduje thesis/build/main.pdf
```

Rozdziały są w `chapters/`, obrazy w `images/`, bibliografia w `bibliography.bib`. Przewodniki do każdej części są w `plan/`, stare ściągi w `plan/zrodla/`, materiał źródłowy w `knowledge-base/`.

## Pisanie w Markdownie

Rozdziały pisze się w `chapters/*.md`. `mise run thesis` najpierw zamienia każdy z nich Pandokiem na `build/chapters/<nazwa>.tex`, a potem buduje `build/main.pdf`. Cały katalog `build/` git ignoruje i można go w każdej chwili usunąć. Każde budowanie nadpisuje pliki `.tex` w `build/`, więc nie pisz w nich ręcznie. Ręczny LaTeX wstaw do Markdownu (sekcja „Surowy LaTeX”) albo trzymaj w pliku poza `chapters/`. Nowy rozdział potrzebuje własnej linii `\include{chapters/<nazwa>}` w `main.tex`. Strona tytułowa, streszczenia i oświadczenia zostają w `main.tex`.

Cytowania i odwołania pisze się zwykłym LaTeX-em, a etykiety nadaje atrybutami Pandoca.

### Nagłówki

`#` to rozdział, `##` podrozdział, `###` kolejny poziom. `# Tytuł {-}` daje nagłówek bez numeru, który nadal trafia do spisu treści. `{#sec:id}` na końcu nagłówka ustawia etykietę (`\label{sec:id}`). Nagłówek bez niej nie ma etykiety.

```markdown
# Przegląd technologii {#sec:technologie}

## Konteneryzacja i\ orkiestracja
```

### Cytowania i odwołania

Pandoc przepuszcza polecenia LaTeX-a bez zmian, więc cytuje się tak jak w LaTeX-u, kluczami z `bibliography.bib`:

```markdown
Terraform\ \cite{devops-directive-terraform}, Kubernetes\ \cite{devops-directive-kubernetes,kubernetes-docs},
z numerem strony\ \cite[s.~12]{kubernetes-docs}.
Rysunek\ \ref{fig:schemat} na stronie\ \pageref{fig:schemat}, tabela\ \ref{tbl:wyniki}, podrozdział\ \ref{sec:technologie}.
```

`\ref` drukuje sam numer, więc słowo „rysunek” czy „tabela” piszesz sam. Pozycje z listy narzędzi GSI cytuje się przez `\citegsi{klucz}`; najpierw trzeba odkomentować dwie linie `gsi` na końcu `main.tex` (opis jest w komentarzu nad nimi). `mise run thesis` nie uruchamia `bibtex gsi`, więc ta lista się teraz nie zbuduje.

Składnia cytowań Pandoca (`[@klucz]`) tu nie działa: drukuje się dosłownie, razem z nawiasami. Dzięki temu `@` w tekście, np. w adresie e-mail, nie wymaga ucieczki.

### Twarda spacja

W Markdownie twarda spacja to ukośnik i spacja: `w\ procesie`, `Terraform\ \cite{…}`. Pandoc zapisuje ją jako `~`. Sama tylda w tekście Markdownu drukuje się jako znak `~`. Wewnątrz polecenia LaTeX-a, np. `\cite[s.~12]{…}`, tylda działa jak w LaTeX-u.

### Rysunki

```markdown
![Schemat sieci](schemat.png){#fig:schemat width=80%}
```

Plik leży w `images/` i jest w formacie PNG, JPG albo PDF (pdflatex nie czyta SVG). Pandoc robi z tego `figure` z podpisem i etykietą `fig:schemat`. Obraz bez `width` zostaje zmniejszony do szerokości i wysokości strony, jeśli się nie mieści. Przypis w podpisie (`![Podpis[^1]](…)`) działa.

Filtr `spacje.lua` wstawia twarde spacje (po jednoliterowych słowach, po „np.”, po liczbach, przed myślnikiem), więc `\ ` ręcznie nie trzeba. Filtr `figures.lua` daje każdemu rysunkowi umieszczenie `[htbp]` (inne ustawia atrybut, np. `{#fig:schemat latex-placement="p"}`); bez tego rysunek tuż pod tytułem rozdziału ucieka na osobną stronę. Rysunek wstawiony zaraz pod akapitem, który ma do niego `\ref`, stoi z tym akapitem na jednej stronie; tak samo listing. Rodzaj pliku rozpoznaje ten sam filtr po rozszerzeniu. Plik `.tex` (np. sam `tikzpicture`) leży w `chapters/figures/`, a ścieżkę podaje się względem rozdziału; wchodzi do rysunku przez `\input` zamiast `\includegraphics`, z tym samym podpisem i etykietą:

```markdown
![Warstwy systemu](figures/warstwy.tex){#fig:warstwy}
```

Plik `.tex` kończy się linią `\end{tikzpicture}%`: koniec linii bez `%` dokleja spację, a rysunek na pełną szerokość wychodzi wtedy poza kolumnę. Rysunek nie może być szerszy niż kolumna tekstu (15 cm), inaczej budowanie zgłasza `Overfull \hbox`. Pakiet `tikz` i wspólne kształty wczytuje `main.tex`: `element` (maszyna, usługa), `czynnosc`, `magazyn` (miejsce na dane), `dane`, `osoba`, `granica`. Rysunek ze strzałkami ma pod `tikzpicture` objaśnienie znaków: `\objasnienia{\ciagla{…}\przerywana{…}\ramka{…}}` (makra w `main.tex`), bez ikon. `\citegsi` w podpisie piszesz jako `\protect\citegsi{…}`, bo bez tego LaTeX przerywa budowanie błędem `Use of \@citex doesn't match its definition`.

### Tabele

Tabelę pisze się jako tabelę z kreskami, a pod nią linię podpisu:

```markdown
| Węzeł   | RAM    |
|---------|--------|
| talos-1 | 16 GiB |

: Zasoby węzłów {#tbl:wyniki .float}
```

Z klasą `.float` powstaje zwykła pływająca tabela (`table` + `tabular`), umieszczana tak jak w LaTeX-u. Miejsce można wymusić atrybutem: `{#tbl:wyniki .float latex-placement="htbp"}` daje `\begin{table}[htbp]`. Bez `.float` Pandoc pisze `longtable`, która nie pływa, stoi dokładnie w miejscu w tekście i może przechodzić przez strony. Używaj jej tylko dla długich tabel. Przypis w komórce `longtable` może wylądować na następnej stronie. Tabele z łączonymi komórkami pisz w surowym LaTeX-u.

### Surowy LaTeX

Polecenia (`\textsc{…}`) i środowiska (`\begin{equation}\label{eq:x}…\end{equation}`) można pisać prosto w tekście. Większy fragment wstaw jako blok oznaczony `{=latex}`:

````markdown
```{=latex}
\begin{center}
…
\end{center}
```
````

Etykietę równania ustawia `\label` wewnątrz środowiska, a odwołuje się do niej `\ref{eq:x}`.

### Typografia i kod

Polskie cudzysłowy „…” wpisuj wprost, bo proste `"…"` Pandoc zamienia na angielskie. `--` daje półpauzę. Kod w tekście staje się `\texttt`. Blok kodu w potrójnych odwrotnych apostrofach staje się listingiem z numerami wierszy i kolorami; język, podpis i etykietę podajesz w pierwszym wierszu: ```` ```{#lst:id .bash caption="Podpis"} ````. Działają `bash`, `yaml`, `hcl` i języki pakietu `listings`; wygląd ustawia `\lstset` w `main.tex`.

## Licznik słów

`thesis-words` liczy słowa w każdym akapicie rozdziału i porównuje je z budżetami z przewodnika `plan/<rozdział>.md`. Można go trzymać w panelu terminala Zeda obok rozdziału:

```bash
cd docs
watch -t -n 2 mise run --skip-tools thesis-words implementacja   # jeden rozdział, odświeżany co 2 s
mise run --skip-tools thesis-words                               # wszystkie rozdziały
```

`-t` ukrywa nagłówek `watch`. Bez `--skip-tools` `mise run` najpierw próbuje doinstalować brakujące narzędzia z `docs/.mise.toml`, a TinyTeX nie ma wersji na ARM, więc na maszynie ARM każde uruchomienie kończy się błędem.

### Znaczniki akapitów

Akapit z przewodnika oznacza się komentarzem w osobnej linii: `<!-- 2.1 -->` to część 2, akapit 1 z `plan/<rozdział>.md`. Pandoc pomija komentarze, więc znacznik nie trafia do PDF-u. Może stać nad nagłówkiem. W liście wstaw go zaraz pod poprzednią linią, bez pustej linii nad nim, bo znacznik po pustej linii między punktami dzieli listę w PDF-ie na dwie.

Znacznik obejmuje wszystko pod sobą aż do następnego znacznika, razem z nagłówkami (tych się nie liczy). Nowa sekcja albo tekst, którego nie ma w przewodniku, potrzebuje więc najpierw własnego znacznika: klucza następnego akapitu albo `<!-- 0.0 -->`. Inaczej jego słowa doliczą się do akapitu powyżej. Przed pierwszym znacznikiem każdy akapit dostaje osobny wiersz z `·` i bez budżetu.

### Co się liczy

Licznik pomija nagłówki, komentarze, polecenia LaTeX-a (`\cite{…}`), bloki kodu, wiersze tabel, punktory list i surowe środowiska `lstlisting`, `verbatim`, `table`, `tabular`, `longtable`, `equation`, `align`. Podpisy rysunków i tabel oraz kod w tekście wlicza. Dopóki blok kodu albo listing nie jest zamknięty, znaczniki pod nim znikają z wyniku.

Wyniki są niższe niż „dziś N” w przewodnikach, bo tamte liczby pochodzą z `wc -w`, które liczy też nagłówki, punktory i `\cite`.

### Wynik

```text
implementacja  1526 / 1400
    · w3      47          Spowodowane problemem ciągłej odbudowy, projekt by
  2.1 w7     401 / 25   ⚠ wiersz 7, popraw i skróć
  0.0 w41   1078          (brak w przewodniku)
```

Pierwszy wiersz to cały rozdział: liczba słów i budżet z linii `Budżet:` przewodnika. Pod nim jest jeden wiersz na akapit, w kolejności z pliku: klucz albo `·`, numer linii w pliku rozdziału (`w7`, do skoku w Zedzie), liczba słów, budżet akapitu i tytuł z przewodnika. Akapit bez znacznika zamiast tytułu pokazuje początek swojego tekstu, a klucz, którego przewodnik nie zna, dostaje `(brak w przewodniku)`. `⚠` oznacza przekroczenie budżetu o ponad 10%.

Samosprawdzenie (z `docs/`): `python3 -m doctest thesis/words.py`.
