# dotfiles

One-command macOS setup: terminal rig, editor, notes, dev tools — everything to get a fresh Mac ready.

```
Ghostty (Synthwave) + cmux + Starship + Geist Mono Nerd Font + Raycast
zsh-autosuggestions · zsh-syntax-highlighting · fzf · zoxide · atuin · mise
eza · bat · ripgrep · fd · git-delta · dust · btop · lazygit · yazi
Neovim (neovim-config) · Obsidian (obsidian-vault) · macchina · spotify_player · ccusage
```

## Install (fresh Mac → done in one command)

```bash
git clone https://github.com/Jarviss77/dotfiles ~/Developer/dotfiles
bash ~/Developer/dotfiles/install.sh
```

Or one-liner:

```bash
curl -fsSL https://raw.githubusercontent.com/Jarviss77/dotfiles/main/install.sh | bash
```

The script is **idempotent** — re-run anytime to pick up new config. Existing files in `~/.config/` are backed up to `~/.dotfiles-backup-<timestamp>/` before being symlinked.

## Make it yours

All personalization lives in one file: **`dotfiles.conf`** (git identity + which repos to clone). It ships with the owner's values, so the owner runs the install with **zero edits**. To use these dotfiles yourself:

1. Fork/clone this repo.
2. Set your details — either edit `dotfiles.conf`, or (cleaner, survives `git pull`) create **`dotfiles.conf.local`** with only what you want to override:
   ```bash
   cat > dotfiles.conf.local <<'EOF'
   GITHUB_USER="your-username"
   GIT_NAME="Your Name"
   GIT_EMAIL="you@example.com"
   EOF
   ```
   Repo URLs default to `https://github.com/$GITHUB_USER/{neovim-config,obsidian-vault}.git` — override `NVIM_REPO` / `VAULT_REPO` in that file only if your repo names differ.
3. Run `bash install.sh`. Everything gets wired up with *your* credentials.

> `dotfiles.conf.local` is gitignored, so your overrides never get committed. Private repos still need your own git auth (SSH key or token).

## What it does

| Step | Action |
|------|--------|
| 1 | Installs Homebrew if missing |
| 2 | Applies `Brewfile` — CLI tools, fonts, apps (Ghostty, cmux, Raycast, Obsidian, Docker Desktop, …) |
| 2b | Starts brew services (postgresql@16, redis) on boot |
| 3 | Installs Rust + `cargo install spotify_player` |
| 3b | Installs language runtimes via **mise** (node, python, go, rust) |
| 4 | `npm i -g ccusage` (Node via mise) |
| 5 | Installs `oh-my-zsh` if missing |
| 6 | Symlinks `config/*` into `~/.config/` (ghostty, cmux, starship, macchina, spotify-player) |
| 7 | Appends a managed block to `~/.zshrc` (plugin init + aliases) |
| 8 | Imports zsh history into atuin |
| 9 | Configures git-delta globally |
| 10 | Sets git identity (if unset) |
| 10b | Global git settings, aliases + global gitignore |
| 11 | Clones **[neovim-config](https://github.com/Jarviss77/neovim-config)** → `~/.config/nvim` |
| 12 | Clones **[obsidian-vault](https://github.com/Jarviss77/obsidian-vault)** → `~/Documents/obsidian-vault` |
| 13 | Sets the desktop wallpaper from `wallpaper/wallpaper.jpg` |
| 14 | Applies macOS system defaults (`macos.sh`) + `~/.hushlogin` |

Run **`bash doctor.sh`** anytime to verify everything landed (brew, mise runtimes, tools, configs, fonts, nvim plugins, docker).

## After install (manual — can't be automated)

1. **Relaunch Ghostty.app & cmux** to load the new config/font.
2. **Grant Accessibility** to Ghostty (System Settings → Privacy & Security → Accessibility) — needed for the `Cmd+\`` quick-terminal hotkey.
3. **Open the Obsidian vault**: Obsidian.app → Open folder as vault → `~/Documents/obsidian-vault`.
4. **Launch `nvim` once** so lazy.nvim installs plugins.
5. **Start Docker Desktop once** so the daemon is running (needed for `docker`/`keploy`).
6. **Log out / restart** so all macOS defaults take full effect.
7. **Restore secrets** (not in this repo): SSH/GPG keys, `gcloud auth login`, app logins, Spotify OAuth (`sp`), atuin cloud (`atuin register`).
8. **Verify:** `bash doctor.sh`

> Language runtimes (node/python/go/rust) are now installed automatically via mise — no manual step.

## Brewfile

- **`Brewfile`** — curated daily-drivers (installed by `install.sh`).
- **`Brewfile.full`** — full snapshot of everything that was ever installed. Reference only; cherry-pick a niche tool with `brew bundle --file=Brewfile.full` or copy individual lines.

## Aliases

| Alias | Command |
|-------|---------|
| `ls` / `ll` / `lt` | eza variants |
| `cat` | bat |
| `cd` | zoxide (`z`) |
| `grep` `find` `du` `top` | rg, fd, dust, btop |
| `sys` / `fetch` | macchina |
| `sp` / `spd` | spotify_player (TUI / daemon) |
| `cc` `ccd` `ccb` `ccr` `ccw` | ccusage variants |
| `lg` | lazygit (git TUI) |
| `y` | yazi (file manager — `cd`s shell to wherever you exited) |

## Layout

```
dotfiles/
├── install.sh              # entry point
├── dotfiles.conf           # personalization (identity, repos, wallpaper)
├── macos.sh                # macOS system defaults (+ ~/.hushlogin)
├── doctor.sh               # post-install health check
├── Brewfile                # curated daily-drivers
├── Brewfile.full           # full snapshot (reference)
├── git/gitignore_global    # global git excludes
├── config/
│   ├── ghostty/config      # Synthwave theme, quick-terminal, GeistMono
│   ├── cmux/cmux.json      # cmux settings (JSONC template)
│   ├── starship.toml       # Nord prompt
│   ├── macchina/macchina.toml + themes/Nord.toml
│   └── spotify-player/app.toml + theme.toml
├── shell/
│   └── zshrc.append        # plugin init + aliases (appended to ~/.zshrc)
└── wallpaper/
    └── wallpaper.jpg       # desktop wallpaper set during install
```

Neovim and the Obsidian vault live in their **own repos** (cloned by `install.sh`), so you push changes to them independently.

## Editing

Edit files inside `config/` — they're symlinked into `~/.config/`, so changes are live. Commit and push to keep machines in sync.

To re-apply the `~/.zshrc` block after editing `shell/zshrc.append`:

```bash
sed -i '' '/# ─── dotfiles ─/,$d' ~/.zshrc
bash ~/Developer/dotfiles/install.sh
```

## License

MIT
