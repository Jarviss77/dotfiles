# Brewfile — curated daily-drivers. Install with `brew bundle --file=Brewfile`.
# A full snapshot of everything that was installed lives in Brewfile.full
# (reference only — cherry-pick from it if you need a niche tool back).

# ─── Taps ─────────────────────────────────────────────────────
tap "manaflow-ai/cmux"

# ─── Core CLI ─────────────────────────────────────────────────
brew "starship"          # prompt
brew "zsh-autosuggestions"
brew "zsh-syntax-highlighting"
brew "fzf"               # fuzzy finder (Ctrl+R / Ctrl+T)
brew "zoxide"            # smart `cd` → `z`
brew "atuin"             # better shell history TUI
brew "watch"             # used by `ccw` alias for live ccusage

# ─── Modern CLI replacements ──────────────────────────────────
brew "eza"               # ls
brew "bat"               # cat with syntax highlighting
brew "ripgrep"           # grep
brew "fd"                # find
brew "git-delta"         # git diff pager
brew "dust"              # du
brew "btop"              # top

# ─── System info ──────────────────────────────────────────────
brew "macchina"          # cleaner neofetch

# ─── Power TUIs ───────────────────────────────────────────────
brew "lazygit"           # git TUI
brew "yazi"              # file manager TUI with image previews
brew "mise"              # universal runtime manager (Node/Python/Go/Rust/…)

# ─── Editor + dev ─────────────────────────────────────────────
brew "neovim"            # editor (config cloned from neovim-config in install.sh)
brew "lua-language-server"  # nvim Lua LSP
brew "stylua"            # nvim Lua formatter
brew "git"
brew "git-lfs"

# ─── Databases ────────────────────────────────────────────────
brew "postgresql@16"
brew "redis"
brew "mongosh"           # mongo shell

# ─── yazi previews ────────────────────────────────────────────
brew "ffmpeg"            # video thumbs
brew "sevenzip"          # archive previews
brew "poppler"           # PDF previews
brew "resvg"             # SVG previews
brew "imagemagick"       # image fallbacks
brew "jq"                # JSON previews

# ─── Spotify TUI build deps ───────────────────────────────────
brew "libsixel"          # required for spotify_player image rendering
# spotify_player itself is installed via cargo in install.sh (step 3)

# ─── Apps (casks) ─────────────────────────────────────────────
cask "ghostty"           # terminal
cask "cmux"              # from manaflow-ai/cmux tap
cask "raycast"           # Spotlight replacement
cask "docker-desktop"    # container daemon + CLI (needed for `docker run`, keploy)
cask "tailscale-app"     # tailnet + Funnel (jv server: Nextcloud/Jellyfin access)
cask "obsidian"          # notes (vault cloned in install.sh)
cask "google-cloud-sdk"  # gcloud CLI
cask "mongodb-compass"   # MongoDB GUI
cask "pgadmin4"          # Postgres GUI

# ─── Coding fonts (free) ──────────────────────────────────────
cask "font-geist-mono"
cask "font-geist-mono-nerd-font"   # used by Ghostty config
cask "font-commit-mono"
cask "font-commit-mono-nerd-font"
cask "font-jetbrains-mono-nerd-font"

# ─── Optional (uncomment if you want them on a fresh machine) ──
# cask "anaconda"        # full Anaconda Python distro (heavy; conflicts w/ mise python)
# cask "temurin"         # Java (Temurin JDK)
# brew "colima"          # lightweight, free Docker daemon (alt to Docker Desktop)
# cask "orbstack"        # fast Docker Desktop alternative
# brew "helm"            # k8s
# brew "minikube"        # local k8s
# brew "kafka"           # + `kcat`
