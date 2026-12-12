#!/usr/bin/env bash
set -euo pipefail

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

if ! command -v stow >/dev/null 2>&1; then
    echo "GNU Stow is not installed. Run 'brew install stow' and try again." >&2
    exit 1
fi

link() {
    local package=$1 target=$2
    mkdir -p "$target"
    stow -v -R -d "$repo" -t "$target" "$package"
}

mkdir -p "$HOME/.ssh" "$HOME/.gnupg"
chmod 700 "$HOME/.ssh" "$HOME/.gnupg"

for package in nvim zsh ghostty; do
    link "$package" "$HOME/.config/$package"
done

for package in git tmux zshrc; do
    link "$package" "$HOME"
done

# Linking into ~/.config itself lets stow fold karabiner/ into one directory
# symlink, which Karabiner-Elements needs because it rewrites karabiner.json.
for package in starship karabiner; do
    link "$package" "$HOME/.config"
done

link ssh "$HOME/.ssh"

# GnuPG does not support includes. Keep key preferences in a private copy.
gpg_config="$HOME/.gnupg/gpg.conf"
if [[ -L $gpg_config && $gpg_config -ef "$repo/gnupg/gpg.conf" ]]; then
    unlink "$gpg_config"
fi
if [[ ! -e $gpg_config && ! -L $gpg_config ]]; then
    install -m 600 "$repo/gnupg/gpg.conf" "$gpg_config"
fi

stow -v -R -d "$repo" -t "$HOME/.gnupg" --ignore='^gpg\.conf$' gnupg
if command -v gpgconf >/dev/null 2>&1; then
    gpgconf --reload gpg-agent
fi
