local accents = {
  light = {
    strawberry = "#cf8282",
    orange     = "#d4a266",
    lemon      = "#e3cd7f",
    leaf       = "#9ccc96",
    mint       = "#99cfac",
    sky        = "#90cdde",
    blueberry  = "#9bb0de",
    grape      = "#9b98d6",
    plum       = "#aa99d1",
    lavender   = "#cca3d6",
    lilac      = "#dbb4d3",
    pink       = "#edb7ca",
  },
  dark = {
    strawberry = "#cf8282",
    orange     = "#d4a266",
    lemon      = "#e3cd7f",
    leaf       = "#9ccc96",
    mint       = "#99cfac",
    sky        = "#90cdde",
    blueberry  = "#9bb0de",
    grape      = "#9b98d6",
    plum       = "#aa99d1",
    lavender   = "#cca3d6",
    lilac      = "#dbb4d3",
    pink       = "#edb7ca",
  },
}

local neutrals = {
  light = {
    foam      = "#f8f4e9",
    cream     = "#f0e8da",
    base      = "#e6d9c8",
    tea       = "#decec1",
    subtext2  = "#6b564b",
    subtext1  = "#4f453f",
    text      = "#403732",
    highlight = "#383029",
  },
  dark = {
    foam      = "#383029",
    cream     = "#403732",
    base      = "#4f453f",
    tea       = "#6b564b",
    subtext2  = "#decec1",
    subtext1  = "#e6d9c8",
    text      = "#f0e8da",
    highlight = "#f8f4e9",
  },
}return function()
  local mode = vim.o.background == "dark" and "dark" or "light"
  return vim.tbl_extend("force", neutrals[mode], accents[mode])
end
