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
    if [ -z $1 ]; then
        echo "No profile name passed."
        return 1
    fi

    GCP_CRED_HOME=$HOME/.gcloud_credentials
    GCP_CRED_FILE=$GCP_CRED_HOME/$1.json

    if [ ! -f $GCP_CRED_FILE ]; then
        echo "Profile " $1 "not found."
        return 1
    fi

    if ! gcloud config configurations describe $1; then
        echo "Profie " $1 "not configured in gcloud."
        return 1
    fi

    export GOOGLE_CREDENTIALS=$GCP_CRED_FILE
    gcloud config configurations activate $1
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
