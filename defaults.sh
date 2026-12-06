#!/usr/bin/env bash

########################
#
# Inspired by the following:
# - https://wilsonmar.github.io/dotfiles/
# - https://git.herrbischoff.com/awesome-macos-command-line/about/
# - https://github.com/rkalis/dotfiles/blob/master/macos/setup.sh
# - https://github.com/mathiasbynens/dotfiles/blob/master/.macos
# - https://www.shell-tips.com/mac/defaults/
#
########################

set -euo pipefail

usage() {
  echo "Usage: ${0##*/} <hostname>" >&2
  echo "The hostname must be 1-63 letters, digits or hyphens, and must not start or end with a hyphen." >&2
  exit 1
}

# scutil's LocalHostName must be a DNS label, the strictest of the three names
# set below, so validate against that before asking for sudo or changing anything.
hostname_pattern='^[A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?$'
[[ $# -eq 1 && $1 =~ $hostname_pattern ]] || usage
computer_name=$1

# Ask for the administrator password upfront
sudo -v

# Keep-alive: update the existing sudo timestamp until this script has finished
while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &

##### General UI/UX

# Enable Firewall
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setglobalstate on

# Set computer name (as done via System Preferences → Sharing)
sudo scutil --set ComputerName "$computer_name"
sudo scutil --set HostName "$computer_name"
sudo scutil --set LocalHostName "$computer_name"
sudo defaults write /Library/Preferences/SystemConfiguration/com.apple.smb.server NetBIOSName -string "$computer_name"

# Expand save panel by default
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true

# Expand print panel by default
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint -bool true
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint2 -bool true

# Save to disk (not to iCloud) by default
defaults write NSGlobalDomain NSDocumentSaveNewDocumentsToCloud -bool false


##### Trackpad

# Enable tap-to-click on the built-in and Bluetooth trackpads
defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1
defaults write NSGlobalDomain com.apple.mouse.tapBehavior -int 1


##### Keyboard

# Enable keyboard navigation to move focus
defaults write NSGlobalDomain AppleKeyboardUIMode -int 3

# Enable press-and-hold for accented characters
defaults write -g ApplePressAndHoldEnabled -bool true

# Set key repeat rate
defaults write -g KeyRepeat -int 1

##### Screen

# Require the password immediately after sleep or screen saver begins. macOS
# has ignored the old com.apple.screensaver password keys since High Sierra;
# sysadminctl is the supported way. "-password -" makes it prompt, so the password never
# lands in argv or shell history. sysadminctl can exit 0 on failure, so check
# the resulting status explicitly.
echo "Setting the screen lock to immediate. Enter your login password when asked."
sysadminctl -screenLock immediate -password -
screen_lock_status=$(sysadminctl -screenLock status 2>&1)
if [[ $screen_lock_status != *immediate* ]]; then
  echo "Screen lock was not set to immediate: $screen_lock_status" >&2
  exit 1
fi

##### Screenshot

# Screenshot location
test -d "${HOME}/Pictures/screenshots" || mkdir -p "${HOME}/Pictures/screenshots"
defaults write com.apple.screencapture location -string "${HOME}/Pictures/screenshots"

##### Finder

# Show the ~/Library folder
chflags nohidden ~/Library

# Show the /Volumes folder
sudo chflags nohidden /Volumes

# Show Path Bar
defaults write com.apple.finder ShowPathbar -bool true

# Show Status Bar
defaults write com.apple.finder ShowStatusBar -bool true

# Open Finder at $HOME
defaults write com.apple.finder NewWindowTarget -string "PfLo"
defaults write com.apple.finder NewWindowTargetPath -string "file://${HOME}"

# Avoid creating .DS_Store files on network or USB volumes
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

# Restart Finder so the settings above apply now
killall Finder


##### Dock

# Keep the Dock visible
defaults write com.apple.dock autohide -bool false

# Disable icon bouncing Dock
defaults write com.apple.dock no-bouncing -bool true

# Set the icon size of Dock items to 48 pixels
defaults write com.apple.dock tilesize -int 48

# Restart Dock
killall Dock


##### Photos

# Prevent Photos from opening automatically when devices are plugged in
defaults -currentHost write com.apple.ImageCapture disableHotPlug -bool true


echo
echo "Done. Log out and back in to apply the trackpad and keyboard settings."
