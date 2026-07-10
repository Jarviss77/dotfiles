#!/usr/bin/env bash
# doctor.sh — verify the dotfiles setup landed. Read-only; just reports ✓/✗.
# Usage:  bash doctor.sh

pass=0; fail=0
ok(){ printf "  \033[32m✓\033[0m %s\n" "$1"; pass=$((pass+1)); }
no(){ printf "  \033[31m✗\033[0m %s\n" "$1"; fail=$((fail+1)); }
sec(){ printf "\n\033[1;35m▸\033[0m \033[1m%s\033[0m\n" "$1"; }
have(){ command -v "$1" >/dev/null 2>&1; }

# Make brew + mise visible to this check
[[ -d /opt/homebrew/bin ]] && eval "$(/opt/homebrew/bin/brew shellenv)" 2>/dev/null || true
have mise && eval "$(mise activate bash)" 2>/dev/null || true

sec "Core"
for c in brew git starship mise nvim; do have "$c" && ok "$c" || no "$c (missing)"; done

sec "CLI tools"
for c in eza bat rg fd fzf zoxide atuin lazygit yazi delta macchina; do
  have "$c" && ok "$c" || no "$c (missing)"
done

sec "Language runtimes (mise)"
for c in node python go rustc; do
  have "$c" && ok "$c ($($c --version 2>/dev/null | head -1))" || no "$c (missing — run: mise install)"
done

sec "Configs"
for f in "$HOME/.config/ghostty/config" "$HOME/.config/starship.toml" "$HOME/.config/nvim/init.lua"; do
  [[ -e "$f" ]] && ok "${f/#$HOME/~}" || no "${f/#$HOME/~} (missing)"
done

sec "Fonts"
ls ~/Library/Fonts /Library/Fonts 2>/dev/null | grep -qi "geist" \
  && ok "Geist Mono Nerd Font" || no "Geist Mono Nerd Font (missing)"

sec "Neovim plugins"
[[ -d "$HOME/.local/share/nvim/lazy" ]] \
  && ok "lazy.nvim plugins present" || no "nvim plugins not installed (launch nvim once)"

sec "Obsidian vault"
[[ -d "$HOME/Documents/obsidian-vault/.git" ]] \
  && ok "vault cloned" || no "vault missing (~/Documents/obsidian-vault)"

sec "Docker"
have docker && ok "docker CLI" || no "docker CLI (missing)"
docker info >/dev/null 2>&1 && ok "docker daemon running" || no "docker daemon not running (start Docker Desktop)"

printf "\n  %d passed, %d failed\n" "$pass" "$fail"
[[ $fail -eq 0 ]] && echo "  🎉 all good" || echo "  ⚠ some checks failed — see above"
