-- Language servers: go-to-definition, hover docs, errors/warnings, rename, etc.
--   mason.nvim            installs the servers (:Mason to browse/add more)
--   mason-lspconfig.nvim  auto-enables whatever Mason has installed
--   nvim-lspconfig        ships default configs for each server
--
-- To add a language: add its server name to `servers` below (see :Mason for names).
-- MATLAB/Octave: there's no Octave server; `matlab_ls` exists but needs MATLAB itself.
local servers = {
  -- Python
  "pyright", -- types, go-to-definition, completion
  "ruff",    -- fast linting + formatting (Space c f)
  -- Data / config
  "jsonls", "yamlls",
  "tombi",   -- TOML (pyproject.toml, Cargo.toml, ...)
  "lemminx", -- XML
  -- Shell / scripting
  "bashls", "lua_ls",
  -- Web
  "ts_ls",   -- JavaScript / TypeScript (+ JSX/TSX)
  "html", "cssls",
  -- Docs / text
  "marksman",  -- Markdown
  "texlab",    -- LaTeX + BibTeX
  "harper_ls", -- spelling/grammar in prose and in code comments
  -- Build / infra
  "neocmake",                        -- CMakeLists.txt
  "dockerls",                        -- Dockerfile
  "docker_compose_language_service", -- docker-compose.yml / compose.yaml
  -- SQL: "sqls" would go here, but Mason builds it with Go (not installed).
  -- Run `brew install go` first if you want it.
}

-- Servers already on your system (not installed by Mason).
--   clangd: C / C++ / Objective-C. Apple's build from the Xcode command-line tools,
--           which finds the macOS SDK headers out of the box. For multi-file projects,
--           clangd reads compile_commands.json (CMake: -DCMAKE_EXPORT_COMPILE_COMMANDS=ON)
--           or a compile_flags.txt in the project root to learn include paths/flags.
--   sourcekit: Swift, from the Xcode command-line tools.
local system_servers = { "clangd", "sourcekit" }

return {
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      { "mason-org/mason.nvim", opts = {} },
      "mason-org/mason-lspconfig.nvim",
      "b0o/SchemaStore.nvim", -- JSON/YAML schemas (package.json, GitHub Actions, docker-compose, ...)
      "saghen/blink.cmp",
    },
    config = function()
      -- Tell every server what completion features we support.
      vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })

      vim.lsp.config("jsonls", {
        settings = { json = { schemas = require("schemastore").json.schemas(), validate = { enable = true } } },
      })
      vim.lsp.config("yamlls", {
        settings = {
          yaml = {
            schemaStore = { enable = false, url = "" }, -- use SchemaStore.nvim instead
            schemas = require("schemastore").yaml.schemas(),
          },
        },
      })

      vim.lsp.config("clangd", {
        cmd = { "clangd", "--background-index", "--clang-tidy", "--completion-style=detailed", "--header-insertion=never" },
      })

      -- sourcekit also claims C/C++ by default; leave those to clangd.
      vim.lsp.config("sourcekit", { filetypes = { "swift" } })

      require("mason-lspconfig").setup({
        ensure_installed = servers,
        automatic_enable = true,
      })
      vim.lsp.enable(system_servers)

      -- Keymaps, only in buffers with a language server attached.
      -- Built-in Neovim defaults you also get: K (hover), grn (rename), gra (code action),
      -- grr (references), gri (implementation), gO (symbols), [d / ]d (prev/next diagnostic).
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          local map = function(keys, fn, desc)
            vim.keymap.set("n", keys, fn, { buffer = args.buf, desc = desc })
          end
          local tb = function(name) return function() require("telescope.builtin")[name]() end end
          map("gd", tb("lsp_definitions"), "Go to definition")
          map("gr", tb("lsp_references"), "Find references")
          map("gD", vim.lsp.buf.declaration, "Go to declaration")
          map("<leader>cr", vim.lsp.buf.rename, "Rename symbol")
          map("<leader>ca", vim.lsp.buf.code_action, "Code action")
          map("<leader>cf", function() vim.lsp.buf.format({ async = true }) end, "Format file")
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          -- Let pyright own hover docs in Python; ruff's hover is just lint-rule text.
          if client.name == "ruff" then client.server_capabilities.hoverProvider = false end
          if client.name == "clangd" then
            map("<leader>ch", "<cmd>LspClangdSwitchSourceHeader<CR>", "Switch .c/.cpp <-> header")
          end
        end,
      })
    end,
  },

  -- Makes lua_ls understand Neovim's Lua API while editing this config.
  { "folke/lazydev.nvim", ft = "lua", opts = {} },
}
