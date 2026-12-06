# Dotfiles

Personal macOS settings, Homebrew packages, and configuration for zsh, Neovim, tmux, Git, SSH, and terminal apps.

## Set up a Mac

Install the Xcode Command Line Tools with `xcode-select --install` if needed, then install Homebrew and follow its instructions to put `brew` on your PATH. [Homebrew installation guide](https://brew.sh/)

Install Oh My Zsh and the three custom plugins listed in [`zsh/plugins.zsh`](zsh/plugins.zsh) before opening a shell with the linked config. If you're installing Oh My Zsh for the first time, do so before linking the dotfiles, or follow its instructions for preserving an existing `.zshrc`. [Oh My Zsh installation guide](https://github.com/ohmyzsh/ohmyzsh#basic-installation)

From the root of this repo, install the packages and link the dotfiles with GNU Stow. Back up any existing files you want to preserve before resolving Stow conflicts.

```sh
brew bundle
./bootstrap.sh
```

[`macos.sh`](macos.sh) contains the additional setup commands for the Oh My Zsh plugins, VS Code extensions and settings, the Neovim plugin manager, and the tmux plugin manager. It also upgrades Homebrew packages. Review the script before running it on an existing setup.

To apply the system preferences, pass the name you want this Mac to use. The script requests administrator access and uses the same name for macOS and SMB.

```sh
./defaults.sh yoda
```

Open Karabiner-Elements and Rectangle and grant the macOS permissions they request. Homebrew Bundle also installs 1Password, Slack, Firefox Developer Edition, and Todoist. Sign in to the apps you use and set up Authy separately if needed.

## SSH and Git identities

Restore the SSH keys you use on this machine separately. The base Git config supplies the personal identity, and `.gitconfig-work` is included for repositories under `~/s/vmware/` and `~/s/one-tanzu/`.

To use the `vidar` alias, create `~/.ssh/vidar.conf` with mode `0600` and substitute the actual LAN address for the example hostname.

```sshconfig
Host vidar
  HostName vidar.example.invalid
  IdentityFile ~/.ssh/palnabarun_ed
```

Run `ssh -G vidar` to check the resolved hostname and identities without opening a connection.

## GnuPG and the YubiKey

After renewing the key, import its public key and verify the full fingerprint against your own records. With the YubiKey plugged in, check that GnuPG can see the card and its secret subkeys.

```sh
gpg --card-status
gpg --list-secret-keys --keyid-format long
```

Check that `default-key` in [`gnupg/gpg.conf`](gnupg/gpg.conf) and `user.signingkey` in [`git/.gitconfig`](git/.gitconfig) point to the intended key. Create and verify a signed commit in a temporary repo before relying on automatic commit signing.

## Verify Go

Open a fresh zsh login shell after bootstrapping. On Apple Silicon, the linked `.zprofile` adds Homebrew to PATH, and the zsh environment sets `GOPATH` to `$HOME/go`. Let Go report the current `GOROOT` so the instructions also work after a Homebrew upgrade.

```sh
command -v go
go env GOPATH GOROOT
```
