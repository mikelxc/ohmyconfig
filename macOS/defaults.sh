#!/usr/bin/env bash
# macOS preferences for a new Mac. install.sh never runs this; run it by hand.
set -euo pipefail

# --- What my Mac already uses ---
defaults write NSGlobalDomain AppleInterfaceStyleSwitchesAutomatically -bool true
defaults write NSGlobalDomain AppleKeyboardUIMode -int 2
defaults write NSGlobalDomain com.apple.trackpad.scaling -float 0.875
defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true
defaults write com.apple.AppleMultitouchTrackpad TrackpadThreeFingerDrag -bool true
defaults write com.apple.dock tilesize -int 58
defaults write com.apple.finder FXPreferredViewStyle -string Nlsv
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
# Hot corners: display sleep, screen saver, Quick Note
defaults write com.apple.dock wvous-tr-corner -int 10
defaults write com.apple.dock wvous-bl-corner -int 5
defaults write com.apple.dock wvous-br-corner -int 14

# --- Suggested for terminal work ---
# Holding a key repeats it, quickly
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false
defaults write NSGlobalDomain KeyRepeat -int 2
defaults write NSGlobalDomain InitialKeyRepeat -int 15
# Curly quotes and long dashes break pasted commands
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder _FXSortFoldersFirst -bool true
# Keep Spaces in a fixed order
defaults write com.apple.dock mru-spaces -bool false

killall Dock Finder
echo "Done. Log out and back in for the keyboard settings."
