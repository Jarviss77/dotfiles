#!/usr/bin/env bash
# claude.sh — back up / restore Claude Code customizations (skills + settings).
# Only touches ~/.claude/skills and ~/.claude/settings.json — never auth,
# history, sessions, or caches. Requires $DOTFILES_DIR and common.sh sourced.

CLAUDE_SRC="$DOTFILES_DIR/claude"
CLAUDE_DST="$HOME/.claude"

# repo → machine (used by `jv setup`)
restore_claude() {
  mkdir -p "$CLAUDE_DST"
  if [[ -f "$CLAUDE_SRC/settings.json" ]]; then
    [[ -f "$CLAUDE_DST/settings.json" ]] && cp "$CLAUDE_DST/settings.json" "$CLAUDE_DST/settings.json.bak" 2>/dev/null || true
    cp "$CLAUDE_SRC/settings.json" "$CLAUDE_DST/settings.json"
    ok "restored ~/.claude/settings.json"
  fi
  if [[ -d "$CLAUDE_SRC/skills" ]]; then
    mkdir -p "$CLAUDE_DST/skills"
    rsync -a "$CLAUDE_SRC/skills/" "$CLAUDE_DST/skills/"
    ok "restored $(find "$CLAUDE_SRC/skills" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ') Claude skills"
  fi
  info "plugins: settings.json declares your marketplaces + enabled plugins;"
  info "  Claude installs them on next launch (fallback: /plugin install ecc@ecc)"
}

# machine → repo (used by `jv backup`)
backup_claude() {
  mkdir -p "$CLAUDE_SRC/skills"
  [[ -f "$CLAUDE_DST/settings.json" ]] && cp "$CLAUDE_DST/settings.json" "$CLAUDE_SRC/settings.json"
  [[ -d "$CLAUDE_DST/skills" ]] && rsync -a --delete "$CLAUDE_DST/skills/" "$CLAUDE_SRC/skills/"
  ok "snapshotted Claude skills + settings into repo"
}
