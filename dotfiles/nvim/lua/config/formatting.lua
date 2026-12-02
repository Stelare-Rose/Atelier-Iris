require("conform").setup({
  formatters_by_ft = {
    javascript = { "prettier" },
    typescript = { "prettier" },
    svelte = { "prettier" },
    css = { "prettier" },
    html = { "prettier" },
    json = { "prettier" },
    markdown = { "prettier" },
    kotlin = { "ktlint" },
  },
  format_on_save = { timeout_ms = 3000, lsp_format = "fallback" },
})
