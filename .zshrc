
### ENVIRONMENT ###
source "${HOME}/.zsh/env.zsh"

### ALIASES ###
source "${HOME}/.zsh/aliases.zsh"

### FUNCTIONS ###
source "${HOME}/.zsh/functions.zsh"

### ZOXIDE ###
eval "$(zoxide init zsh)"

### AUTOCOMPLETION ###
autoload -Uz compinit; compinit -C
[[ -r /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
_comp_cache="${XDG_CACHE_HOME:-${HOME}/.cache}/zsh"
mkdir -p "${_comp_cache}"
_cached_source() {
  local name="$1"; shift
  local f="${_comp_cache}/${name}.zsh"
  if [[ ! -s "${f}" || -n "$(find "${f}" -mtime +7 2>/dev/null)" ]]; then
    "$@" > "${f}" 2>/dev/null
  fi
  [[ -s "${f}" ]] && source "${f}"
}
_cached_source kubectl kubectl completion zsh
_cached_source talosctl talosctl completion zsh
_cached_source virtctl virtctl completion zsh
_cached_source fzf fzf --zsh
unset -f _cached_source
unset _comp_cache

### NVM ###
_nvm_load() {
  unset -f nvm node npm npx _nvm_load
  [[ -s "${NVM_DIR}/nvm.sh" ]] && . "${NVM_DIR}/nvm.sh"
  [[ -s "${NVM_DIR}/bash_completion" ]] && . "${NVM_DIR}/bash_completion"
}
for _cmd in nvm node npm npx; do
  eval "${_cmd}() { _nvm_load; ${_cmd} \"\$@\"; }"
done
unset _cmd

bindkey '^[[1;3C' forward-word
bindkey '^[[1;3D' backward-word

