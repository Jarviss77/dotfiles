#!/usr/bin/env bash
# links.sh — symlink helpers. Sourced by setup + update.
# Requires: $DOTFILES_DIR and lib/common.sh already sourced.

: "${BACKUP_DIR:=$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)}"

# link <relpath under config/>  →  ~/.config/<relpath>
link() {
  local src="$DOTFILES_DIR/config/$1"
  local dst="$HOME/.config/$1"
  [[ -e "$src" ]] || { warn "missing $src — skipping"; return; }
  mkdir -p "$(dirname "$dst")"
  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    ok "$1 already linked"; return
  fi
  if [[ -e "$dst" || -L "$dst" ]]; then
    mkdir -p "$BACKUP_DIR/$(dirname "$1")"
    mv "$dst" "$BACKUP_DIR/$1"
    info "backed up existing $1 → $BACKUP_DIR/$1"
  fi
  ln -s "$src" "$dst"
  ok "linked $1"
}

# The set of config files managed under config/ (relative to config/ and ~/.config).
CONFIG_LINKS=(
  "ghostty/config"
  "cmux/cmux.json"
  "starship.toml"
  "macchina/macchina.toml"
  "macchina/themes/Nord.toml"
  "spotify-player/app.toml"
  "spotify-player/theme.toml"
)

# Symlink all tracked config/* files into ~/.config
link_configs() {
  mkdir -p "$HOME/.config"
  local f; for f in "${CONFIG_LINKS[@]}"; do link "$f"; done
}

# Put the `jv` command on PATH via ~/.local/bin
link_jv() {
  mkdir -p "$HOME/.local/bin"
  ln -sf "$DOTFILES_DIR/bin/jv" "$HOME/.local/bin/jv"
  ok "jv linked → ~/.local/bin/jv"
}
