#!/usr/bin/env bash
# macos.sh — sensible macOS system defaults. Idempotent; safe to re-run.
# Run standalone with:  bash macos.sh   (install.sh runs it for you)
set -euo pipefail

echo "Applying macOS defaults…"

# ─── Keyboard ─────────────────────────────────────────────────
# Fast key repeat + enable key repeat in editors (disable press-and-hold accents)
defaults write NSGlobalDomain KeyRepeat -int 2
defaults write NSGlobalDomain InitialKeyRepeat -int 15
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false

# ─── Text (annoying while coding) ─────────────────────────────
defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticCapitalizationEnabled -bool false
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false

# ─── Finder ───────────────────────────────────────────────────
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder AppleShowAllFiles -bool true          # show hidden files
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder _FXShowPosixPathInTitle -bool true
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"   # list view
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"   # search current folder
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false

# ─── Screenshots → PNG in ~/Pictures/Screenshots ──────────────
mkdir -p "$HOME/Pictures/Screenshots"
defaults write com.apple.screencapture location -string "$HOME/Pictures/Screenshots"
defaults write com.apple.screencapture type -string "png"
defaults write com.apple.screencapture disable-shadow -bool true

# ─── Dock ─────────────────────────────────────────────────────
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock tilesize -int 44
defaults write com.apple.dock show-recents -bool false
defaults write com.apple.dock mru-spaces -bool false                  # don't reorder spaces

# ─── Trackpad: tap to click ───────────────────────────────────
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1

# ─── Misc ─────────────────────────────────────────────────────
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true   # expanded save panel
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint -bool true      # expanded print panel
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true  # no .DS_Store on network
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true      # no .DS_Store on USB

# ─── Clean terminal login ─────────────────────────────────────
touch "$HOME/.hushlogin"   # suppress the "Last login: …" banner in new shells

# ─── Apply ────────────────────────────────────────────────────
killall Finder Dock SystemUIServer 2>/dev/null || true
echo "✓ macOS defaults applied (a few changes take effect after logout/restart)."
