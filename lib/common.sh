#!/usr/bin/env bash
# common.sh — shared output helpers + prompts. Sourced by every command.

bold() { printf "\033[1m%s\033[0m\n" "$*"; }
info() { printf "  \033[36m→\033[0m %s\n" "$*"; }
ok()   { printf "  \033[32m✓\033[0m %s\n" "$*"; }
warn() { printf "  \033[33m!\033[0m %s\n" "$*"; }
fail() { printf "  \033[31m✗\033[0m %s\n" "$*" >&2; exit 1; }
step() { printf "\n\033[1;35m▸\033[0m \033[1m%s\033[0m\n" "$*"; }

# confirm "question" → exit 0 if the user says yes.
# Honors ASSUME_YES=1 (skips the prompt, answers yes).
confirm() {
  [[ "${ASSUME_YES:-0}" == "1" ]] && return 0
  local reply
  printf "  \033[33m?\033[0m %s [y/N] " "$*"
  read -r reply 2>/dev/null </dev/tty || read -r reply 2>/dev/null || reply=""
  [[ "$reply" =~ ^[Yy]$ ]]
}

# human_size <kilobytes> → "1.2G" / "340M" / "12K"
human_size() {
  local kb="${1:-0}"
  if   (( kb >= 1048576 )); then printf "%.1fG" "$(echo "$kb/1048576" | bc -l)"
  elif (( kb >= 1024 ));    then printf "%.0fM" "$(echo "$kb/1024" | bc -l)"
  else printf "%dK" "$kb"; fi
}

# du_kb <path> → size in KB (0 if missing)
du_kb() { [[ -e "$1" ]] && du -sk "$1" 2>/dev/null | cut -f1 || echo 0; }
