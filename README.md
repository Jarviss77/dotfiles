# dotfiles

One-command terminal rig for macOS: minimal, dark, Nord-themed.

```
Ghostty  +  cmux  +  Starship  +  Geist Mono Nerd Font  +  Raycast
zsh-autosuggestions · zsh-syntax-highlighting · fzf · zoxide · atuin · mise
eza · bat · ripgrep · fd · git-delta · dust · btop · lazygit · yazi
macchina · spotify_player · ccusage
```

## Install

```bash
git clone https://github.com/<you>/dotfiles ~/Developer/dotfiles
bash ~/Developer/dotfiles/install.sh
```

Or one-liner:

```bash
curl -fsSL https://raw.githubusercontent.com/<you>/dotfiles/main/install.sh | bash
```

The script is idempotent — re-run anytime to pick up new config. Existing files in `~/.config/` are backed up to `~/.dotfiles-backup-<timestamp>/` before being symlinked.

## What it does

| Step | Action |
|------|--------|
| 1 | Installs Homebrew if missing |
| 2 | Applies `Brewfile` — all CLI tools, fonts, Ghostty.app, cmux.app |
| 3 | Installs Rust + `cargo install spotify_player` |
| 4 | `npm i -g ccusage` (Node required separately) |
| 5 | Installs `oh-my-zsh` if missing |
| 6 | Symlinks `config/*` into `~/.config/` |
| 7 | Appends a managed block to `~/.zshrc` (plugin sourcing + aliases) |
| 8 | Imports zsh history into atuin |
| 9 | Configures git delta globally |

## After install

1. **Quit & relaunch Ghostty.app and cmux** to load the new config and font.
2. **Grant Accessibility permission** to Ghostty (System Settings → Privacy & Security → Accessibility) — required for the `Cmd+\`` quick-terminal global hotkey.
3. **Optional:** `atuin register` to enable cloud-synced shell history.
4. **Optional:** `sp` to launch Spotify TUI — first run opens OAuth (Premium required for streaming).

## Aliases

| Alias | Command |
|-------|---------|
| `ls` / `ll` / `lt` | eza variants |
| `cat` | bat |
| `cd` | zoxide (`z`) |
| `grep` `find` `du` `top` | rg, fd, dust, btop |
| `sys` / `fetch` | macchina |
| `sp` / `spd` | spotify_player (TUI / daemon) |
| `cc` `ccd` `ccb` `ccr` `ccw` | ccusage variants (today/daily/active-block/recent/watch) |
| `lg` | lazygit (git TUI) |
| `y` | yazi (file manager — `cd`s shell to wherever you exited) |

## Layout

```
dotfiles/
├── install.sh              # entry point
├── Brewfile                # everything brew installs
├── config/
│   ├── ghostty/config
│   ├── starship.toml
│   ├── macchina/macchina.toml + themes/Nord.toml
│   └── spotify-player/app.toml + theme.toml
└── shell/
    └── zshrc.append        # plugin init + aliases (appended to ~/.zshrc)
```

## Editing

Edit files inside `config/` — they're symlinked into `~/.config/`, so changes are live. Commit and push to keep machines in sync.

To re-apply the `~/.zshrc` block after editing `shell/zshrc.append`:

```bash
# remove the existing block, then re-run install.sh
sed -i '' '/# ─── dotfiles ─/,$d' ~/.zshrc
bash ~/Developer/dotfiles/install.sh
```

## License

MIT
