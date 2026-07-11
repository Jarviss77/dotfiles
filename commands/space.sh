#!/usr/bin/env bash
# jv space — where is my disk going?
set -euo pipefail
: "${DOTFILES_DIR:=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$DOTFILES_DIR/lib/common.sh"

step "Disk usage"
df -h / | awk 'NR==1 || /\/$/'

step "Largest items in ~ (top 15)"
if command -v dust >/dev/null; then
  dust -d 1 -n 15 "$HOME" 2>/dev/null
else
  du -sh "$HOME"/* 2>/dev/null | sort -hr | head -15
fi

step "Biggest dev/cache hotspots"
for p in \
  "$HOME/Library/Caches" \
  "$HOME/Library/Developer/Xcode/DerivedData" \
  "$HOME/Library/Developer/Xcode/iOS DeviceSupport" \
  "$HOME/.npm/_cacache" \
  "$HOME/.cargo" \
  "$HOME/Library/Containers/com.docker.docker" ; do
  [[ -e "$p" ]] && printf "  %-52s %8s\n" "${p/#$HOME/~}" "$(du -sh "$p" 2>/dev/null | cut -f1)"
done

echo
info "Run 'jv cleanup' to reclaim cache space."
