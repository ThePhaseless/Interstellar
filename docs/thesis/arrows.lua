-- "<=" -> \le, "->" -> \rightarrow itd. w tekście; kod (`...`) zostaje bez zmian.
-- Najdłuższe najpierw, żeby "<=>" nie zostało rozbite przez "<=".
local map = {
  {"<=>", "\\Leftrightarrow"}, {"<->", "\\leftrightarrow"},
  {"<=", "\\le"}, {">=", "\\ge"}, {"!=", "\\ne"},
  {"=>", "\\Rightarrow"}, {"->", "\\rightarrow"}, {"<-", "\\leftarrow"},
}

local function split(text)
  for _, m in ipairs(map) do
    local i, j = text:find(m[1], 1, true)
    if i then
      local out = split(text:sub(1, i - 1))
      table.insert(out, pandoc.Math("InlineMath", m[2]))
      for _, r in ipairs(split(text:sub(j + 1))) do table.insert(out, r) end
      return out
    end
  end
  return text == "" and {} or {pandoc.Str(text)}
end

function Str(el)
  local out = split(el.text)
  if #out == 1 and out[1].t == "Str" then return nil end
  return out
end
