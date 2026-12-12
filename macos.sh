#!/usr/bin/env bash
#
# Sets up a Mac from this repository. Prerequisites (see README.md): Xcode
# Command Line Tools, this repo cloned, SSH keys restored into ~/.ssh.
#
# Order matters: once link_dotfiles links .gitconfig, its url.insteadOf sends
# every https://github.com/ fetch over SSH, so nothing may touch GitHub until
# verify_github_ssh has passed.
#
#   require_clt -> ask_for_sudo -> create_code_dirs -> ensure_homebrew
#     -> trust_brewfile_taps -> install_packages
#     -> ensure_rust_toolchain -> configure_go_module_cache
#     -> exclude_caches_from_backup -> configure_docker_plugins -> link_dotfiles
#     -> verify_github_ssh -> install_oh_my_zsh -> install_zsh_plugins
#     -> install_neovim_plugins -> install_tmux_plugins
#     -> install_vscode_extensions -> install_vscode_settings
#
# Each step is a function, so tests can source this file and run one step.
set -euo pipefail

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

readonly GITHUB_FINGERPRINTS_URL="https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/githubs-ssh-key-fingerprints"
readonly OH_MY_ZSH_INSTALLER_URL="https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh"
readonly VIM_PLUG_URL="https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim"

fail() {
    echo "macos.sh: $1 failed: $2" >&2
    exit 1
}

require_clt() {
    local developer_dir
    if developer_dir=$(xcode-select -p 2>/dev/null) && [[ -x "$developer_dir/usr/bin/git" ]]; then
        return
    fi
    fail require_clt "Xcode Command Line Tools not found. Run 'xcode-select --install', wait for it to finish, then run ./macos.sh again."
}

ask_for_sudo() {
    sudo -v
    # Keep the sudo timestamp fresh until this script exits.
    while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &
}

create_code_dirs() {
    mkdir -p "$HOME/s/palnabarun" "$HOME/s/kubernetes"
}

ensure_homebrew() {
    if [[ ! -x /opt/homebrew/bin/brew ]]; then
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    fi
    eval "$(/opt/homebrew/bin/brew shellenv)"
}

trust_brewfile_taps() {
    # Homebrew refuses to load untrusted third-party taps. Trust exactly the
    # taps the Brewfile declares, so the Brewfile stays the one reviewed list.
    local tap
    while IFS= read -r tap; do
        brew trust --tap "$tap"
    done < <(sed -n 's/^tap "\([^"]*\)".*/\1/p' "$repo/Brewfile")
}

show_pending_packages() {
    # brew bundle prints one line per package and shows download progress, but
    # no overall count, so list what it is about to install first.
    # brew bundle check reports these as "→ <Kind> <name> needs to be ..." on
    # stderr, and exits non-zero when anything is pending.
    local report pending
    if report=$(brew bundle check --no-upgrade --verbose --file "$repo/Brewfile" 2>&1); then
        echo "All Brewfile packages are installed."
        return
    fi
    pending=$(grep '^→' <<<"$report" || true)
    [[ -n $pending ]] || return 0
    echo "brew bundle will install $(grep -c . <<<"$pending") packages:"
    sed -e 's/^→ /  /' -e 's/ needs to be installed or updated\.$//' <<<"$pending"
}

install_packages() {
    show_pending_packages
    # Upgrades are a deliberate `brew upgrade`, never a side effect of setup.
    brew bundle --no-upgrade --file "$repo/Brewfile"
}

ensure_rust_toolchain() {
    # rustup is keg-only, and this bash script doesn't read the zsh PATH setup.
    "$(brew --prefix rustup)/bin/rustup" default stable
}

configure_go_module_cache() {
    # Spotlight and Time Machine both skip ~/Library/Caches, but index and back
    # up the default ~/go/pkg/mod. go env -w also reaches editors started from
    # the Dock, which don't read the zsh config.
    go env -w GOMODCACHE="$HOME/Library/Caches/go-mod"
}

exclude_caches_from_backup() {
    # Only folders that rebuild themselves. ~/.claude and ~/.codex look like
    # caches but hold hand-written config, and ~/.colima holds Docker volumes.
    local dir
    for dir in "$HOME/.cache" "$HOME/.npm" "$HOME/.rustup"; do
        # tmutil fails on a missing folder, and tools may not have run yet.
        mkdir -p "$dir"
        tmutil addexclusion "$dir"
    done
}

