# `jv server` — SSD media/file server

The Samsung T7 Shield (exFAT, kept as-is) plugged into the docked MacBook, served two ways:

| App | Who | How they reach it |
|---|---|---|
| **Nextcloud** (files) | friends, any browser | **public URL** via Tailscale **Funnel** — `https://<mac>.<tailnet>.ts.net` |
| **Jellyfin** (media) | me + close friends | **private tailnet** — `http://<mac>:8096` (they install Tailscale, node is shared) |

Everything runs in Docker Compose. App state (databases, metadata) lives in named
Docker volumes on the internal disk — the SSD only holds the files themselves,
so nothing on it is moved or reorganized.

## Commands

```
jv server setup    # one-time provision (tailscale, .env, containers, funnel, pmset)
jv server up       # start (also boots Docker Desktop)
jv server down     # stop
jv server status   # SSD / containers / funnel health
jv server logs     # follow logs (jv server logs nextcloud for one service)
```

## One-time manual configuration (after `jv server setup`)

### Nextcloud (`https://<mac>…ts.net`, admin password in `server/.env`)

1. **Harden admin**: Personal settings → Security → enable **TOTP 2FA**.
2. **Apps**: enable **External storage support** and **Password policy**.
3. **Group**: Admin settings → Users → new group `friends`; create one account
   per friend (they're in `friends`, no admin).
4. **Folders** (Admin settings → External storage), all type *Local*:
   | Name in Nextcloud | Local path | Available to |
   |---|---|---|
   | `Movies` (etc.) | `/mnt/ssd/<folder>` | group `friends` |
   | `Drop` | `/mnt/ssd/Drop` | group `friends` |
   For each read-only folder, untick **Enable sharing** and tick
   **Read only** (in the mount's ⚙ / check-mark menu). Leave `Drop` writable.
5. Sanity-check as a friend account: read-only folders reject uploads, `Drop` accepts them.

### Jellyfin (`http://localhost:8096` on the Mac)

1. First-run wizard → add libraries pointing at `/media/<your folders>`.
2. Users → one account for you, one per close friend (no admin rights).
3. Note: inside Docker on macOS there's no GPU transcoding — heavy transcodes
   are CPU-bound. Prefer direct-play-friendly clients (Jellyfin app / Infuse).

### Friends

- **Files**: send them `https://<mac>…ts.net` + their account. Works in any browser, nothing to install.
- **Media (close friends)**: they install Tailscale; you share this Mac from the
  [admin console](https://login.tailscale.com/admin/machines) (⋯ → Share) and send
  them `http://<mac tailnet IP>:8096` + their Jellyfin login.

### Unattended reboots

- System Settings → Users & Groups → **automatic login** (requires FileVault OFF).
- Docker Desktop → Settings → **Start when you sign in**.
- `setup` already set: pmset never-sleep/lid-ignore/auto-restart, login items,
  `restart: unless-stopped` on containers, and Funnel config persists on its own.
- **Test it**: pull the power cable, plug back in, touch nothing — both URLs must
  come back within a few minutes.

## Accepted risks (decided 2026-07-13)

- **No backup** — single copy on one SSD; a dead/corrupted drive is total loss.
  exFAT has no journaling: never yank the cable while containers are up
  (`jv server down` first). *Revisit this first.*
- **FileVault off** for auto-login — physical access to the laptop = access to the data.
- **Public login page** (Funnel) — mitigated by per-friend accounts, password
  policy, Nextcloud's built-in brute-force throttling, and admin 2FA.
- **Laptop is a fixture** — taking it out takes the server down.

## Upgrades & maintenance

```bash
cd server && docker compose pull && docker compose up -d   # upgrade images
docker compose exec -u www-data nextcloud php occ upgrade  # if nextcloud asks
```

Nextcloud majors must be upgraded sequentially — don't let the image fall years
behind. `.env` never leaves this machine; losing it only loses the admin password
(resettable via `occ user:resetpassword`).
