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
  formatters = {
    ktlint = {
      stdin = false,
      args = { "--format", "--log-level=error", "$FILENAME" },
    },
  },
  format_on_save = { timeout_ms = 3000, lsp_format = "fallback" },
})
