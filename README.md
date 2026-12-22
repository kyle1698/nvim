# Neovim config

A small, commented Neovim setup: language servers for most languages, autocomplete,
tree-sitter highlighting, a fuzzy file finder, a theme that matches Ghostty, and
Cmd+C / Cmd+V to the macOS clipboard.

Leader key is **Space**. Press it and wait a moment: a popup (which-key) lists what's available.

---

## Contents

- [Layout](#layout)
- [Setting up on a new machine](#setting-up-on-a-new-machine)
- [Cheat sheet](#cheat-sheet)
- [Features](#features)
  - [Theme and the current line](#theme-and-the-current-line)
  - [Clipboard](#clipboard)
  - [Finding files (Telescope)](#finding-files-telescope)
  - [Language servers (LSP)](#language-servers-lsp)
  - [Autocomplete](#autocomplete)
  - [Syntax highlighting (tree-sitter)](#syntax-highlighting-tree-sitter)
- [Plugins](#plugins)
- [Maintenance](#maintenance)
- [Troubleshooting](#troubleshooting)

---

## Layout

```
init.lua                    entry point: sets leader, loads the three files below
lua/config/options.lua      editor settings (line numbers, cursorline, tabs, search, diagnostics)
lua/config/keymaps.lua      general keymaps (clipboard, window movement)
lua/config/lazy.lua         installs/starts the plugin manager, loads lua/plugins/*
lua/plugins/colorscheme.lua theme selection (ghostty / palenight)
lua/plugins/lsp.lua         language servers + LSP keymaps
lua/plugins/completion.lua  autocomplete menu
lua/plugins/telescope.lua   fuzzy finder + its keymaps
lua/plugins/treesitter.lua  syntax parsers
lua/plugins/which-key.lua   keymap popup
colors/ghostty.lua          the "ghostty" colorscheme itself
lazy-lock.json              exact plugin versions (keep it with the config)
```

Every file in `lua/plugins/` is picked up automatically. To add a plugin, make a new file there
that returns a plugin spec.

---

## Setting up on a new machine

1. Install Neovim and the external tools the config uses:

   ```sh
   brew install neovim node ripgrep fd tree-sitter-cli
   xcode-select --install   # clangd (C/C++), sourcekit-lsp (Swift), make, cc
   ```

   | Tool | Why |
   |---|---|
   | `node` | Many language servers are Node programs (pyright, JSON, YAML, HTML, CSS, TypeScript, ...) |
   | `ripgrep` | Telescope's "search text in project" (`Space f g`) |
   | `fd` | Telescope's file finder (`Space f f`) |
   | `tree-sitter-cli` | Compiles the syntax-highlighting parsers |
   | Xcode command-line tools | `clangd`, `sourcekit-lsp`, and a C compiler for parsers / fzf-native |

2. Put this folder at `~/.config/nvim`.

3. Start `nvim`. On first launch:
   - lazy.nvim installs itself and all plugins (pinned to `lazy-lock.json`).
   - nvim-treesitter downloads and compiles the parsers (takes a minute or two, runs in the background).
   - The first time you open a code file, Mason installs the language servers in the background.
     Watch progress with `:Mason`.

4. This setup assumes [Ghostty](https://ghostty.org) as the terminal. Add this line to its config
   (`~/Library/Application Support/com.mitchellh.ghostty/config.ghostty`) so Cmd+C reaches Neovim:

   ```
   keybind = performable:super+c=copy_to_clipboard:mixed
   ```

   Reload Ghostty's config with Cmd+Shift+, (comma). See [Clipboard](#clipboard) for why.

---

## Cheat sheet

### General

| Key | Mode | Action |
|---|---|---|
| `Space` (wait) | normal | Show available keymaps |
| `Esc` | normal | Clear search highlight |
| `Ctrl-h/j/k/l` | normal | Move to the split left/down/up/right |
| `<` / `>` | visual | Indent / un-indent and keep the selection |
| `Ctrl-^` | normal | Jump back to the previous file (built-in Vim) |

### Clipboard

| Key | Mode | Action |
|---|---|---|
| `Cmd+C` | visual | Copy selection to the macOS clipboard |
| `Cmd+C` | normal | Copy current line to the clipboard |
| `Cmd+V` | any | Paste from the clipboard (handled by Ghostty) |
| `Space y` / `Space Y` | normal/visual | Yank to clipboard / yank line to clipboard |
| `Space p` | normal/visual | Paste from clipboard |

Plain `y` / `p` still use Vim's internal registers only.

### Finding things (Telescope)

| Key | Action |
|---|---|
| `Space Space` | Switch between open files (most recent first) |
| `Space f f` | Find a file in the project |
| `Space f r` | Recent files in this project (remembered across sessions) |
| `Space f R` | Recent files anywhere |
| `Space f g` | Search text across the project |
| `Space f w` | Search the word under the cursor |
| `Space /` | Fuzzy search inside the current file |
| `Space f d` | List diagnostics (errors/warnings) |
| `Space f s` | Symbols (functions, classes, ...) in this file |
| `Space f h` | Search Neovim's help |
| `Space f k` | Search all keymaps |
| `Space f .` | Reopen the last search |

Inside a picker: type to filter · `Ctrl-j/k` or arrows to move · `Enter` open · `Ctrl-v` open in
vertical split · `Ctrl-x` open in horizontal split · `Esc` close.

### Code (when a language server is attached)

| Key | Action |
|---|---|
| `K` | Hover documentation |
| `gd` | Go to definition |
| `gr` | Find references (in Telescope) |
| `gD` | Go to declaration |
| `Space c r` | Rename symbol everywhere |
| `Space c a` | Code actions (quick fixes, organize imports, ...) |
| `Space c f` | Format the file |
| `Space c h` | C/C++: switch between source and header |
| `Space e` | Show the full diagnostic message under the cursor |
| `[d` / `]d` | Previous / next diagnostic |
| `gO` | Document outline (built-in) |
| `Ctrl-s` | Signature help (insert mode, built-in) |

Neovim's other built-in LSP keys also work: `grn` rename, `gra` code action, `grr` references,
`gri` implementation.

### Autocomplete (insert mode)

| Key | Action |
|---|---|
| `Tab` / `Shift-Tab` | Next / previous suggestion (or jump between snippet placeholders) |
| `Up` / `Down`, `Ctrl-n` / `Ctrl-p` | Next / previous suggestion |
| `Enter` | Accept the selected suggestion |
| `Ctrl-e` | Close the menu |
| `Ctrl-Space` | Open the menu manually / toggle the docs panel |
| `Ctrl-f` / `Ctrl-b` | Scroll the docs panel |
| `Ctrl-k` | Show / hide the function signature |

---

## Features

### Theme and the current line

- **`ghostty` theme** (default), defined in `colors/ghostty.lua`. It uses Ghostty's built-in default
  colors (background `#282c34`, white text, Tomorrow Night palette), so Neovim blends into the terminal.
  It's generated by `mini.base16` from 16 colors, which gives consistent colors for syntax, LSP,
  Telescope, completion menus, etc. Edit the palette at the top of that file to tweak colors.
- **Palenight** is installed too. Try it with `:colorscheme material`, go back with
  `:colorscheme ghostty`. To make it permanent, change `THEME` at the top of
  `lua/plugins/colorscheme.lua`.
- **Current line**: a full-width highlight bar (`cursorline` + `cursorlineopt=both`), with the
  current line number in bold yellow. Other line numbers are relative (`relativenumber`) and muted.
  The colors are set at the bottom of `colors/ghostty.lua` (and in `colorscheme.lua` for Palenight).

### Clipboard

Vim normally yanks into its own registers, not the macOS clipboard. Here:

- `Cmd+C` copies the visual selection (or the current line) into the clipboard via the `+` register.
- `Cmd+V` is handled by Ghostty, which pastes the clipboard as typed text. Works in every mode.
- `Space y` / `Space p` do the same from the keyboard without Cmd.

**How Cmd+C reaches Neovim.** By default Ghostty owns Cmd+C, so Neovim never sees it. The
`performable:` keybind in Ghostty's config means Ghostty only uses Cmd+C if Ghostty itself has a
selection; otherwise it passes the key through. Neovim enables the "CSI u" keyboard protocol, so it
receives Cmd+C as `<D-c>` and maps that to "copy to clipboard". Because Neovim has the mouse enabled,
dragging with the mouse makes a Neovim visual selection, which Cmd+C then copies. In the plain shell,
Cmd+C copies a Ghostty selection as before.

### Finding files (Telescope)

Telescope is a fuzzy finder: open a picker, type a few letters of what you want (in any order,
gaps allowed), press Enter.

Searches start from Neovim's current directory, so the simplest workflow is:

```sh
cd ~/code/my-project
nvim .
```

then `Space f f` to open any file, `Space Space` to flip between files you have open, and
`Space f r` to get back to what you were working on last time (recent files are remembered after
you quit). If you started Neovim somewhere else, `:cd ~/code/my-project` changes the root.

File search uses `fd` and includes dotfiles but skips `.git/`. Text search uses `ripgrep` and
respects `.gitignore`.

### Language servers (LSP)

A language server is a separate program that understands one language. Neovim talks to it to get
errors and warnings as you type, autocomplete, hover docs, go to definition, find references,
rename and code actions. All of that is configured in `lua/plugins/lsp.lua`.

**Installed through Mason** (`:Mason` shows them; stored in `~/.local/share/nvim/mason`):

| Language / files | Server | Notes |
|---|---|---|
| Python | `pyright` | Types, completion, go to definition |
| Python | `ruff` | Fast linting and formatting (`Space c f`). Hover is turned off so pyright's docs win. |
| JSON | `jsonls` | Validates against known schemas (package.json, tsconfig, ...) via SchemaStore |
| YAML | `yamlls` | Schemas for GitHub Actions, Kubernetes, compose files, etc. via SchemaStore |
| TOML | `tombi` | pyproject.toml, Cargo.toml, ... with schema checking |
| XML | `lemminx` | |
| Bash / sh / zsh scripts | `bashls` | |
| Lua | `lua_ls` | Knows Neovim's API via lazydev (for editing this config) |
| JavaScript / TypeScript / JSX / TSX | `ts_ls` | |
| HTML | `html` | |
| CSS / SCSS / Less | `cssls` | |
| Markdown | `marksman` | Link completion, broken-link warnings, heading outline |
| LaTeX / BibTeX | `texlab` | Completion, diagnostics, outline. Building PDFs would need a TeX engine (not installed). |
| Spelling / grammar | `harper_ls` | Checks prose (Markdown, text, commit messages) and comments in code |
| CMake | `neocmake` | `CMakeLists.txt` |
| Dockerfile | `dockerls` | |
| docker-compose | `docker_compose_language_service` | `docker-compose.yml`, `compose.yaml`, `docker-compose.*.yml` (filetype set in `options.lua`) |

**Already on the system** (from the Xcode command-line tools, not Mason):

| Language | Server | Notes |
|---|---|---|
| C / C++ / Objective-C | `clangd` | Apple's build, which finds macOS SDK headers automatically |
| Swift | `sourcekit` | Restricted to Swift so it doesn't compete with clangd |

**C/C++ projects:** for single files clangd just works. For projects with include paths or special
flags, give clangd either a `compile_commands.json` (CMake:
`cmake -DCMAKE_EXPORT_COMPILE_COMMANDS=ON ...`) or a `compile_flags.txt` in the project root with
one flag per line (e.g. `-Iinclude`, `-std=c++20`).

**Not set up:**
- MATLAB/Octave `.m` files get syntax highlighting only. There's no Octave server, and `matlab_ls`
  requires MATLAB itself.
- SQL gets highlighting only. `sqls` needs Go to build (`brew install go`, then add `"sqls"` to the
  list).

**Adding a language server:** find its name in `:Mason` (or the
[nvim-lspconfig server list](https://github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md)),
add it to the `servers` list at the top of `lua/plugins/lsp.lua`, and restart Neovim. Mason installs
it and it turns on automatically. If the program is already installed on your system instead,
add it to `system_servers`.

### Autocomplete

Provided by `blink.cmp` (`lua/plugins/completion.lua`). Suggestions appear as you type in insert
mode. They come from:

- the language server (functions, variables, methods after `.`),
- file paths (after `./` or `/`),
- snippets from `friendly-snippets` (e.g. `def`, `for`, `class` templates),
- words already in the open file.

Nothing is preselected, so pressing `Enter` with the menu open just inserts a newline until you
`Tab` to a suggestion. With an item highlighted, the docs panel shows on the side. After accepting a
snippet, `Tab` / `Shift-Tab` jump between its placeholders. When you type `(` after a function, a
popup shows its parameters.

### Syntax highlighting (tree-sitter)

Tree-sitter is a parser built into Neovim. Instead of guessing with regular expressions line by
line (Vim's classic highlighting), it builds a real syntax tree of the file, so highlighting is
more accurate: multi-line strings, nested code, code embedded in other code (JS in HTML, etc.),
and finer distinctions like parameters vs. local variables.

Each language needs a small compiled parser. `nvim-treesitter` downloads and builds them (into
`~/.local/share/nvim/site/parser`). Parsers only describe syntax, so they work without the language
itself being installed. The list is at the top of `lua/plugins/treesitter.lua`. Installed parsers
cover:

- **Languages:** Python, C, C++, Objective-C, Swift, Lua, Bash, Fish, JavaScript, TypeScript, TSX,
  Go, Rust, Java, Kotlin, C#, Ruby, PHP, R, Julia, Perl, Haskell, Scala, Zig, MATLAB/Octave, SQL,
  awk, jq
- **Web:** HTML, CSS, SCSS, Vue, Svelte, GraphQL
- **Data / config:** JSON, JSON5, YAML, TOML, XML, INI, CSV, TSV, protobuf, HCL / Terraform, Nix,
  SSH config, HTTP
- **Docs:** Markdown, reStructuredText, LaTeX, BibTeX, Vim help
- **Build / tooling:** CMake, Make, Dockerfile, Git (commit, config, ignore, attributes, rebase),
  diff, Vimscript
- **comment:** highlights `TODO`, `FIXME`, `NOTE`, ... inside comments in every language

Any file type without a parser falls back to Vim's built-in syntax highlighting, which covers
hundreds of formats, so nearly everything you open is highlighted.

Tree-sitter (highlighting) and language servers (understanding) are independent: a file can have
either, both or neither.

---

## Plugins

Managed by lazy.nvim. Versions are pinned in `lazy-lock.json`. `:Lazy` shows them all.

| Plugin | What it does | Configured in |
|---|---|---|
| [lazy.nvim](https://github.com/folke/lazy.nvim) | Plugin manager: installs, updates, lazy-loads everything | `lua/config/lazy.lua` |
| [mini.base16](https://github.com/nvim-mini/mini.base16) | Builds the `ghostty` colorscheme from a 16-color palette | `colors/ghostty.lua` |
| [material.nvim](https://github.com/marko-cerovac/material.nvim) | Palenight theme (only loaded if selected) | `lua/plugins/colorscheme.lua` |
| [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) | Installs/updates tree-sitter parsers (`main` branch) | `lua/plugins/treesitter.lua` |
| [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) | Ready-made settings for each language server | `lua/plugins/lsp.lua` |
| [mason.nvim](https://github.com/mason-org/mason.nvim) | Downloads and installs language servers (`:Mason`) | `lua/plugins/lsp.lua` |
| [mason-lspconfig.nvim](https://github.com/mason-org/mason-lspconfig.nvim) | Installs the servers listed in `lsp.lua` and turns them on | `lua/plugins/lsp.lua` |
| [SchemaStore.nvim](https://github.com/b0o/SchemaStore.nvim) | Catalog of JSON/YAML schemas for jsonls and yamlls | `lua/plugins/lsp.lua` |
| [lazydev.nvim](https://github.com/folke/lazydev.nvim) | Teaches lua_ls the Neovim API, for editing this config | `lua/plugins/lsp.lua` |
| [blink.cmp](https://github.com/saghen/blink.cmp) | Autocomplete menu, docs panel, signature help | `lua/plugins/completion.lua` |
| [friendly-snippets](https://github.com/rafamadriz/friendly-snippets) | Snippet collection for many languages | (used by blink.cmp) |
| [telescope.nvim](https://github.com/nvim-telescope/telescope.nvim) | Fuzzy finder for files, text, buffers, symbols, help | `lua/plugins/telescope.lua` |
| [telescope-fzf-native.nvim](https://github.com/nvim-telescope/telescope-fzf-native.nvim) | Faster, better fuzzy matching for Telescope (compiled with `make`) | `lua/plugins/telescope.lua` |
| [plenary.nvim](https://github.com/nvim-lua/plenary.nvim) | Utility library required by Telescope | (dependency) |
| [nvim-web-devicons](https://github.com/nvim-tree/nvim-web-devicons) | File-type icons in Telescope and menus (Ghostty bundles the icon font) | (dependency) |
| [which-key.nvim](https://github.com/folke/which-key.nvim) | Popup listing available keys after `Space` | `lua/plugins/which-key.lua` |

---

## Maintenance

| Task | How |
|---|---|
| Update plugins | `:Lazy` then `U`. This updates `lazy-lock.json`; `:Lazy restore` rolls back to it. |
| Update language servers | `:Mason` then `U` |
| Update parsers | `:TSUpdate` |
| Add a language server | Add its name to `servers` in `lua/plugins/lsp.lua` |
| Add a parser | Add its name to `parsers` in `lua/plugins/treesitter.lua` |
| Add a plugin | New file in `lua/plugins/` returning a spec, e.g. `return { "author/plugin", opts = {} }` |
| Health check | `:checkhealth` (or `:checkhealth vim.lsp`, `:checkhealth nvim-treesitter`, ...) |

---

## Troubleshooting

- **No errors/completion in a file?** Run `:checkhealth vim.lsp` to see which servers are attached
  to the current buffer. If the server is missing, check `:Mason` (installed?) and that the
  filetype (`:set filetype?`) is one the server handles.
- **A server keeps failing to install:** open `:Mason`, select it, and read the log. Most need
  `node` on your `PATH`.
- **Highlighting looks basic:** check `:Inspect` on a word. If it shows only `Syntax` groups and no
  `Treesitter` ones, the parser is missing; add it to `treesitter.lua`, or run `:TSInstall <lang>`.
- **Cmd+C does nothing in Neovim:** make sure the Ghostty keybind above is in the Ghostty config and
  the config was reloaded.
- **LSP log** is at `~/.local/state/nvim/logs/lsp.log` (`:lua vim.cmd.edit(vim.lsp.log.get_filename())`).
  Many servers write routine info messages to stderr, which Neovim logs at `ERROR` level, so
  `ERROR` lines there aren't necessarily problems.
- **Start fresh:** delete `~/.local/share/nvim` (plugins, servers, parsers) and
  `~/.local/state/nvim`, then restart Neovim to reinstall everything.
