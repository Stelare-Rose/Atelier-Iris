local FULL_WIDTH = { Table = true }

function Pandoc(doc)
  local n = nil
  local v = doc.meta["columns"]

  if v ~= nil then
    n = tonumber(pandoc.utils.stringify(v))
  end

  if n == nil or n < 2 then return doc end
  n = math.floor(n)

  local begin_cols = "\\raggedcolumns\n\\begin{multicols}{" .. n .. "}"
  local end_cols = "\\end{multicols}"

  local out = pandoc.List()
  local open = false

  for _, block in ipairs(doc.blocks) do
    if FULL_WIDTH[block.t] then
      if open then
        out:insert(pandoc.RawBlock("latex", end_cols))
        open = false
      end
      out:insert(block)
    else
      if not open then
        out:insert(pandoc.RawBlock("latex", begin_cols))
        open = true
      end
      out:insert(block)
    end
  end

  if open then
    out:insert(pandoc.RawBlock("latex", end_cols))
  end

  doc.blocks = out
  return doc
end
