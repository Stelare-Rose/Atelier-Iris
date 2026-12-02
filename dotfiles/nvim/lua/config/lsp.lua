vim.diagnostic.config({
  virtual_text = false,
  virtual_lines = { current_line = true },
})

local capabilities = require("cmp_nvim_lsp").default_capabilities()
vim.lsp.config("*", { capabilities = capabilities })

vim.lsp.config("html", {
  init_options = {
    configurationSection = { "html", "css", "javascript" },
    embeddedLanguages = { css = true, javascript = true },
    provideFormatter = true,
  },
  settings = {
    html = {
      format = { templating = true, wrapLineLength = 120, wrapAttributes = "auto" },
      hover = { documentation = true, references = true },
    },
    css = { lint = { validProperties = {} } },
  },
})

-- eslint: keep the stock on_attach, then add fix-on-save
local eslint_base_on_attach = vim.lsp.config.eslint and vim.lsp.config.eslint.on_attach
vim.lsp.config("eslint", {
  on_attach = function(client, bufnr)
    if eslint_base_on_attach then eslint_base_on_attach(client, bufnr) end
    vim.api.nvim_create_autocmd("BufWritePre", {
      buffer = bufnr,
      command = "LspEslintFixAll",
    })
  end,
})

vim.lsp.config("ts_ls", {
  init_options = {
    plugins = {
      {
        name = "@vue/typescript-plugin",
        location = "/usr/local/lib/node_modules/@vue/typescript-plugin",
        languages = { "javascript", "typescript", "vue" },
      },
    },
  },
  filetypes = {
    "javascript", "javascriptreact", "javascript.jsx",
    "typescript", "typescriptreact", "typescript.tsx",
    "vue",
  },
})

vim.lsp.config("clangd", {
  cmd = {
    "clangd",
    "--query-driver=/nix/store/*/bin/*g++*,/run/current-system/sw/bin/*g++*",
  },
})

vim.lsp.config("rust_analyzer", {
  settings = { ["rust-analyzer"] = { cargo = { allFeatures = true } } },
})

vim.lsp.config("qmlls", {
  cmd = { "qmlls", "-E" }, -- was { 'qmlls -E' }, which is a single (invalid) executable name
  filetypes = { "qml" },
  root_markers = { "flake.nix", ".git" },
})

vim.lsp.config("astro", {
  cmd_env = { NODE_PATH = vim.fn.getcwd() .. "/node_modules" },
  init_options = {
    typescript = { tsdk = vim.fn.getcwd() .. "/node_modules/typescript/lib" },
  },
})

vim.lsp.config("jdtls", {
  settings = {
    java = {
      import = { gradle = { arguments = { "--dependency-verification=lenient" } } },
    },
  },
})

vim.lsp.config("kotlin_lsp", { cmd = { "kotlin-lsp", "--stdio" } })

vim.lsp.enable({
  "qmlls", "emmet_language_server", "csharp_ls", "eslint", "ts_ls", "html",
  "nixd", "pylsp", "clangd", "vue_ls", "gopls", "jdtls", "dartls",
  "svelte", "cssls", "rust_analyzer", "kotlin_lsp",
})

