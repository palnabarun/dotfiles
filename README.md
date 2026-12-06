# Dotfiles

Personal macOS settings, Homebrew packages, and configuration for zsh, Neovim, tmux, Git, SSH, and terminal apps.

## Set up a Mac

These steps assume an Apple Silicon Mac.

1. Install the Xcode Command Line Tools, and wait for the installer to finish.

   ```sh
   xcode-select --install
   ```

2. Clone this repo over HTTPS. SSH isn't set up yet, and once the Git config is linked it sends every GitHub URL over SSH.

   ```sh
   git clone https://github.com/palnabarun/dotfiles ~/s/palnabarun/dotfiles
   ```

3. Restore your SSH keys into `~/.ssh` (see [SSH and Git identities](#ssh-and-git-identities)). Setup checks SSH access to GitHub and stops if it fails.

4. Run setup. In order, it installs Homebrew and the [`Brewfile`](Brewfile) packages, links the dotfiles with GNU Stow, checks SSH access to GitHub, and then installs Oh My Zsh with the two custom plugins referenced in [`zsh/plugins.zsh`](zsh/plugins.zsh), the Neovim plugins, the tmux plugins, and the VS Code extensions and settings.

   ```sh
   cd ~/s/palnabarun/dotfiles
   ./macos.sh
   ```

   When SSH asks whether to trust `github.com`, answer yes only if the fingerprint matches [GitHub's published SSH key fingerprints](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/githubs-ssh-key-fingerprints). Setup stops at the first failure, and running it again skips the steps that are already done. If Stow reports a conflict, move the named file out of the way and run setup again.

5. Apply the system preferences, passing the name you want this Mac to use. The script asks for administrator access and uses the same name for macOS and SMB.

   ```sh
   ./defaults.sh yoda
   ```

6. Open Karabiner-Elements and Rectangle, and grant the macOS permissions they request. Don't open Karabiner-Elements before setup has linked its config, or linking stops with a conflict. Sign in to the apps you use.

Setup doesn't upgrade installed packages. Run `brew upgrade` when you want to.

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
