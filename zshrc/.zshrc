export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME=""
zstyle ':omz:update' mode disabled

source $HOME/.config/zsh/aliases.zsh
source $HOME/.config/zsh/envs.zsh
source $HOME/.config/zsh/functions.zsh
source $HOME/.config/zsh/plugins.zsh
source $ZSH/oh-my-zsh.sh

HISTSIZE=20000
SAVEHIST=20000
setopt APPEND_HISTORY HIST_IGNORE_SPACE HIST_IGNORE_DUPS EXTENDED_HISTORY

bindkey "\e[1;3D" backward-word # ⌥←
bindkey "\e[1;3C" forward-word # ⌥→

# Ctrl-R recalls history into the editable command line.
source <(fzf --zsh)

# init starship
eval "$(starship init zsh)"
