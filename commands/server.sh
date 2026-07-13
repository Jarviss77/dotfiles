#!/usr/bin/env bash
# jv server — run the SSD media/file server (Nextcloud + Jellyfin in Docker).
#   setup  → one-time provision (server/setup.sh)
#   up     → start containers (boots Docker Desktop if needed)
#   down   → stop containers
#   status → SSD / docker / funnel health at a glance
#   logs   → follow container logs (optionally one service)
set -euo pipefail
: "${DOTFILES_DIR:=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$DOTFILES_DIR/lib/common.sh"

SERVER_DIR="$DOTFILES_DIR/server"
ENV_FILE="$SERVER_DIR/.env"
COMPOSE=(docker compose -f "$SERVER_DIR/docker-compose.yml")

TS="tailscale"
command -v tailscale >/dev/null 2>&1 || TS="/Applications/Tailscale.app/Contents/MacOS/Tailscale"

env_get() { grep -E "^$1=" "$ENV_FILE" 2>/dev/null | head -1 | cut -d= -f2- || true; }

ssd_path() { local p; p="$(env_get SSD_PATH)"; echo "${p:-/Volumes/T7 Shield}"; }

ensure_env() { [[ -f "$ENV_FILE" ]] || fail "no server/.env — run \`jv server setup\` first"; }

ensure_ssd() {
  [[ -d "$(ssd_path)" ]] || fail "SSD not mounted at $(ssd_path) — plug in the T7 Shield"
}

ensure_docker() {
  docker info >/dev/null 2>&1 && return 0
  info "starting Docker Desktop…"
  open -a Docker 2>/dev/null || open -a "Docker Desktop" 2>/dev/null || fail "Docker Desktop not installed"
  for _ in $(seq 1 45); do docker info >/dev/null 2>&1 && return 0; sleep 2; done
  fail "docker daemon didn't come up — open Docker Desktop and retry"
}

print_urls() {
  local dns; dns="$(env_get TS_DNS_NAME)"
  [[ -n "$dns" ]] || return 0
  info "Nextcloud (files, public):   https://$dns"
  info "Jellyfin  (media, tailnet):  http://${dns%%.*}:8096"
}

sub="${1:-status}"; shift 2>/dev/null || true

case "$sub" in
  setup)
    exec bash "$SERVER_DIR/setup.sh" "$@" ;;

  up)
    ensure_env; ensure_ssd; ensure_docker
    step "Starting server"
    "${COMPOSE[@]}" up -d
    ok "containers up"
    print_urls ;;

  down)
    ensure_env
    step "Stopping server"
    "${COMPOSE[@]}" down
    ok "containers stopped (they will NOT auto-restart until \`jv server up\`)" ;;

  status)
    step "SSD"
    if [[ -d "$(ssd_path)" ]]; then ok "mounted: $(ssd_path)"; else warn "NOT mounted: $(ssd_path)"; fi

    step "Containers"
    if docker info >/dev/null 2>&1; then
      "${COMPOSE[@]}" ps --format 'table {{.Name}}\t{{.Status}}' 2>/dev/null || warn "compose ps failed"
    else
      warn "docker daemon not running — jv server up"
    fi

    step "Tailscale"
    if "$TS" status >/dev/null 2>&1; then
      ok "connected"
      "$TS" serve status 2>/dev/null | sed 's/^/    /' || true
    else
      warn "not connected — open Tailscale.app"
    fi

    step "URLs"
    print_urls ;;

  logs)
    ensure_env
    exec "${COMPOSE[@]}" logs -f --tail=100 "$@" ;;

  *)
    printf "jv server: unknown subcommand '%s'\n\n" "$sub" >&2
    echo "usage: jv server <setup|up|down|status|logs [service]>" >&2
    exit 1 ;;
esac
