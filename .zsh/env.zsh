### Environment Variables ###
export PATH="${KREW_ROOT:-${HOME}/.krew}/bin:${HOME}/go/bin:${PATH}"

### PROMPT SETTINGS ###
eval "$(starship init zsh)"

### HOMEBREW SETTINGS ###
export HOMEBREW_BUNDLE_FILE_GLOBAL="${HOME}/.Brewfile"
export HOMEBREW_NO_INSTALL_CLEANUP=1
export HOMEBREW_NO_ENV_HINTS=1
export EDITOR="nvim"
export VISUAL="nvim"
export LESS="-i -R"

### HISTORY SETTINGS ###
setopt EXTENDED_HISTORY
setopt HIST_FIND_NO_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt INC_APPEND_HISTORY
export HISTTIMEFORMAT="[%F %T]"
export HISTFILE=${ZDOTDIR:-${HOME}}/.zsh_hist
export HISTFILESIZE=1000000000
export HISTSIZE=1000000000
export SAVEHIST=${HISTSIZE}

### MISC SETTINGS ###
export COMPOSE_DOCKER_CLI_BUILD=0
export DOCKER_DEFAULT_PLATFORM=linux/arm64
export DOCKER_BUILDKIT=1
export NVM_DIR="${HOME}/.nvm"
export do="-o=yaml --dry-run=client"
