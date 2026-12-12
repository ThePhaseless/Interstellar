"""Licznik słów pracy: akapity rozdziału wobec budżetów z plan/<rozdział>.md.

python3 words.py               # jeden wiersz na rozdział, w kolejności z main.tex
python3 words.py implementacja # rozdział, potem jeden wiersz na akapit
Samosprawdzenie: python3 -m doctest words.py
"""

import re
import sys
from dataclasses import dataclass
from pathlib import Path

MARKER = re.compile(r"<!--\s*(\d+\.\d+)\s*-->")
COMMENT = re.compile(
    r"^[ \t]*(<!--\s*\d+\.\d+\s*-->)[ \t]*$|<!--.*?-->", re.MULTILINE | re.DOTALL
)
ENV = re.compile(
    r"\\begin\{(lstlisting|verbatim|table|tabular|longtable|equation|align)\*?\}"
)

_SAMPLE = r"""Wstęp bez znacznika.
<!-- TODO -->
dalej.

Drugi wolny <!-- 2.1 --> akapit.
<!-- 1.1 -->
## Nagłówek

Akapit jeden dwa.

- punkt trzy
- punkt \cite{x} cztery

```bash
kod nie liczy się
```

\begin{lstlisting}[caption={Listing}]
resource "x" "y" {}
\end{lstlisting}

| a | b |

: Podpis tabeli {#tbl:t .float}

Wolny akapit.
<!--
komentarz
-->
<!-- 1.2 -->
Drugi.

- a b
<!-- 1.3 -->
- c d e"""

_GUIDE = """Budżet: około 1450 słów (350 + 350 + 750), 80–90 zdań.
## Część 1: tło (~350 słów)
### Akapit 1: tło (1 + 5 zdań, ~105 słów)
### Akapit 2: moc (8 zdań, ~150 słów: pomiar ~90, cena ~60)
### Akapit 3: kontrola (0 zdań, kontrola)
### Wiersze 40–42 „Pozostałe”: wytnij
## Część 2: literówki (0 słów)
## Pytania do autora
### Akapit 1: pytanie (2 zdania, ~40 słów)
"""


@dataclass
class Span:
    key: str | None
    line: int
    words: int = 0
    label: str = ""


def count_words(text: str) -> int:
    r"""Słowa w tekście bez przypisów, poleceń LaTeX-a, atrybutów i punktorów.

    >>> count_words(r'Terraform\ \cite{mise} i `Ansible/`')
    3
    >>> count_words('1. Zainstalować Proxmox VE')
    3
    >>> count_words(r'Rysunek\ \ref{fig:x} — [link](http://a) [^1]')
    2
    >>> count_words(r'\cite[s.~12]{kubernetes-docs} ok')
    1
    >>> count_words('Definicja [@roslan-2026, s. 410] ok')
    2
    """
    for pattern, repl in (
        (r"\[\^[^\]]*\]", " "),
        (r"\[-?@[^\]]*\]", " "),
        (r"!?\[([^\]]*)\]\([^)]*\)", r"\1"),
        (r"\\[A-Za-z]+\*?(\[[^\]]*\])*(\{[^}]*\})*", " "),
        (r"\{[^}]*\}", " "),
        (r"^\s*(?:[-*+]|\d+[.)])\s+", " "),
    ):
        text = re.sub(pattern, repl, text, flags=re.MULTILINE)
    return sum(1 for token in text.split() if re.search(r"\w", token))


def guide(text: str) -> tuple[int | None, dict[str, tuple[int | None, str]]]:
    """Budżet rozdziału i {"C.A": (budżet, tytuł)} z przewodnika.

    >>> guide(_GUIDE)
    (1450, {'1.1': (105, 'tło'), '1.2': (150, 'moc'), '1.3': (None, 'kontrola')})
    """
    lines = text.splitlines()
    head = next((line for line in lines if line.startswith("Budżet:")), "")
    m = re.search(r"(\d+) słów", head)
    akapity, part = {}, None
    for line in lines:
        if m_part := re.match(r"## Część (\d+)", line):
            part = m_part[1]
        elif line.startswith("## "):
            part = None
        elif part and (m_ak := re.match(r"### Akapit (\d+): (.*)", line)):
            b = re.search(r"~(\d+) słów", line)
            title = re.sub(r"\s*\([^)]*\)\s*$", "", m_ak[2])
            akapity[f"{part}.{m_ak[1]}"] = (int(b[1]) if b else None, title)
    return (int(m[1]) if m else None), akapity


