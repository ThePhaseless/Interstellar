-- ![Podpis](figures/plik.tex){#fig:etykieta} w chapters/*.md: plik wybrany po rozszerzeniu.
-- .tex (np. sam tikzpicture, w chapters/figures/) wchodzi do rysunku przez \input,
-- ścieżką względem rozdziału (main.tex buduje z katalogu nadrzędnego, stąd prefiks chapters/);
-- inne rozszerzenia (PNG, JPG, PDF) zostają zwykłym \includegraphics z \graphicspath{{images/}}
function Image(img)
  local name = img.src:match('^(.*)%.tex$')
  if name then
    return pandoc.RawInline('latex', '\\input{chapters/' .. name .. '}')
  end
end

-- domyślnie [htbp]: bez tego LaTeX bierze tbp i rysunek tuż pod tytułem rozdziału
-- ucieka na osobną stronę, a strona rozdziału zostaje pusta
function Figure(fig)
  if not fig.attributes['latex-placement'] then
    fig.attributes['latex-placement'] = 'htbp'
    return fig
  end
end

-- "**Alternatywy:**" nie zostaje samo na dole strony, a zdanie przecięte listingiem
-- (akapit od małej litery) idzie dalej bez wcięcia
function Blocks(blocks)
  local out = pandoc.Blocks({})
  for i, b in ipairs(blocks) do
    local prev = blocks[i - 1]
    if b.t == 'BulletList' and prev and prev.t == 'Para' and #prev.content == 1 and prev.content[1].t == 'Strong' then
      out:insert(pandoc.RawBlock('latex', '\\begingroup\\csname @beginparpenalty\\endcsname=10000\\relax'))
      out:insert(b)
      out:insert(pandoc.RawBlock('latex', '\\endgroup'))
    else
      if b.t == 'Para' and prev and prev.t == 'CodeBlock' and pandoc.utils.stringify(b):match('^%l') then
        b.content:insert(1, pandoc.RawInline('latex', '\\noindent '))
      end
      out:insert(b)
    end
  end
  return out
end
