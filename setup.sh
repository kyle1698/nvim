#!/usr/bin/env bash
# Installs what this Neovim config needs, if missing, and adds Ghostty's Cmd+C keybind.
# Assumes macOS with Homebrew and this repo at ~/.config/nvim. Safe to rerun; never upgrades.
# Plugins, parsers and language servers install themselves on nvim's first launch.
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[ "$DIR" = "$HOME/.config/nvim" ] || { echo "nvim: this config must live at ~/.config/nvim (it's at $DIR)" >&2; exit 1; }

# clangd, sourcekit-lsp and a C compiler for parsers. The installer is a GUI dialog that
# returns immediately, so stop and have the user rerun once it finishes.
if ! xcode-select -p >/dev/null 2>&1; then
  xcode-select --install
  echo "nvim: Xcode Command Line Tools are installing in a separate window; rerun this when it finishes." >&2
  exit 1
fi

command -v brew >/dev/null || { echo "nvim: Homebrew not found; install it from https://brew.sh first." >&2; exit 1; }
for f in neovim node ripgrep fd tree-sitter-cli; do
  if brew list --formula "$f" >/dev/null 2>&1; then echo "$f: already installed"; continue; fi
  brew install "$f" || { echo "nvim: brew install $f failed" >&2; exit 1; }
  echo "$f: installed"
done

# Lets Cmd+C reach Neovim (see README, Clipboard).
GHOSTTY_CONF="${NVIM_GHOSTTY_CONFIG:-$HOME/Library/Application Support/com.mitchellh.ghostty/config.ghostty}"
KEYBIND='keybind = performable:super+c=copy_to_clipboard:mixed'
if grep -qxF "$KEYBIND" "$GHOSTTY_CONF" 2>/dev/null; then
  echo "ghostty: Cmd+C keybind already set"
elif grep -q 'super+c=' "$GHOSTTY_CONF" 2>/dev/null; then
  echo "nvim: $GHOSTTY_CONF already binds super+c differently; left it alone. Wanted: $KEYBIND" >&2
  exit 1
else
  mkdir -p "$(dirname "$GHOSTTY_CONF")"
  printf '\n# nvim: let Cmd+C reach Neovim\n%s\n' "$KEYBIND" >>"$GHOSTTY_CONF"
  echo "ghostty: added the Cmd+C keybind to $GHOSTTY_CONF (reload with Cmd+Shift+,)"
fi
