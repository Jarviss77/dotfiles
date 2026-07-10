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

# ─── Personalization ──────────────────────────────────────────
# Built-in defaults (repo owner). Overridden by dotfiles.conf, then
# dotfiles.conf.local — so the owner runs with zero edits, others just
# edit dotfiles.conf (or drop a gitignored dotfiles.conf.local).
GITHUB_USER="Jarviss77"
GIT_NAME="Jarviss77"
GIT_EMAIL="gupta.shubham2404@gmail.com"
NVIM_REPO=""
VAULT_REPO=""
VAULT_DIR="$HOME/Documents/obsidian-vault"
WALLPAPER_FILE="$DOTFILES_DIR/wallpaper/wallpaper.jpg"
[[ -f "$DOTFILES_DIR/dotfiles.conf" ]]       && source "$DOTFILES_DIR/dotfiles.conf"
[[ -f "$DOTFILES_DIR/dotfiles.conf.local" ]] && source "$DOTFILES_DIR/dotfiles.conf.local"
# Derive repo URLs from GITHUB_USER if not set explicitly.
NVIM_REPO="${NVIM_REPO:-https://github.com/${GITHUB_USER}/neovim-config.git}"
VAULT_REPO="${VAULT_REPO:-https://github.com/${GITHUB_USER}/obsidian-vault.git}"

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

# ─── 2b. Homebrew services (autostart DBs on boot) ────────────
step "Homebrew services"
for svc in postgresql@16 redis; do
  if brew list "$svc" >/dev/null 2>&1; then
    brew services start "$svc" >/dev/null 2>&1 && ok "started $svc" || warn "couldn't start $svc"
  fi
done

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

# ─── 3b. Language runtimes (mise) ─────────────────────────────
step "Language runtimes (mise)"
if command -v mise >/dev/null; then
  eval "$(mise activate bash)" 2>/dev/null || true
  mise use -g node@lts python@latest go@latest rust@stable
  info "installing runtimes (can take a few minutes)…"
  mise install
  ok "runtimes ready: node, python, go, rust"
else
  warn "mise not found — skipping runtime install"
fi

# ─── 4. Node + ccusage ────────────────────────────────────────
step "Node + ccusage"
command -v mise >/dev/null && eval "$(mise activate bash)" 2>/dev/null || true
if ! command -v node >/dev/null; then
  warn "node not found — check mise: run \`mise install node@lts\`, then re-run."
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
link "cmux/cmux.json"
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

# ─── 10. Git identity ─────────────────────────────────────────
step "Git identity"
[[ -z "$(git config --global user.name  || true)" ]] && git config --global user.name  "$GIT_NAME"
[[ -z "$(git config --global user.email || true)" ]] && git config --global user.email "$GIT_EMAIL"
ok "git identity: $(git config --global user.name) <$(git config --global user.email)>"

# ─── 10b. Git settings + global gitignore ─────────────────────
step "Git settings"
git config --global init.defaultBranch main
git config --global push.autoSetupRemote true
git config --global pull.rebase false
git config --global fetch.prune true
git config --global core.editor "nvim"
git config --global credential.helper osxkeychain
git config --global core.excludesfile "$DOTFILES_DIR/git/gitignore_global"
git config --global alias.s  "status -sb"
git config --global alias.lg "log --oneline --graph --decorate -20"
git config --global alias.co "checkout"
git config --global alias.cm "commit -m"
git config --global alias.aa "add -A"
ok "git settings + global gitignore configured"

# ─── 11. Neovim config ────────────────────────────────────────
step "Neovim config"
NVIM_DIR="$HOME/.config/nvim"
if [[ -d "$NVIM_DIR/.git" ]]; then
  ok "nvim config already present ($(git -C "$NVIM_DIR" remote get-url origin 2>/dev/null))"
elif [[ -e "$NVIM_DIR" ]]; then
  warn "$NVIM_DIR exists but isn't a git repo — skipping clone (move it aside to re-clone)"
else
  info "cloning $NVIM_REPO…"
  git clone "$NVIM_REPO" "$NVIM_DIR"
  ok "nvim config cloned (plugins install on first launch via lazy.nvim)"
fi

# ─── 12. Obsidian vault ───────────────────────────────────────
step "Obsidian vault"
if [[ -d "$VAULT_DIR/.git" ]]; then
  ok "obsidian vault already present"
elif [[ -e "$VAULT_DIR" ]]; then
  warn "$VAULT_DIR exists but isn't a git repo — skipping clone"
else
  info "cloning $VAULT_REPO…"
  mkdir -p "$(dirname "$VAULT_DIR")"
  git clone "$VAULT_REPO" "$VAULT_DIR"
  ok "obsidian vault cloned → $VAULT_DIR (open it in Obsidian.app)"
fi

# ─── 13. Wallpaper ────────────────────────────────────────────
step "Wallpaper"
if [[ -f "$WALLPAPER_FILE" ]]; then
  if osascript -e "tell application \"System Events\" to set picture of every desktop to \"$WALLPAPER_FILE\"" >/dev/null 2>&1; then
    ok "wallpaper set → $WALLPAPER_FILE"
  else
    warn "couldn't set wallpaper automatically (macOS may block it) — set manually:"
    warn "  System Settings → Wallpaper → Add Photo → $WALLPAPER_FILE"
  fi
else
  warn "wallpaper not found: $WALLPAPER_FILE"
fi

# ─── 14. macOS system defaults ────────────────────────────────
step "macOS defaults"
if [[ -f "$DOTFILES_DIR/macos.sh" ]]; then
  bash "$DOTFILES_DIR/macos.sh" && ok "macOS defaults applied"
else
  warn "macos.sh not found — skipping"
fi

# ─── Done ─────────────────────────────────────────────────────
echo ""
bold "✓ Install complete"
echo ""
echo "Backup of any pre-existing configs: ${BACKUP_DIR}"
echo ""
bold "Next steps:"
echo "  1. Quit & relaunch Ghostty.app and cmux to load new config/font"
echo "  2. (For Cmd+\` quick terminal) System Settings → Privacy & Security → Accessibility → toggle on Ghostty"
echo "  3. Open Obsidian.app → open vault at ~/Documents/obsidian-vault"
echo "  4. Launch nvim once to let lazy.nvim install plugins"
echo "  5. Start Docker Desktop once so the daemon runs (for docker/keploy)"
echo "  6. Log out / restart so all macOS defaults take effect"
echo "  7. (Optional) atuin register   — enable cloud history sync"
echo "  8. (Optional) sp                — first launch opens Spotify OAuth"
echo "  9. Restore secrets manually: SSH/GPG keys, app logins (gcloud auth login, etc.)"
echo ""
echo "  Verify everything landed:  bash $DOTFILES_DIR/doctor.sh"
echo "  Open a fresh shell — try: sys, ll, lg, y, ccb"
echo ""
