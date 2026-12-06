export CODE_HOME=$HOME/s
export DOTFILES=$CODE_HOME/palnabarun/dotfiles
export EDITOR=nvim
export GPG_TTY=$(tty)

# TODO: Understand this better and update the python related stuff
mkdir -p $HOME/.envs
export WORKON_HOME=$HOME/.envs
export PROJECT_HOME=$CODE_HOME/palnabarun

# VIRTUALENVWRAPPER_PYTHON=$(which python3)
# source $PYTHONBINPATH/virtualenvwrapper.sh
