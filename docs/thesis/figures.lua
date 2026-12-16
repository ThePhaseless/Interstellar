-- ![Podpis](plik.tex){#fig:etykieta}: plik z images/ wybrany po rozszerzeniu.
-- .tex (np. sam tikzpicture) wchodzi do rysunku przez \input{images/plik};
-- inne rozszerzenia (PNG, JPG, PDF) zostają zwykłym \includegraphics z \graphicspath{{images/}}
function Image(img)
  local name = img.src:match('^(.*)%.tex$')
  if name then
    return pandoc.RawInline('latex', '\\input{images/' .. name .. '}')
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
