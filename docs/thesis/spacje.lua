-- Twarda spacja tam, gdzie wiersz nie powinien się łamać: po jednoliterowym spójniku i przyimku (sierotki),
-- po skrócie, po liczbie, po "rysunek" przed numerem i przed myślnikiem. Pandoc zapisuje ją w LaTeX-u jako ~.
local NBSP = '\u{a0}'
local before = {}
for w in ('np. m.in. tzw. ww. min. ok. s. rozdz. × rysunek rysunku tabela tabeli listing listingu rozdział rozdziale podrozdział krok kroku'):gmatch('%S+') do
  before[w] = true
end

local function sticks(text)
  local t = text:gsub('^[%("„%[]+', '')
  return t:match('^[AIOUWZaiouwz]$') or t:match('^%d[%d,]*$') or before[t]
end

function Inlines(inlines)
  for i = 2, #inlines - 1 do
    local prev, el, nxt = inlines[i - 1], inlines[i], inlines[i + 1]
    if (el.t == 'Space' or el.t == 'SoftBreak')
      and ((prev.t == 'Str' and sticks(prev.text)) or (nxt.t == 'Str' and (nxt.text == '—' or nxt.text == '×'))) then
      inlines[i] = pandoc.Str(NBSP)
    end
  end
  return inlines
end
