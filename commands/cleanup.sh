#!/usr/bin/env bash
# jv cleanup — free disk space from caches/logs/dev junk.
# Preview by default → interactive [y/N] → delete. -y skips prompt, --trash uses Trash.
set -euo pipefail
: "${DOTFILES_DIR:=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$DOTFILES_DIR/lib/common.sh"

ASSUME_YES=0; USE_TRASH=0
for a in "$@"; do
  case "$a" in
    -y|--yes)  ASSUME_YES=1 ;;
    --trash)   USE_TRASH=1 ;;
    -h|--help) echo "usage: jv cleanup [-y|--yes] [--trash]"; exit 0 ;;
    *) fail "unknown option: $a" ;;
  esac
done
export ASSUME_YES

# ── Curated cache directories (label :: path). Contents are removed. ──
DIRS=(
  "Xcode DerivedData::$HOME/Library/Developer/Xcode/DerivedData"
  "Xcode iOS DeviceSupport::$HOME/Library/Developer/Xcode/iOS DeviceSupport"
  "pip cache::$HOME/Library/Caches/pip"
  "npm cache::$HOME/.npm/_cacache"
  "Yarn cache::$HOME/Library/Caches/Yarn"
  "CocoaPods cache::$HOME/Library/Caches/CocoaPods"
  "cargo registry cache::$HOME/.cargo/registry/cache"
  "App logs::$HOME/Library/Logs"
)

# ~/Library/Caches is swept per-subdir, skipping a few risky ones.
CACHE_ROOT="$HOME/Library/Caches"
CACHE_SKIP=( "com.apple.Safari" "CloudKit" "com.apple.containermanagerd" "com.apple.homed" )

# Tool caches cleaned via their own commands (label :: command).
TOOLS=(
  "Homebrew::brew cleanup -s"
  "Go build cache::go clean -cache"
  "pnpm store::pnpm store prune"
)

remove_path() {
  if [[ $USE_TRASH -eq 1 ]]; then
    command -v trash >/dev/null && trash "$1" 2>/dev/null || mv "$1" "$HOME/.Trash/" 2>/dev/null || true
  else
    rm -rf "$1" 2>/dev/null || true
  fi
}

skip_cache() { local n; for n in "${CACHE_SKIP[@]}"; do [[ "$1" == "$n" ]] && return 0; done; return 1; }

# ── Scan / preview ──
step "Scanning (nothing deleted yet)"
total_kb=0

for entry in "${DIRS[@]}"; do
  label="${entry%%::*}"; path="${entry##*::}"
  [[ -d "$path" ]] || continue
  kb=$(du_kb "$path"); (( kb == 0 )) && continue
  total_kb=$(( total_kb + kb ))
  printf "  %-28s %8s\n" "$label" "$(human_size "$kb")"
done

# ~/Library/Caches (curated)
if [[ -d "$CACHE_ROOT" ]]; then
  cache_kb=0
  while IFS= read -r -d '' sub; do
    base="$(basename "$sub")"
    skip_cache "$base" && continue
    cache_kb=$(( cache_kb + $(du_kb "$sub") ))
  done < <(find "$CACHE_ROOT" -mindepth 1 -maxdepth 1 -print0 2>/dev/null)
  if (( cache_kb > 0 )); then
    total_kb=$(( total_kb + cache_kb ))
    printf "  %-28s %8s\n" "~/Library/Caches (curated)" "$(human_size "$cache_kb")"
  fi
fi

echo
info "Tool caches (cleaned via their own commands):"
for entry in "${TOOLS[@]}"; do
  label="${entry%%::*}"; c="${entry##*::}"
  command -v "${c%% *}" >/dev/null 2>&1 && printf "    • %s\n" "$label"
done

echo
bold "  Reclaimable from caches: ~$(human_size "$total_kb")"
echo

# ── Confirm ──
confirm "Proceed with cleanup?" || { info "Aborted — nothing deleted."; exit 0; }

# ── Execute ──
step "Cleaning"
for entry in "${DIRS[@]}"; do
  label="${entry%%::*}"; path="${entry##*::}"
  [[ -d "$path" ]] || continue
  find "$path" -mindepth 1 -maxdepth 1 -print0 2>/dev/null | while IFS= read -r -d '' item; do remove_path "$item"; done
  ok "cleared $label"
done

if [[ -d "$CACHE_ROOT" ]]; then
  while IFS= read -r -d '' sub; do
    base="$(basename "$sub")"; skip_cache "$base" && continue
    remove_path "$sub"
  done < <(find "$CACHE_ROOT" -mindepth 1 -maxdepth 1 -print0 2>/dev/null)
  ok "cleared ~/Library/Caches (curated)"
fi

for entry in "${TOOLS[@]}"; do
  label="${entry%%::*}"; c="${entry##*::}"
  command -v "${c%% *}" >/dev/null 2>&1 || continue
  eval "$c" >/dev/null 2>&1 && ok "ran: $label" || warn "failed: $label"
done

# ── Optional extras (separate confirms) ──
if [[ -d "$HOME/.Trash" ]] && [[ -n "$(ls -A "$HOME/.Trash" 2>/dev/null)" ]]; then
  echo; if confirm "Empty the Trash ($(human_size "$(du_kb "$HOME/.Trash")"))?"; then
    rm -rf "$HOME/.Trash/"* "$HOME/.Trash/".* 2>/dev/null || true
    ok "Trash emptied"
  fi
fi

if command -v docker >/dev/null && docker info >/dev/null 2>&1; then
  echo; if confirm "Run 'docker system prune' (removes unused containers/images/volumes)?"; then
    docker system prune -f >/dev/null 2>&1 && ok "docker pruned"
  fi
fi

echo
if [[ $USE_TRASH -eq 1 ]]; then
  bold "  Done — items moved to Trash (empty it to reclaim space)."
else
  bold "  Done — ~$(human_size "$total_kb") of cache freed."
fi
