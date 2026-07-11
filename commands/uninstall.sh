#!/usr/bin/env bash
# jv uninstall — reverse setup: remove symlinks, optionally restore latest backup.
# Does NOT uninstall Homebrew packages or delete cloned nvim/obsidian repos.
set -euo pipefail
: "${DOTFILES_DIR:=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$DOTFILES_DIR/lib/common.sh"
source "$DOTFILES_DIR/lib/links.sh"

bold "This removes jv's symlinks (does NOT uninstall brew packages or delete your repos)."
confirm "Continue?" || { info "Aborted."; exit 0; }

step "Removing config symlinks"
for f in "${CONFIG_LINKS[@]}"; do
  dst="$HOME/.config/$f"
  if [[ -L "$dst" && "$(readlink "$dst")" == "$DOTFILES_DIR/config/$f" ]]; then
    rm "$dst"; ok "unlinked $f"
  fi
done

step "Removing jv from PATH"
if [[ -L "$HOME/.local/bin/jv" ]]; then rm "$HOME/.local/bin/jv"; ok "removed ~/.local/bin/jv"; fi

# Restore the most recent backup, if any
latest="$(ls -dt "$HOME"/.dotfiles-backup-* 2>/dev/null | head -1 || true)"
if [[ -n "$latest" && -d "$latest" ]]; then
  step "Backup found: ${latest/#$HOME/~}"
  if confirm "Restore configs from this backup?"; then
    (cd "$latest" && find . -type f -print0 | while IFS= read -r -d '' rel; do
        dst="$HOME/.config/${rel#./}"
        mkdir -p "$(dirname "$dst")"
        cp -a "$rel" "$dst"
      done)
    ok "restored from ${latest/#$HOME/~}"
  fi
fi

echo
bold "✓ Uninstalled jv's symlinks."
info "Left intact: brew packages, ~/.config/nvim, ~/Documents/obsidian-vault, the managed ~/.zshrc block."
info "To fully clean the shell, remove the '# ─── dotfiles ─' block from ~/.zshrc."
