-- ![Podpis](figures/plik.tex){#fig:etykieta} w chapters/*.md: plik wybrany po rozszerzeniu.
-- .tex (np. sam tikzpicture, w chapters/figures/) wchodzi do rysunku przez \input,
-- ścieżką względem rozdziału (main.tex buduje z katalogu nadrzędnego, stąd prefiks chapters/);
-- inne rozszerzenia (PNG, JPG, PDF) zostają zwykłym \includegraphics z \graphicspath{{images/}}
function Image(img)
  local name = img.src:match('^(.*)%.tex$')
  if name then
    return pandoc.RawInline('latex', '{\\setstretch{1}\\input{chapters/' .. name .. '}}')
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

-- ```{#lst:etykieta .bash caption="Podpis"} -> lstlisting z językiem, podpisem i etykietą; wygląd ustawia \lstset w main.tex
-- (--syntax-highlighting=idiomatic robi to samo, ale zamienia też kod w wierszu na \lstinline, który psuje tabele)
function CodeBlock(cb)
  local opts = {}
  if cb.classes[1] then table.insert(opts, 'language=' .. cb.classes[1]) end
  if cb.attributes.caption then table.insert(opts, 'caption={' .. cb.attributes.caption .. '}') end
  if cb.identifier ~= '' then table.insert(opts, 'label={' .. cb.identifier .. '}') end
  return pandoc.RawBlock('latex',
    '\\begin{lstlisting}[' .. table.concat(opts, ', ') .. ']\n' .. cb.text .. '\n\\end{lstlisting}')
end

-- akapit z \ref do rysunku, który stoi zaraz pod nim: razem z rysunkiem na jednej stronie
local function refers(para, fig)
  return para and fig and para.t == 'Para' and fig.t == 'Figure' and fig.identifier ~= ''
    and pandoc.write(pandoc.Pandoc({para}), 'latex'):find('\\ref{' .. fig.identifier .. '}', 1, true)
end

-- zapowiedź listy ("**Alternatywy:**", "Są to:") nie zostaje sama na dole strony
function Blocks(blocks)
  local out = pandoc.Blocks({})
  for i, b in ipairs(blocks) do
    local prev, nxt = blocks[i - 1], blocks[i + 1]
    if (b.t == 'BulletList' or b.t == 'OrderedList') and prev and prev.t == 'Para' and pandoc.utils.stringify(prev):match(':$') then
      out:insert(pandoc.RawBlock('latex', '\\begingroup\\csname @beginparpenalty\\endcsname=10000\\relax'))
      out:insert(b)
      out:insert(pandoc.RawBlock('latex', '\\endgroup'))
    elseif b.t == 'Para' and nxt and nxt.t == 'RawBlock' and nxt.text:match('^\\begin{lstlisting}') then
      -- akapit i listing pod nim: nowa strona, gdy na tej nie ma miejsca na oba
      local _, lines = nxt.text:gsub('\n', '')
      local h = lines * 0.42 + 3.5 + math.ceil(#pandoc.utils.stringify(b) / 75) * 0.65
      local gap = pandoc.RawBlock('latex', string.format('\\miejsce{%.1fcm}', h))
      out:insert(prev and prev.t == 'Header' and #out or #out + 1, gap) -- nagłówek idzie razem z akapitem
      out:insert(b)
    elseif refers(b, nxt) then
      out:insert(pandoc.RawBlock('latex', '\\begingroup\\samepage'))
      out:insert(b)
      nxt.attributes['latex-placement'] = 'H'
    elseif refers(prev, b) then
      out:insert(pandoc.RawBlock('latex', '\\nopagebreak'))
      out:insert(b)
      out:insert(pandoc.RawBlock('latex', '\\endgroup'))
    else
      out:insert(b)
    end
  end
  return out
end
