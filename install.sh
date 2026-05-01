#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
VSCODE_SRC="$DOTFILES_DIR/vscode"

# Detect target: code-server or local VS Code
if command -v code-server &>/dev/null; then
  TARGET_DIR="$HOME/.local/share/code-server/User"
  EXT_CMD="code-server --install-extension"
elif [ -d "$HOME/.local/share/code-server/User" ]; then
  TARGET_DIR="$HOME/.local/share/code-server/User"
  EXT_CMD="code-server --install-extension"
else
  TARGET_DIR="$HOME/.config/Code/User"
  EXT_CMD="code --install-extension"
fi

echo "==> Target: $TARGET_DIR"
mkdir -p "$TARGET_DIR"

# Symlink settings.json
if [ -f "$VSCODE_SRC/settings.json" ]; then
  ln -sf "$VSCODE_SRC/settings.json" "$TARGET_DIR/settings.json"
  echo "  Linked settings.json"
fi

# Symlink keybindings.json
if [ -f "$VSCODE_SRC/keybindings.json" ]; then
  ln -sf "$VSCODE_SRC/keybindings.json" "$TARGET_DIR/keybindings.json"
  echo "  Linked keybindings.json"
fi

# Install extensions
if [ -f "$VSCODE_SRC/extensions.txt" ]; then
  echo "==> Installing extensions..."
  while IFS= read -r ext; do
    [ -z "$ext" ] && continue
    $EXT_CMD "$ext" --force 2>/dev/null || echo "  WARN: failed to install $ext"
  done < "$VSCODE_SRC/extensions.txt"
  echo "  Done."
fi

echo "==> Dotfiles applied."