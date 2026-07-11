#!/usr/bin/env bash
# jv edit — open the dotfiles repo in your editor.
set -euo pipefail
: "${DOTFILES_DIR:=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$DOTFILES_DIR/lib/common.sh"

editor="${EDITOR:-nvim}"
command -v "$editor" >/dev/null 2>&1 || editor="vi"
info "opening $DOTFILES_DIR in $editor"
exec "$editor" "$DOTFILES_DIR"
