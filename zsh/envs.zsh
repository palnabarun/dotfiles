export CODE_HOME=$HOME/s
export DOTFILES=$CODE_HOME/palnabarun/dotfiles
export EDITOR=nvim
export GPG_TTY=$(tty)

if [[ "$(uname)" == "Darwin" ]]; then
  export GOPATH=$HOME/go
  export PATH="$PATH:$GOPATH/bin"
fi

export PATH="$HOME/.cargo/bin:$PATH"

# TODO: Understand this better and update the python related stuff
mkdir -p $HOME/.envs
export WORKON_HOME=$HOME/.envs
export PROJECT_HOME=$CODE_HOME/palnabarun

if [[ "$(uname)" == "Darwin" ]]; then
  # Make commands installed by uv tool install available in the shell.
  export PATH=$PATH:$HOME/.local/bin
elif [[ "$(uname)" == "Linux" ]]; then
  export PYTHONBINPATH=$HOME/.local/bin
  export PATH=$PYTHONBINPATH:$PATH
fi

# VIRTUALENVWRAPPER_PYTHON=$(which python3)
# source $PYTHONBINPATH/virtualenvwrapper.sh

if [[ $OSTYPE == darwin* && -n ${HOMEBREW_PREFIX:-} && -d "$HOMEBREW_PREFIX/opt/coreutils/libexec/gnubin" ]]; then
  export PATH="$HOMEBREW_PREFIX/opt/coreutils/libexec/gnubin:$PATH"
fi
