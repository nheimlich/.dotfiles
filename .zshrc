
### ENVIRONMENT ###
source "${HOME}/.zsh/env.zsh"

### ALIASES ###
source "${HOME}/.zsh/aliases.zsh"

### FUNCTIONS ###
source "${HOME}/.zsh/functions.zsh"

### ZOXIDE ###
eval "$(zoxide init zsh)"

### AUTOCOMPLETION ###
autoload -Uz compinit; compinit
source <(kubectl completion zsh)
source <(talosctl completion zsh)
source <(virtctl completion zsh)
source <(fzf --zsh)

### NVM ###
[[ -s "${NVM_DIR}/nvm.sh" ]] && \. "${NVM_DIR}/nvm.sh"
[[ -s "${NVM_DIR}/bash_completion" ]] && \. "${NVM_DIR}/bash_completion"

bindkey '^[[1;3C' forward-word
bindkey '^[[1;3D' backward-word