configure_docker_plugins() {
    # Homebrew's docker-buildx and docker-compose live outside Docker's default
    # plugin folder. Merge that folder into the user's config and leave every
    # other key alone: the file holds registry logins, so it isn't in this repo.
    local config="$HOME/.docker/config.json"
    local plugins_dir tmp
    plugins_dir="$(brew --prefix)/lib/docker/cli-plugins"
    mkdir -p "$HOME/.docker"
    [[ -f $config ]] || (umask 077 && echo '{}' > "$config")
    # mktemp creates the file 0600 in the same folder, so the mv is atomic and
    # never loosens permissions on the config.
    tmp=$(mktemp "$config.XXXXXX")
    if ! jq --arg dir "$plugins_dir" '
        (.cliPluginsExtraDirs // []) as $dirs
        | .cliPluginsExtraDirs = (if ($dirs | index([$dir])) then $dirs else $dirs + [$dir] end)
        ' "$config" > "$tmp"; then
        rm -f "$tmp"
        fail configure_docker_plugins "could not update $config"
    fi
    mv "$tmp" "$config"
}

link_dotfiles() {
    "$repo/bootstrap.sh"
}

verify_github_ssh() {
    local output
    echo "Checking SSH access to GitHub."
    echo "If SSH asks whether to trust github.com, compare the fingerprint it shows with:"
    echo "  $GITHUB_FINGERPRINTS_URL"
    # GitHub exits 1 even after a successful login because it offers no shell,
    # so the greeting text is the only reliable success signal.
    output=$(ssh -T git@github.com "$@" 2>&1) || true
    if [[ $output != *"successfully authenticated"* ]]; then
        echo "$output" >&2
        if [[ $output == *"Host key verification failed"* ]]; then
            fail verify_github_ssh "github.com's host key was not accepted. Run 'ssh -T git@github.com', answer yes only if the fingerprint matches $GITHUB_FINGERPRINTS_URL, then run ./macos.sh again."
        fi
        fail verify_github_ssh "could not authenticate to github.com over SSH. Restore your SSH keys into ~/.ssh, then run ./macos.sh again."
    fi
    echo "$output"
}

install_oh_my_zsh() {
    local zsh_dir=${ZSH:-$HOME/.oh-my-zsh}
    if [[ -d $zsh_dir ]]; then
        echo "Oh My Zsh is already installed in $zsh_dir."
        return
    fi
    local installer
    installer=$(curl -fsSL "$OH_MY_ZSH_INSTALLER_URL")
    # --unattended: no chsh and no exec zsh at the end; --keep-zshrc: leave the
    # linked ~/.zshrc alone.
    sh -c "$installer" "" --unattended --keep-zshrc
}

install_zsh_plugins() {
    local plugins_dir=${ZSH_CUSTOM:-${ZSH:-$HOME/.oh-my-zsh}/custom}/plugins
    local repo_path name
    for repo_path in zsh-users/zsh-autosuggestions zsh-users/zsh-syntax-highlighting; do
        name=${repo_path#*/}
        if [[ -d "$plugins_dir/$name" ]]; then
            echo "zsh plugin $name is already installed."
            continue
        fi
        git clone "https://github.com/$repo_path" "$plugins_dir/$name"
    done
}

install_neovim_plugins() {
    local plug_vim="$HOME/.config/nvim/autoload/plug.vim"
    if [[ ! -f $plug_vim ]]; then
        curl -fLo "$plug_vim" --create-dirs "$VIM_PLUG_URL"
    fi
    # On first install, vim-go's `do` hook runs :GoUpdateBinaries.
    nvim --headless +'PlugInstall --sync' +qa
}

install_tmux_plugins() {
    local tpm="$HOME/.tmux/plugins/tpm"
    if [[ ! -d $tpm ]]; then
        git clone https://github.com/tmux-plugins/tpm "$tpm"
    fi
    "$tpm/bin/install_plugins"
}

install_vscode_extensions() {
    local extension
    while IFS= read -r extension; do
        code --install-extension "$extension"
    done < "$repo/code/extensions.txt"
}

install_vscode_settings() {
    # The User folder only exists once VS Code has launched, so create it.
    local user_dir="$HOME/Library/Application Support/Code/User"
    local settings="$user_dir/settings.json"
    mkdir -p "$user_dir"
    if [[ -f $settings ]]; then
        if cmp -s "$repo/code/settings.json" "$settings"; then
            echo "VS Code settings are already up to date."
            return
        fi
        cp "$settings" "$settings.bak-$(date +%Y%m%d%H%M%S)"
    fi
    cp "$repo/code/settings.json" "$settings"
}

main() {
    require_clt
    ask_for_sudo
    create_code_dirs
    ensure_homebrew
    trust_brewfile_taps
    install_packages
    ensure_rust_toolchain
    configure_go_module_cache
    exclude_caches_from_backup
    configure_docker_plugins
    link_dotfiles
    verify_github_ssh
    install_oh_my_zsh
    install_zsh_plugins
    install_neovim_plugins
    install_tmux_plugins
    install_vscode_extensions
    install_vscode_settings
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    main
fi
