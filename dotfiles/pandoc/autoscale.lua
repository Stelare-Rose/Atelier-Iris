-- Gives every table without explicit column widths a set of proportional,
-- dampened widths so cell text wraps instead of running off the page.

local TOTAL_WIDTH = 0.98   -- fraction of the text width the table may use
local MIN_WIDTH   = 0.08   -- no column gets squeezed below this fraction
local FONT_SIZE   = "\\small"  -- set to "" to leave the font size alone

local function cell_length(cell)
  return #pandoc.utils.stringify(cell.contents)
end

local function scan_rows(rows, maxlen)
  for _, row in ipairs(rows) do
    for i, cell in ipairs(row.cells) do
      local len = cell_length(cell)
      if len > (maxlen[i] or 0) then maxlen[i] = len end
    end
  end
end

function Table(tbl)
  local ncols = #tbl.colspecs

  -- Leave tables alone if they already have widths
  for _, spec in ipairs(tbl.colspecs) do
    if type(spec[2]) == "number" and spec[2] > 0 then return nil end
  end

  -- Longest text in each column (header, body and footer rows)
  local maxlen = {}
  scan_rows(tbl.head.rows, maxlen)
  for _, body in ipairs(tbl.bodies) do
    scan_rows(body.head, maxlen)
    scan_rows(body.body, maxlen)
  end
  scan_rows(tbl.foot.rows, maxlen)

  -- Dampen with a square root so one wordy column doesn't crush the rest
  local weights, total = {}, 0
  for i = 1, ncols do
    weights[i] = math.sqrt(math.max(maxlen[i] or 1, 1))
    total = total + weights[i]
  end

  -- First pass: proportional, with a minimum
  local fracs, sum = {}, 0
  for i = 1, ncols do
    fracs[i] = math.max(weights[i] / total, MIN_WIDTH)
    sum = sum + fracs[i]
  end

  -- Second pass: rescale so everything adds up to TOTAL_WIDTH
  for i = 1, ncols do
    tbl.colspecs[i] = { tbl.colspecs[i][1], fracs[i] / sum * TOTAL_WIDTH }
  end

  if FONT_SIZE == "" then return tbl end

  -- Wrap in a group so the smaller font only applies to this table
  return {
    pandoc.RawBlock("latex", "\\begingroup" .. FONT_SIZE),
    tbl,
    pandoc.RawBlock("latex", "\\endgroup"),
  }
end
