-- Tree-sitter: accurate syntax highlighting. Uses the `main` branch (the current
-- rewrite); it compiles parsers with the `tree-sitter` CLI from Homebrew.
local parsers = {
  "python", "json", "yaml", "toml", "xml", "matlab", "c", "cpp", "cmake", "make",
  "javascript", "typescript", "tsx", "html", "css", "scss", "sql", "swift",
  "dockerfile", "latex", "bibtex",
  "lua", "bash", "markdown", "markdown_inline",
  "vim", "vimdoc", "query", "regex",
  -- Highlighting only (no language server); you can open these without the language installed.
  "go", "rust", "java", "kotlin", "c_sharp", "ruby", "php", "r", "julia", "perl",
  "haskell", "scala", "zig", "objc", "fish", "awk", "jq",
  "json5", "ini", "csv", "tsv", "graphql", "proto", "hcl", "terraform", "nix",
  "diff", "git_config", "gitcommit", "gitignore", "git_rebase", "gitattributes",
  "rst", "http", "ssh_config", "vue", "svelte", "comment",
}

return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    require("nvim-treesitter").install(parsers)

    -- .m files may be detected as "matlab" or "octave"; use the matlab parser for both.
    vim.treesitter.language.register("matlab", "octave")
    vim.treesitter.language.register("yaml", "yaml.docker-compose")

    -- Turn on tree-sitter highlighting for any buffer that has a parser.
    vim.api.nvim_create_autocmd("FileType", {
      callback = function(args) pcall(vim.treesitter.start, args.buf) end,
    })
  end,
}
