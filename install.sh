#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_SRC="$DOTFILES_DIR/claude"
VSCODE_SRC="$DOTFILES_DIR/vscode"
CLAUDE_HOME="$HOME/.claude"

# ─── Claude Code ───────────────────────────────────────────────

echo "==> Claude Code environment"
mkdir -p "$CLAUDE_HOME"

# Core config files (symlink)
for f in settings.json settings.local.json settings.json.template CLAUDE.md RTK.md .env; do
  if [ -f "$CLAUDE_SRC/$f" ]; then
    ln -sf "$CLAUDE_SRC/$f" "$CLAUDE_HOME/$f"
    echo "  Linked $f"
  fi
done

# Skills (copy entire directory tree)
if [ -d "$CLAUDE_SRC/skills" ]; then
  mkdir -p "$CLAUDE_HOME/skills"
  cp -r "$CLAUDE_SRC/skills/"* "$CLAUDE_HOME/skills/"
  echo "  Copied skills/ ($(ls -d "$CLAUDE_SRC/skills/"*/ 2>/dev/null | wc -l) skills)"
fi

# Custom Tools
if [ -d "$CLAUDE_SRC/Tools" ]; then
  mkdir -p "$CLAUDE_HOME/Tools"
  cp -r "$CLAUDE_SRC/Tools/"* "$CLAUDE_HOME/Tools/"
  echo "  Copied Tools/"
fi

# Hooks
if [ -d "$CLAUDE_SRC/hooks" ]; then
  mkdir -p "$CLAUDE_HOME/hooks"
  cp -r "$CLAUDE_SRC/hooks/"* "$CLAUDE_HOME/hooks/"
  chmod +x "$CLAUDE_HOME/hooks/"*.ts 2>/dev/null || true
  echo "  Copied hooks/"
fi

# Plugin manifests (for reference — plugins still need reinstall)
if [ -d "$CLAUDE_SRC/plugins" ]; then
  mkdir -p "$CLAUDE_HOME/plugins"
  cp "$CLAUDE_SRC/plugins/"*.json "$CLAUDE_HOME/plugins/" 2>/dev/null || true
  echo "  Copied plugin manifests"
fi

# Install plugins if claude CLI is available
if command -v claude &>/dev/null; then
  echo "  Installing plugins..."
  claude plugin add JuliusBrussee/caveman 2>/dev/null || echo "  WARN: caveman plugin install failed"
  echo "  Done."
else
  echo "  SKIP: claude CLI not found — install plugins manually:"
  echo "    claude plugin add JuliusBrussee/caveman"
fi

# Install graphify if uv/pipx available
if command -v uv &>/dev/null; then
  echo "  Installing graphify via uv..."
  uv tool install graphifyy 2>/dev/null && graphify install 2>/dev/null || echo "  WARN: graphify install failed"
elif command -v pipx &>/dev/null; then
  echo "  Installing graphify via pipx..."
  pipx install graphifyy 2>/dev/null && graphify install 2>/dev/null || echo "  WARN: graphify install failed"
fi

# Install RTK if cargo available and rtk not found
if ! command -v rtk &>/dev/null; then
  if command -v cargo &>/dev/null; then
    echo "  Installing RTK via cargo..."
    cargo install rtk-cli 2>/dev/null || echo "  WARN: RTK install failed"
  else
    echo "  SKIP: rtk not found and cargo not available"
  fi
else
  echo "  RTK already installed: $(rtk --version 2>/dev/null || echo 'unknown')"
fi

# ─── VS Code / code-server ────────────────────────────────────

echo ""
echo "==> VS Code / code-server"

if command -v code-server &>/dev/null; then
  TARGET_DIR="$HOME/.local/share/code-server/User"
  EXT_CMD="code-server --install-extension"
elif [ -d "$HOME/.local/share/code-server/User" ]; then
  TARGET_DIR="$HOME/.local/share/code-server/User"
  EXT_CMD="code-server --install-extension"
elif command -v code &>/dev/null; then
  TARGET_DIR="$HOME/.config/Code/User"
  EXT_CMD="code --install-extension"
else
  echo "  SKIP: no VS Code or code-server found"
  TARGET_DIR=""
  EXT_CMD=""
fi

if [ -n "$TARGET_DIR" ]; then
  mkdir -p "$TARGET_DIR"
  echo "  Target: $TARGET_DIR"

  # Symlink settings
  for f in settings.json keybindings.json; do
    if [ -f "$VSCODE_SRC/$f" ]; then
      ln -sf "$VSCODE_SRC/$f" "$TARGET_DIR/$f"
      echo "  Linked $f"
    fi
  done

  # Install extensions
  if [ -f "$VSCODE_SRC/extensions.txt" ]; then
    echo "  Installing extensions..."
    while IFS= read -r ext; do
      [ -z "$ext" ] && continue
      $EXT_CMD "$ext" --force 2>/dev/null || echo "  WARN: failed to install $ext"
    done < "$VSCODE_SRC/extensions.txt"
    echo "  Extensions done."
  fi
fi

echo ""
echo "==> Dotfiles applied."