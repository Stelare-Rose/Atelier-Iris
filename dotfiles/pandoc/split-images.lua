local function is_blank(i)
  return i.t == "Space" or i.t == "SoftBreak" or i.t == "LineBreak"
end

local function trim(inlines)
  while #inlines > 0 and is_blank(inlines[1]) do inlines:remove(1) end
  while #inlines > 0 and is_blank(inlines[#inlines]) do inlines:remove(#inlines) end
  return inlines
end

function Para(el)
  local imgs = 0
  for _, i in ipairs(el.content) do
    if i.t == "Image" then imgs = imgs + 1 end
  end
  if imgs < 2 then return nil end

  local out = pandoc.List()
  local buf = pandoc.List()

  local function flush()
    trim(buf)
    if #buf > 0 then out:insert(pandoc.Para(buf)) end
    buf = pandoc.List()
  end

  for _, i in ipairs(el.content) do
    if i.t == "Image" then
      flush()
      out:insert(pandoc.Para({ i }))
    else
      buf:insert(i)
    end
  end
  flush()

  return out
end
