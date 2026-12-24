
copyhist(){
  fc -ln 0 | awk '!a[$0]++' | fzf --multi --tac --header 'Copy history' | pbcopy
}

gc() {
  local -a g=(command git)
  if ! command git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    if [[ -d "${HOME}/.dotfiles" && ( "${PWD}" == "${HOME}" || "${PWD}" == "${HOME}/"* ) ]]; then
      g=(/usr/bin/git --git-dir="${HOME}/.dotfiles/" --work-tree="${HOME}")
    else
      echo "gc: not in a git repo" >&2
      return 1
    fi
  fi

  if "${g[@]}" diff --cached --quiet; then
    echo "gc: nothing staged" >&2
    return 1
  fi

  if [[ $# -gt 0 ]]; then
    "${g[@]}" commit --signoff -m "$*"
    return
  fi

  local stat diff prompt msg choice
  stat="$("${g[@]}" diff --cached --stat)"
  diff="$("${g[@]}" diff --cached -U2 | head -c 8000)"
  prompt="Files:
${stat}

Diff:
${diff}"

  msg="$(fm respond --model system --no-stream --greedy -i 'Follow Conventional Commits v1.0.0 strictly.
Format: <type>(<scope>): <description>
Types: feat, fix, refactor, perf, docs, style, test, build, ci, chore.
Rules:
- scope: short lowercase noun identifying the changed component
- description: lowercase imperative mood, concise, max 72 chars total
- add ! before : only for breaking changes
- no trailing period or exclamation mark
Example: fix(dns): allow local subnet rebinding
Output ONLY the single commit line. No quotes, backticks, or explanation.' -- "${prompt}")"

  msg="$(printf '%s\n' "${msg}" | awk 'NF {print; exit}' | sed -E 's/^[`"'\'' ]+//; s/[`"'\''.! ]+$//')"
  [[ -n "${msg}" ]] || { echo "gc: empty message from fm" >&2; return 1; }

  echo "Commit: ${msg}"
  read -r "choice?[c]ommit / [e]dit / [q]uit: "
  case "${choice:l}" in
    ""|c|y) "${g[@]}" commit --signoff -m "${msg}" ;;
    e)      "${g[@]}" commit --signoff -e -m "${msg}" ;;
    *)      echo "gc: cancelled" ;;
  esac
}

gcommit() {
  local current_branch=$(git symbolic-ref --short HEAD)

  if [ "$current_branch" = "main" ]; then
    echo "Error: You are already on main!"
    return 1
  fi

  local commit_msg="$1"
  if [ -z "$commit_msg" ]; then
    echo "Usage: gcommit \"your message\""
    return 1
  fi

  echo "Merging $current_branch into main with squash..."

  git checkout main && git pull origin main
  git merge --squash "$current_branch"

  git commit -m "$commit_msg"
  git push

  echo "Cleaning up $current_branch..."
  git branch -D "$current_branch"
  git push origin --delete "$current_branch"

  git checkout -b dev
  git push
  echo "Done! Homelab updated."
}

function display_kube_context {
  local ctx ns
  ctx="$(kubectl config current-context 2> /dev/null)"
  ns="$(kubectl config view --minify --output 'jsonpath={..namespace}' 2> /dev/null)"
  if [[ -n "${ctx}" ]]; then
    if [[ -n "${ns}" ]]; then
      echo "(${ctx} | ${ns})"
    else
      echo "(${ctx})"
    fi
  fi
}

function git {
  case "${1}" in
    commit)
      shift
      command git commit --signoff "$@"
      ;;
    *)
      command git "$@"
      ;;
  esac
}

function kubectlgetall {
  echo "usage: kubectlgetall namespace"
  if [[ $# -eq 0 ]]; then return; fi
  for i in $(kubectl api-resources --verbs=list --namespaced -o name | grep -v "events" | sort | uniq); do
    echo "Resource: ${i}" && kubectl get "${i}" -n "${1}" --ignore-not-found=true
  done
}

function xmanpage { open x-man-page://"${1}"; }

function kcleanup {
  kubectl delete pods --field-selector=status.phase=Failed -A
  kubectl delete pods --field-selector=status.phase=Succeeded -A
}

function kcomp {
  echo "krc: get current context"
  echo "klc: list all contexts"
  echo "kcc: change contexts"
  echo "krn: get current namespace"
  echo "kln: list namespaces"
  echo "kcn: change namespace"
}

function hcomp {
  echo "hrc: get current hosts context"
  echo "hlc: list all hosts contexts"
  echo "hcc: change contexts"
  echo "hec: edit host file"
  echo "hreload: reload dns"
}

function app_dyff() {
  [[ -z "$1" ]] && echo "Usage: app_dyff <path/to/file>" && return 1
  local file="$1"
  local dir=$(dirname "$file")
  local root_ctx=$(echo "$file" | cut -d/ -f1)

  git fetch origin dev --quiet
  echo -e "--- File Diff: origin/dev vs local ---"
  dyff between --ignore-order-changes --color on <(git show origin/dev:"$file") "$file"

  if [[ "$(basename "$file")" == "kustomization.yaml" ]]; then
    echo -e "\n--- Kustomize Build Diff: origin/dev vs local ---"
    local temp_dir=$(mktemp -d)
    git archive origin/dev "$root_ctx" | tar -x -C "$temp_dir"
    dyff between --ignore-order-changes --color on \
      <(kustomize build "$temp_dir/$dir") \
      <(kustomize build "$dir")
    rm -rf "$temp_dir"
  fi
}
