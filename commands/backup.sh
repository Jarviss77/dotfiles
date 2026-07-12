#!/usr/bin/env bash
# jv backup — refresh Brewfile.full + Claude config from this machine, then commit & push.
set -euo pipefail
: "${DOTFILES_DIR:=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$DOTFILES_DIR/lib/common.sh"
source "$DOTFILES_DIR/lib/claude.sh"

[[ -d /opt/homebrew/bin ]] && eval "$(/opt/homebrew/bin/brew shellenv)" 2>/dev/null || true
command -v brew >/dev/null || fail "brew not found"

cd "$DOTFILES_DIR"

step "Dumping installed packages → Brewfile.full"
brew bundle dump --file=Brewfile.full --force >/dev/null 2>&1 && ok "Brewfile.full refreshed"

step "Snapshotting Claude Code config"
backup_claude

if git diff --quiet 2>/dev/null && [[ -z "$(git status --porcelain)" ]]; then
  info "No changes — repo already matches this machine."
  exit 0
fi

step "Changes to commit"
git add -A
git --no-pager diff --cached --stat

echo
confirm "Commit and push these to origin?" || { info "Left staged, not committed."; exit 0; }

step "Committing"
git commit -m "chore: backup — Brewfile.full + Claude config ($(date +%Y-%m-%d))" >/dev/null && ok "committed"
git push >/dev/null 2>&1 && ok "pushed to $(git remote get-url origin 2>/dev/null)" || warn "push failed (check auth/branch)"

echo
bold "✓ Backup complete"
