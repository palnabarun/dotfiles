kgsk () {
    local secret value
    secret=$(kubectl get secret "$1" -o json) || return
    if ! value=$(print -r -- "$secret" | jq -er --arg k "$2" '.data[$k]'); then
        print -u2 -- "kgsk: key '$2' not found in secret '$1'"
        return 1
    fi
    print -r -- "$value" | base64 -d
}

mkcd () {
    mkdir -p $1
    cd $1
}

cdw () {
    cd $CODE_HOME/$1
}

cdp () {
    cd $CODE_HOME/palnabarun/$1
}

cdk () {
    cd $CODE_HOME/kubernetes/$1
}

cdkc () {
    cd $CODE_HOME/kubernetes-client/$1
}

eb64 () {
    print -rn -- "$1" | base64
}

db64 () {
    print -rn -- "$1" | base64 -d
}

switch_gcp () {
    local profile=${1:-}
    if [[ $# != 1 || ! $profile =~ '^[a-z][a-z0-9-]*$' ]]; then
        print -u2 -- "Usage: switch_gcp <profile> (lowercase letters, digits and hyphens, starting with a letter)"
        return 1
    fi

    local credentials="$HOME/.gcloud_credentials/$profile.json"
    if [[ ! -f $credentials || ! -r $credentials ]]; then
        print -u2 -- "switch_gcp: cannot read credentials for '$profile'"
        return 1
    fi

    gcloud config configurations activate "$profile" || return
    export GOOGLE_CREDENTIALS="$credentials"
}

pss () {
    if [ -z $1 ]; then
        echo "No search string passed"
        return 1
    fi

    ps -eo pid,user,uid,gid,args | grep -v grep | grep $1
}

p () {
    echo $PATH | tr ":" "\n"
}

backup-code-settings () {
    python3 "$DOTFILES/code/export-settings.py" \
        "$HOME/Library/Application Support/Code/User/settings.json" \
        "${1:-$DOTFILES}/code/settings.json"
}

restore-code-settings () {
    cp${1:-$DOTFILES}/code/settings.json $HOME/Library/Application\ Support/Code/User/settings.json
}

backup-code-extensions () {
    code --list-extensions > ${1:-$DOTFILES}/code/extensions.txt
}

restore-code-extensions () {
    cat ${1:-$DOTFILES}/code/extensions.txt | xargs -L1 code --install-extension
}

# fh - search in your command history and execute selected command
fh() {
  eval $( ([ -n "$ZSH_NAME" ] && fc -l 1 || history) | fzf +s --tac | sed 's/ *[0-9]* *//')
}

# fcd - cd to selected directory
fcd() {
  local dir
  dir=$(find ${1:-.} -path '*/\.*' -prune \
                  -o -type d -print 2> /dev/null | fzf +m) &&
  cd "$dir"
}
