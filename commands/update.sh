#!/usr/bin/env bash
# jv update — pull latest, upgrade brew/mise, re-apply configs, sync nvim.
set -euo pipefail
: "${DOTFILES_DIR:=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$DOTFILES_DIR/lib/common.sh"
source "$DOTFILES_DIR/lib/links.sh"

# personalization (for vault path)
VAULT_DIR="$HOME/Documents/obsidian-vault"
[[ -f "$DOTFILES_DIR/dotfiles.conf" ]]       && source "$DOTFILES_DIR/dotfiles.conf"
[[ -f "$DOTFILES_DIR/dotfiles.conf.local" ]] && source "$DOTFILES_DIR/dotfiles.conf.local"

[[ -d /opt/homebrew/bin ]] && eval "$(/opt/homebrew/bin/brew shellenv)" 2>/dev/null || true

ff_pull() {  # $1 dir  $2 label
  local d="$1" l="$2"
  [[ -d "$d/.git" ]] || { warn "$l — not a git repo, skipping"; return; }
  if [[ -n "$(git -C "$d" status --porcelain)" ]]; then
    warn "$l has local changes — skipping pull"; return
  fi
  git -C "$d" pull --ff-only >/dev/null 2>&1 && ok "$l updated" || warn "$l pull failed"
}

step "Dotfiles repo"
ff_pull "$DOTFILES_DIR" "dotfiles"

step "Homebrew"
brew update >/dev/null 2>&1 && ok "brew index updated"
brew upgrade && ok "formulae/casks upgraded"
brew bundle --file="$DOTFILES_DIR/Brewfile" && ok "Brewfile applied"
brew cleanup >/dev/null 2>&1 && ok "brew cleaned up"

step "Language runtimes (mise)"
if command -v mise >/dev/null; then
  eval "$(mise activate bash)" 2>/dev/null || true
  mise upgrade && ok "mise runtimes upgraded"
else
  warn "mise not found — skipping"
fi

step "Re-applying configs"
link_configs
link_jv

step "Neovim plugins"
if command -v nvim >/dev/null; then
  nvim --headless "+Lazy! sync" +qa >/dev/null 2>&1 && ok "nvim plugins synced" || warn "nvim sync failed"
else
  warn "nvim not found — skipping"
fi

step "External repos (fast-forward when clean)"
ff_pull "$HOME/.config/nvim" "neovim-config"
ff_pull "$VAULT_DIR" "obsidian-vault"

echo
bold "✓ Update complete"
