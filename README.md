# Dotfiles

My Mac setup: Homebrew packages, macOS preferences, and config for zsh, Neovim, tmux, Git, SSH, GnuPG, Ghostty, Starship, Karabiner-Elements, and VS Code. Two scripts set up a new Mac, and [GNU Stow](https://www.gnu.org/software/stow/) links the config into place.

## Contents

| Path | What it holds | Installed to |
| --- | --- | --- |
| [`Brewfile`](Brewfile) | CLI tools, apps, and fonts | `brew bundle` |
| [`macos.sh`](macos.sh) | One-shot setup for a new Mac | run by hand |
| [`bootstrap.sh`](bootstrap.sh) | Stow links for every package below | run by `macos.sh` |
| [`defaults.sh`](defaults.sh) | macOS system preferences and hostname | run by hand |
| [`zshrc/`](zshrc) | `.zshrc` and `.zprofile` (PATH is built once, here) | `~` |
| [`zsh/`](zsh) | aliases, env vars, functions, Oh My Zsh plugins | `~/.config/zsh` |
| [`git/`](git) | Shared Git settings | `~` |
| [`tmux/`](tmux) | `.tmux.conf` | `~` |
| [`nvim/`](nvim) | `init.vim` | `~/.config/nvim` |
| [`ghostty/`](ghostty) | terminal config | `~/.config/ghostty` |
| [`starship/`](starship) | prompt config | `~/.config` |
| [`karabiner/`](karabiner) | keyboard remapping | `~/.config` |
| [`ssh/`](ssh) | SSH client config | `~/.ssh` |
| [`gnupg/`](gnupg) | `gpg.conf` defaults (copied once), linked `gpg-agent.conf` | `~/.gnupg` |
| [`code/`](code) | VS Code extensions and settings | copied, not linked |

## Set up a Mac

These steps assume an Apple Silicon Mac.

1. **Install the Xcode Command Line Tools** and wait for the installer to finish.

   ```sh
   xcode-select --install
   ```

2. **Clone this repo over HTTPS.** SSH isn't set up yet, and once the Git config is linked it sends every GitHub URL over SSH.

   ```sh
   git clone https://github.com/palnabarun/dotfiles ~/s/palnabarun/dotfiles
   ```

3. **Restore your SSH keys and private configuration** (see [SSH](#ssh) and [Git identities](#git-identities)). Setup checks SSH access to GitHub and stops if it fails.

4. **Run setup.**

   ```sh
   cd ~/s/palnabarun/dotfiles
   ./macos.sh
   ```

   Homebrew and individual installers may ask for administrator access when needed. Setup runs in this order:

   1. creates `~/s/palnabarun` and `~/s/kubernetes`
   2. installs Homebrew, grants trust to `hashicorp/tap/packer`, lists the packages still to install, and installs them
   3. sets the default Rust toolchain to stable
   4. points Go's module cache at `~/Library/Caches/go-mod`, which Spotlight and Time Machine skip
   5. excludes `~/.cache`, `~/.npm`, and `~/.rustup` from Time Machine backups
   6. adds Homebrew's Docker CLI plugin folder to `~/.docker/config.json`, keeping every other key
   7. links the dotfiles with Stow
   8. checks SSH access to GitHub
   9. installs Oh My Zsh, plus the `zsh-autosuggestions` and `zsh-syntax-highlighting` plugins that [`zsh/plugins.zsh`](zsh/plugins.zsh) enables
   10. installs the Neovim and tmux plugins
   11. installs the VS Code extensions and copies in the settings, backing up any existing `settings.json`

   When SSH asks whether to trust `github.com`, answer yes only if the fingerprint matches [GitHub's published SSH key fingerprints](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/githubs-ssh-key-fingerprints).

   Setup stops at the first failure and is safe to run again: finished steps are skipped or do nothing. If Stow reports a conflict, move the named file out of the way and run setup again.

5. **Apply the system preferences**, passing the name this Mac should use. The name must be 1 to 63 letters, digits, or hyphens, and can't start or end with a hyphen. It becomes the computer name, hostname, local hostname, and SMB name.

   ```sh
   ./defaults.sh yoda
   ```

   The script asks for your administrator password, then for your login password to set the screen lock to immediate. Log out and back in afterwards to apply the trackpad and keyboard settings.

6. **Open Karabiner-Elements and Rectangle** and grant the macOS permissions they request. Don't open Karabiner-Elements before setup has linked its config, or linking stops with a conflict.

7. **Sign in** to the apps you use.

## Keep it up to date

- **Packages.** Setup never upgrades installed packages. Run `brew upgrade` when you want to.
- **New dotfiles.** After adding a file to a package, run `./bootstrap.sh` to relink everything.
- **VS Code settings.** Run `backup-code-settings` to export only the settings allowed by [`code/export-settings.py`](code/export-settings.py). Review `git diff -- code/settings.json` before staging. Comments and unlisted settings stay local.

### Review installer and plugin updates

Review upstream changes monthly and when security fixes land. Test new pins in a disposable setup before committing them.

- **Homebrew trust.** Review each new third-party formula separately. If an earlier setup trusted the whole HashiCorp tap, run `brew trust --formula hashicorp/tap/packer` and then `brew untrust --tap hashicorp/tap` after checking whether other tools need that trust.
- **Installer files.** For Homebrew's `install.sh` and vim-plug's `plug.vim`, compute `git show <commit>:<path> | shasum -a 256` in a reviewed upstream checkout. Update the URL and digest together in `macos.sh`. Setup skips existing installations.
- **Oh My Zsh, zsh and tmux plugins.** Update the full commit IDs in `macos.sh`. Fresh installs use Homebrew Git's `clone --revision`. For existing clean checkouts, run `git fetch --depth=1 origin <commit>` followed by `git checkout --detach <commit>` in each directory. Oh My Zsh auto-updates are disabled. Keep tmux's plugin list in sync with `install_tmux_plugins`.
- **Neovim.** Update `commit` values in `nvim/init.vim`, keeping `vim-tmux-navigator` aligned with tmux. Run `:PlugUpdate` and check `:PlugStatus`. The `vim-go` hook downloads Go tools separately.
- **VS Code.** Review extension publishers and remove unused entries from `code/extensions.txt`. Extension versions follow the Marketplace.

## SSH

Restore private keys and `~/.ssh/config.local` with mode `0600`. Use your actual key paths in the local file:

```sshconfig
Host github.com
  IdentityFile ~/.ssh/personal_key
Host github-work
  IdentityFile ~/.ssh/work_key
```

Git rewrites `https://github.com/` URLs to the personal SSH host. For work repositories, clone with `git clone git@github-work:ORG/REPO.git` or change an existing remote with `git remote set-url origin git@github-work:ORG/REPO.git`. Check each alias with `ssh -G` before connecting.

## Git identities

Create `~/.gitconfig.local` outside the checkout. Replace the placeholders and adjust the optional work directory. Put the work `[user]` section in `~/.gitconfig-work.local`.

```gitconfig
[user]
    name = Your Name
    email = you@example.invalid
    signingkey = YOUR_FULL_FINGERPRINT
[includeIf "gitdir:~/s/work/"]
    path = ~/.gitconfig-work.local
```

If upgrading from the old linked configuration, migrate your identities before pulling. Copy values into new local files, not into the old symlinks.

## GnuPG and the YubiKey

The signing subkeys live on the YubiKey. Import the public key, then check its full fingerprint against your own records. With the YubiKey plugged in, run:

```sh
gpg --card-status
gpg --list-secret-keys --keyid-format long
```

`gpg --card-status` also creates the local stubs for the card's subkeys. The second command should list `ssb>` lines; if it shows only `sec#`, the stubs are missing and signing will fail.

Setup copies [`gnupg/gpg.conf`](gnupg/gpg.conf) once, replacing the old repository symlink. Set `default-key` in the private `~/.gnupg/gpg.conf` if needed. Specify encryption recipients explicitly. Check `git config user.signingkey` and verify a signed commit in a throwaway repo for each identity.

Git signs commits by default. The agent uses Homebrew's `pinentry-mac` for PIN prompts, including commits from graphical editors. Verify that the signing subkey is current and the card is available, then run these commands in a disposable repository:

```sh
env -u GPG_TTY git commit --allow-empty -m 'Verify signing' </dev/null
git verify-commit HEAD
```

## Verify the toolchains

Open a new terminal so zsh starts a login shell and reads `.zprofile`, which puts Homebrew, the GNU tools, Rust, and `$GOPATH/bin` on PATH. `GOPATH` is `~/go`. Let Go report `GOROOT` itself, since it moves with every Homebrew upgrade.

```sh
command -v go cargo
go env GOPATH GOROOT
rustup show active-toolchain
```

## License

[Apache 2.0](LICENSE)
