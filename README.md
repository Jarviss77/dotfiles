# dotfiles → `jv`

`jv` is a small bash CLI for setting up and maintaining my Mac — one command to rebuild a fresh machine, and everyday commands to keep it clean and current.

```
Ghostty (Synthwave) + cmux + Starship + Geist Mono Nerd Font + Raycast
zsh-autosuggestions · zsh-syntax-highlighting · fzf · zoxide · atuin · mise
eza · bat · ripgrep · fd · git-delta · dust · btop · lazygit · yazi
Neovim (neovim-config) · Obsidian (obsidian-vault) · macchina · spotify_player · ccusage
```

## Install (fresh Mac → done in one command)

```bash
git clone https://github.com/Jarviss77/dotfiles ~/Developer/dotfiles
~/Developer/dotfiles/bin/jv setup
```

`setup` puts `jv` on your `PATH` (via `~/.local/bin`), so after a shell reload you just use `jv` from anywhere.

## Commands

| Command | What it does |
|---|---|
| `jv setup` | Set up the whole machine from this repo (idempotent — safe to re-run) |
| `jv server` | SSD media/file server — Nextcloud (public via Tailscale Funnel) + Jellyfin (tailnet). `setup·up·down·status·logs` → [server/README.md](server/README.md) |
| `jv cleanup` | Free disk space — caches, logs, dev junk. Preview → `[y/N]` → delete. `-y` skips prompt, `--trash` uses Trash |
| `jv update` | `git pull` + `brew upgrade`/`bundle` + `mise upgrade` + re-link configs + nvim sync + ff-pull nvim/obsidian |
| `jv backup` | `brew bundle dump` → `Brewfile.full`, show diff, commit & push |
| `jv doctor` | Health check (brew, mise runtimes, tools, configs, fonts, nvim plugins, docker) |
| `jv space` | Where's my disk going — top dirs via `dust` + cache hotspots |
| `jv edit` | Open this repo in `$EDITOR` (nvim) |
| `jv uninstall` | Remove symlinks + restore latest backup (does *not* uninstall brew packages) |
| `jv help` / `jv version` | Usage / version |

## What `jv setup` does

| Step | Action |
|------|--------|
| 1 | Installs Homebrew if missing |
| 2 | Applies `Brewfile` — CLI tools, fonts, apps (Ghostty, cmux, Raycast, Obsidian, Docker Desktop, …) |
| 2b | Starts brew services (postgresql@16, redis) |
| 3 | Installs Rust + `cargo install spotify_player` |
| 3b | Installs language runtimes via **mise** (node, python, go, rust) |
| 4 | `npm i -g ccusage` |
| 5 | Installs `oh-my-zsh` if missing |
| 6 | Symlinks `config/*` into `~/.config/`, and `bin/jv` → `~/.local/bin/jv` |
| 7 | Appends a managed block to `~/.zshrc` (PATH + plugin init + aliases) |
| 8 | Imports zsh history into atuin |
| 9 | Configures git-delta globally |
| 10 | Sets git identity (if unset) |
| 10b | Global git settings, aliases + global gitignore |
| 11 | Clones **[neovim-config](https://github.com/Jarviss77/neovim-config)** → `~/.config/nvim` |
| 12 | Clones **[obsidian-vault](https://github.com/Jarviss77/obsidian-vault)** → `~/Documents/obsidian-vault` |
| 12b | Installs Claude Code (native CLI, if missing) + restores skills & `settings.json` into `~/.claude` (marketplaces/plugins re-install on next launch) |
| 13 | Sets the desktop wallpaper from `wallpaper/wallpaper.jpg` |
| 14 | Applies macOS system defaults (`lib/macos.sh`) + `~/.hushlogin` |

## Make it yours

All personalization lives in **`dotfiles.conf`** (git identity + which repos to clone). It ships with the owner's values, so the owner runs `setup` with **zero edits**. To use these dotfiles yourself:

1. Fork/clone this repo.
2. Create **`dotfiles.conf.local`** (gitignored) overriding only what you need:
   ```bash
   cat > dotfiles.conf.local <<'EOF'
   GITHUB_USER="your-username"
   GIT_NAME="Your Name"
   GIT_EMAIL="you@example.com"
   EOF
   ```
   Repo URLs default to `https://github.com/$GITHUB_USER/{neovim-config,obsidian-vault}.git`; override `NVIM_REPO`/`VAULT_REPO` only if your repo names differ.
3. Run `bin/jv setup`.

> Private repos still need your own git auth (SSH key or token).

## After setup (manual — can't be automated)

1. **Relaunch Ghostty.app & cmux** to load config/font.
2. **Grant Accessibility** to Ghostty (for the `Cmd+\`` quick-terminal).
3. **Open the Obsidian vault** in Obsidian.app.
4. **Launch `nvim` once** so lazy.nvim installs plugins.
5. **Start Docker Desktop once** so the daemon runs.
6. **Log out / restart** so all macOS defaults take effect.
7. **Restore secrets**: SSH/GPG keys, `gcloud auth login`, app logins.
8. `jv doctor` to verify.

## Brewfile

- **`Brewfile`** — curated daily-drivers (installed by `setup`).
- **`Brewfile.full`** — full snapshot (refreshed by `jv backup`). Reference/cherry-pick only.

## Aliases (from `shell/zshrc.append`)

`ls`/`ll`/`lt` → eza · `cat` → bat · `cd` → zoxide · `grep`/`find`/`du`/`top` → rg/fd/dust/btop · `v`/`vim` → nvim · `sys` → macchina · `sp` → spotify_player · `lg` → lazygit · `y` → yazi · `cc*` → ccusage

## Layout

```
dotfiles/
├── bin/jv                    # dispatcher (symlinked onto PATH)
├── commands/                 # setup · server · cleanup · update · backup · doctor · space · edit · uninstall
├── server/                   # docker-compose (nextcloud+jellyfin) · setup.sh · .env.example · README
├── lib/
│   ├── common.sh             # shared: colors, ok/warn/step, confirm()
│   ├── links.sh              # symlink helpers (link_configs, link_jv)
│   ├── macos.sh              # macOS system defaults (+ ~/.hushlogin)
│   └── claude.sh             # restore/backup Claude skills + settings
├── claude/                   # Claude Code: skills/ + settings.json (restored to ~/.claude)
├── config/                   # ghostty · cmux · starship · macchina · spotify-player
├── shell/zshrc.append        # PATH + plugin init + aliases
├── git/gitignore_global
├── wallpaper/wallpaper.jpg
├── Brewfile   Brewfile.full   dotfiles.conf   README.md
```

Neovim and the Obsidian vault live in their **own repos** (cloned by `setup`), so you push to them independently.

## License

MIT