def spans(text: str) -> list[Span]:
    r"""Zakresy znaczników; przed pierwszym znacznikiem bloki między pustymi wierszami.

    >>> [(s.key, s.line, s.words, s.label) for s in spans(_SAMPLE)]
    [(None, 1, 4, 'Wstęp bez znacznika.'), (None, 5, 3, 'Drugi wolny akapit.'), ('1.1', 6, 11, 'Akapit jeden dwa.'), ('1.2', 30, 3, 'Drugi.'), ('1.3', 34, 3, '- c d e')]

    Niezamknięty listing ukrywa wszystko pod sobą:

    >>> sample = _SAMPLE.replace(r'\end{lstlisting}', 'X')
    >>> [(s.key, s.line, s.words, s.label) for s in spans(sample)]
    [(None, 1, 4, 'Wstęp bez znacznika.'), (None, 5, 3, 'Drugi wolny akapit.'), ('1.1', 6, 7, 'Akapit jeden dwa.')]
    """
    # komentarz zamienia się w znak NUL na każdym zajętym wierszu, żeby numery wierszy się zgadzały
    text = COMMENT.sub(
        lambda m: m[0] if m[1] else "\0" + "\n\0" * m[0].count("\n"), text
    )
    out: list[Span] = []
    cur, blank, close = None, True, None
    for n, line in enumerate(text.split("\n"), 1):
        s = line.strip()
        if close:
            # shortcut: proza po \end{…} w tym samym wierszu przepada; rozdziel wiersz albo dopisz nazwę do ENV, gdy to ważne
            if s.startswith(close) if close in ("```", "~~~") else close in s:
                close = None
            continue
        if m := MARKER.fullmatch(s):
            cur = Span(m[1], n)
            out.append(cur)
            continue
        if s.startswith(("```", "~~~")):
            close = s[:3]
            continue
        if m := ENV.match(s):
            end = "\\end{" + m[1]
            close = None if end in s else end
            continue
        if "\0" in s and not s.strip("\0 \t"):
            continue
        if not s or s.startswith("#"):
            blank = True
            continue
        if s.startswith("|"):
            continue
        if blank and (cur is None or cur.key is None):
            cur = Span(None, n)
            out.append(cur)
        blank = False
        cur.words += count_words(line)
        if not cur.label:
            cur.label = " ".join(s.replace("\0", "").split())[:50]
    return out


def flag(words: int, budget: int | None) -> str:
    """⚠, gdy słów jest o ponad 10% więcej niż budżetu (na liczbach całkowitych).

    >>> flag(33, 30), flag(34, 30), flag(5, None)
    ('', '⚠', '')
    """
    return "⚠" if budget and words * 10 > budget * 11 else ""


def chapters(root: Path) -> list[str]:
    """Nazwy rozdziałów w kolejności \\include z main.tex."""
    main_tex = (root / "main.tex").read_text(encoding="utf-8")
    return re.findall(r"\\include\{chapters/([^}]+)\}", main_tex)


def main(argv: list[str]) -> int:
    root = Path(__file__).parent
    names = chapters(root)

    def read(path: Path) -> str:
        return path.read_text(encoding="utf-8") if path.exists() else ""

    def plan(name: str) -> tuple[int | None, dict[str, tuple[int | None, str]]]:
        return guide(read(root / "plan" / f"{name}.md"))

    def total(name: str, found: list[Span], budget: int | None) -> str:
        words = sum(s.words for s in found)
        if budget is None:
            return f"{name}  {words}"
        return f"{name}  {words} / {budget} {flag(words, budget)}"

    if not argv:
        for name in names:
            found = spans(read(root / "chapters" / f"{name}.md"))
            print(total(name, found, plan(name)[0]))
        return 0
    name = Path(argv[0]).stem
    if name not in names:
        print(f"nieznany rozdział: {argv[0]} (są: {', '.join(names)})", file=sys.stderr)
        return 2
    budget, akapity = plan(name)
    found = spans(read(root / "chapters" / f"{name}.md"))
    print(total(name, found, budget))
    for s in found:
        b, title = akapity.get(s.key, (None, "(brak w przewodniku)"))
        label = s.label if s.key is None else title
        mark = flag(s.words, b) or " "
        print(
            f"{s.key or '·':>5} w{s.line:<4}{s.words:>5}"
            f"{(' / ' + str(b)) if b else '':<7} {mark} {label}"
        )
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
