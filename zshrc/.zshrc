export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="robbyrussell"

source $HOME/.config/zsh/aliases.zsh
source $HOME/.config/zsh/envs.zsh
source $HOME/.config/zsh/functions.zsh
source $HOME/.config/zsh/plugins.zsh
source $ZSH/oh-my-zsh.sh

# Preferred editor for local and remote sessions
if [[ -n $SSH_CONNECTION ]]; then
  export EDITOR='nvim'
else
  export EDITOR='nvim'
fi

# source $HOME/.config/shell/envs.sh
# source $HOME/.config/shell/funcs.sh
# source $HOME/.config/shell/aliases.sh
# source $HOME/.config/shell/path.sh

HISTSIZE=20000
SAVEHIST=20000
setopt APPEND_HISTORY HIST_IGNORE_SPACE HIST_IGNORE_DUPS EXTENDED_HISTORY

bindkey "\e[1;3D" backward-word # ⌥←
bindkey "\e[1;3C" forward-word # ⌥→

# enable fzf integration
source <(fzf --zsh)

# init starship
eval "$(starship init zsh)"
