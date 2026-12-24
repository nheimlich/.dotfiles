### ALIASES ###
alias serve="browser-sync start --server --files ."
alias tailscale="/Applications/Tailscale.app/Contents/MacOS/Tailscale"
alias vi="nvim"
alias vim="nvim"
alias dot='/usr/bin/git --git-dir=$HOME/.dotfiles/ --work-tree=$HOME'
alias ic='cd ~/Library/Mobile\ Documents/com~apple~CloudDocs'
alias curltime="curl -w \"@${HOME}/.curl-format.txt\" -o /dev/null -s "
alias gs="git status -sb"
alias gdiff="git --no-pager diff"
alias bup='brew update -q && brew upgrade -q -y && brew doctor -q && brew cu -a -q --cleanup --include-mas --no-brew-update -y && brew bundle dump -g -q -f && brew cleanup -s -q --prune=all'
alias k=kubectl
alias j=z
alias krc='kubectl config current-context'
alias klc='kubectl config get-contexts -o name | sed "s/^/  /;\|^  $(krc)$|s/ /*/"'
alias kcc='kubectl config use-context "$(klc | fzf -e | sed "s/^..//")"'
alias krn='kubectl config get-contexts --no-headers "$(krc)" | awk "{print \$5}" | sed "s/^$/default/"'
alias kln='kubectl get -o name ns | sed "s|^.*/|  |;\|^  $(krn)$|s/ /*/"'
alias kcn='kubectl config set-context --current --namespace "$(kln | fzf -e | sed "s/^..//")"'
alias hrc='find /etc/hosts-custom -inum $(ls -i /etc/hosts | awk '\''{print $1}'\'') -exec ls -i {} \;'
alias hlc='ls -1 /etc/hosts-custom/'
alias hcc='sudo rm -f /etc/hosts && sudo ln /etc/hosts-custom/$(ls -hF /etc/hosts-custom/ | grep -v "/$" | fzf -e) /etc/hosts'
alias hec='sudoedit /etc/hosts-custom/$(ls /etc/hosts-custom/ | fzf -e)'

# Directory navigation aliases
alias ..="cd .."
alias ...="cd ../.."
alias ....="cd ../../.."
alias .....="cd ../../../.."

setopt AUTO_PUSHD        # Makes 'cd' act like 'pushd' automatically
setopt PUSHD_IGNORE_DUPS # Don't push duplicate directories onto stack
setopt PUSHD_MINUS       # Reverses + and - operators for cd

alias d="dirs -v"        # Show directory stack history
alias 1="cd -1"          # Jump to last visited directory
alias 2="cd -2"          # Jump 2 dirs back in stack


# Change to any subdirectory under current directory visually
fds() {
  local dir
  dir=$(fd --type d --hidden --exclude .git | fzf +m --preview 'tree -C {} | head -50') && cd "$dir"
}

# Interactively pick from your recent cd history
fcd() {
  local dir
  dir=$(dirs -v | fzf --height 40% --reverse | awk '{print $2}') && cd "${dir/#\~/$HOME}"
}
