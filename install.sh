#!/usr/bin/env bash
# install.sh — bootstrap a minimal dark coding terminal rig on macOS
#   • Ghostty + cmux + Starship + Geist Mono Nerd Font
#   • zsh plugins, atuin, fzf, zoxide, eza, bat, rg, fd, delta, dust, btop
#   • macchina, spotify_player, ccusage
#
# Idempotent: safe to re-run. Existing files are backed up to ~/.dotfiles-backup-<ts>/.
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/<user>/dotfiles/main/install.sh | bash
#   # or
#   git clone https://github.com/<user>/dotfiles ~/Developer/dotfiles && bash ~/Developer/dotfiles/install.sh

set -euo pipefail

# ─── Paths ────────────────────────────────────────────────────
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
MARKER="# ─── dotfiles ─────────────────────────────────────────────────"

# ─── Pretty output ────────────────────────────────────────────
bold()  { printf "\033[1m%s\033[0m\n" "$*"; }
info()  { printf "  \033[36m→\033[0m %s\n" "$*"; }
ok()    { printf "  \033[32m✓\033[0m %s\n" "$*"; }
warn()  { printf "  \033[33m!\033[0m %s\n" "$*"; }
fail()  { printf "  \033[31m✗\033[0m %s\n" "$*" >&2; exit 1; }
step()  { printf "\n\033[1;35m▸\033[0m \033[1m%s\033[0m\n" "$*"; }

[[ "$(uname)" == "Darwin" ]] || fail "macOS only."

# ─── 1. Homebrew ──────────────────────────────────────────────
step "Homebrew"
if ! command -v brew >/dev/null; then
  info "installing Homebrew…"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
# Make brew available on arm64 macs in this shell
if [[ -d /opt/homebrew/bin ]]; then eval "$(/opt/homebrew/bin/brew shellenv)"; fi
ok "brew $(brew --version | head -1)"

# ─── 2. Brewfile ──────────────────────────────────────────────
step "Installing Brewfile (CLI tools, apps, fonts)"
brew bundle --file="$DOTFILES_DIR/Brewfile"
ok "Brewfile applied"

# ─── 3. Rust + cargo crates ───────────────────────────────────
step "Rust + cargo crates"
if ! command -v cargo >/dev/null; then
  info "installing rustup…"
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --default-toolchain stable
fi
# shellcheck disable=SC1090
[[ -f "$HOME/.cargo/env" ]] && source "$HOME/.cargo/env"

if ! command -v spotify_player >/dev/null; then
  info "installing spotify_player (compiles, ~3 min)…"
  LIBRARY_PATH="$(brew --prefix libsixel)/lib:${LIBRARY_PATH:-}" \
  PKG_CONFIG_PATH="$(brew --prefix libsixel)/lib/pkgconfig:${PKG_CONFIG_PATH:-}" \
    cargo install spotify_player --features image,sixel,daemon,streaming,notify,media-control
fi
ok "cargo crates ready (spotify_player)"

# ─── 4. Node + ccusage ────────────────────────────────────────
step "Node + ccusage"
if ! command -v node >/dev/null; then
  warn "node not found — install nvm/node manually, then re-run."
  warn "  curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash"
else
  if ! command -v ccusage >/dev/null; then
    info "installing ccusage…"
    npm i -g ccusage
  fi
  ok "ccusage $(ccusage --version 2>/dev/null | head -1)"
fi

# ─── 5. oh-my-zsh + zsh plugins ───────────────────────────────
step "oh-my-zsh + plugins"
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
  info "installing oh-my-zsh…"
  RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi
ok "oh-my-zsh present"

# ─── 6. Symlink config files ──────────────────────────────────
step "Linking config files"
mkdir -p "$HOME/.config"
link() {
  local src="$DOTFILES_DIR/config/$1"
  local dst="$HOME/.config/$1"
  [[ -e "$src" ]] || { warn "missing $src — skipping"; return; }
  mkdir -p "$(dirname "$dst")"
  if [[ -L "$dst" ]] && [[ "$(readlink "$dst")" == "$src" ]]; then
    ok "$1 already linked"
    return
  fi
  if [[ -e "$dst" || -L "$dst" ]]; then
    mkdir -p "$BACKUP_DIR/$(dirname "$1")"
    mv "$dst" "$BACKUP_DIR/$1"
    info "backed up existing $1 → $BACKUP_DIR/$1"
  fi
  ln -s "$src" "$dst"
  ok "linked $1"
}
link "ghostty/config"
link "starship.toml"
link "macchina/macchina.toml"
link "macchina/themes/Nord.toml"
link "spotify-player/app.toml"
link "spotify-player/theme.toml"

# ─── 7. ~/.zshrc append ───────────────────────────────────────
step "~/.zshrc"
ZSHRC="$HOME/.zshrc"
touch "$ZSHRC"
if grep -qF "$MARKER" "$ZSHRC"; then
  ok ".zshrc block already present"
else
  printf "\n" >> "$ZSHRC"
  cat "$DOTFILES_DIR/shell/zshrc.append" >> "$ZSHRC"
  ok "appended dotfiles block to .zshrc"
fi

# ─── 8. Atuin history import ──────────────────────────────────
step "Atuin"
if command -v atuin >/dev/null && [[ ! -f "$HOME/.local/share/atuin/.imported" ]]; then
  info "importing existing zsh history into atuin…"
  atuin import auto || true
  mkdir -p "$HOME/.local/share/atuin"
  touch "$HOME/.local/share/atuin/.imported"
fi
ok "atuin ready (run \`atuin register\` to enable cloud sync — optional)"

# ─── 9. Git delta ──────────────────────────────────────────────
step "Git delta"
git config --global core.pager delta
git config --global interactive.diffFilter "delta --color-only"
git config --global delta.navigate true
git config --global delta.side-by-side true
git config --global delta.line-numbers true
git config --global delta.syntax-theme Nord
git config --global delta.hyperlinks true
git config --global merge.conflictstyle diff3
ok "git delta configured (Nord syntax theme)"

# ─── Done ─────────────────────────────────────────────────────
echo ""
bold "✓ Install complete"
echo ""
echo "Backup of any pre-existing configs: ${BACKUP_DIR}"
echo ""
bold "Next steps:"
echo "  1. Quit & relaunch Ghostty.app and cmux to load new config/font"
echo "  2. (For Cmd+\` quick terminal) System Settings → Privacy & Security → Accessibility → toggle on Ghostty"
echo "  3. (Optional) atuin register   — to enable cloud history sync"
echo "  4. (Optional) sp                — first launch opens Spotify OAuth"
echo "  5. Open a fresh shell — try: sys, ll, ccb"
echo ""
