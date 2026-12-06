# Login shells build the whole PATH here, once. macOS runs path_helper from
# /etc/zprofile just before this file, and path_helper reorders PATH, so this
# is the earliest point where our entries stay in front. Interactive config
# (.zshrc and ~/.config/zsh) must not touch PATH.

typeset -U path

if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

export GOPATH=$HOME/go

# GNU tools shadow the BSD ones macOS ships. (N/) drops a Homebrew folder when
# its package isn't installed. The per-user folders stay unconditionally so
# tools installed into them later in the session are found.
path=(
  $HOMEBREW_PREFIX/opt/{coreutils,findutils,gnu-sed,gnu-tar,grep,gawk,gnu-indent}/libexec/gnubin(N/)
  $HOMEBREW_PREFIX/opt/gnu-getopt/bin(N/)
  $HOMEBREW_PREFIX/opt/rustup/bin(N/)
  $HOME/.cargo/bin
  $path
  $GOPATH/bin
  $HOME/.local/bin
)
