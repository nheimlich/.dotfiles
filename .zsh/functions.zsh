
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

  local schema="${HOME}/.config/gc/schema.json"
  local name_status raw has_non_comp filtered_files file_count
  local bullets="" st file fdiff summary json ctype scope desc msg choice

  name_status="$("${g[@]}" diff --cached --name-status)"
  raw="$("${g[@]}" diff --cached -U0)"
  has_non_comp="$(printf '%s\n' "${name_status}" | grep -vq '/components/' && echo 1 || echo 0)"
  if [[ "${has_non_comp}" -eq 1 ]]; then
    filtered_files="$(printf '%s\n' "${name_status}" | grep -v '/components/' | head -n 10)"
  else
    filtered_files="$(printf '%s\n' "${name_status}" | head -n 10)"
  fi
  file_count="$(printf '%s\n' "${filtered_files}" | grep -c .)"

  if [[ "${file_count}" -eq 1 ]]; then
    fdiff="$(printf '%s\n' "${raw}" | awk -v keep_all="$((1-has_non_comp))" '
      /^diff --git / { f=$4; sub(/^b\//, "", f); skip=(keep_all==0 && f ~ /\/components\//); n=0; next }
      skip { next }
      /^(index |--- |\+\+\+ |@@ |new file |deleted file |similarity |rename )/ { next }
      /^[-+]/ { if (n++ < 40) print }
    ' | head -c 4500)"
    json="$(fm respond --model system --no-stream --greedy --schema "${schema}" \
      -i 'Write one accurate Conventional Commit. Lines starting with + were added; lines starting with - were removed.
- type: feat (new feature/file), fix (bug fix), refactor (cleanup), perf, docs, test, build, ci, chore.
- scope: single short lowercase noun for the area changed.
- description: natural lowercase imperative phrase, 4-8 words, no trailing period.' \
      -- "${filtered_files}
${fdiff}")"
  else
    while IFS=$'\t' read -r st file; do
      [[ -n "${file}" ]] || continue
      fdiff="$(printf '%s\n' "${raw}" | awk -v target="b/${file}" '
        /^diff --git / { active=($4==target); n=0; next }
        !active { next }
        /^(index |--- |\+\+\+ |@@ |new file |deleted file |similarity |rename )/ { next }
        /^[-+]/ { if (n++ < 30) print }
      ' | head -c 2500)"
      summary="$(fm respond --model system --no-stream --greedy \
        -i 'Summarize the main change in this single file diff in 5-9 plain words (lowercase imperative, no quotes, no period). Note: lines starting with + were added; lines starting with - were removed.' \
        -- "${st} ${file}
${fdiff}")"
      bullets+="- ${file} (${st}): ${summary}"$'\n'
    done <<< "${filtered_files}"
    json="$(fm respond --model system --no-stream --greedy --schema "${schema}" \
      -i 'Write ONE concise, natural Conventional Commit capturing the overall goal of ALL bullets below.
- type: feat (new capability), fix (bug fix), refactor (cleanup/hardening), perf, docs, test, build, ci, chore.
- scope: single short lowercase noun for the shared area.
- description: readable natural lowercase imperative phrase, 4-8 words max (not a keyword list, no commas, no trailing period).' \
      -- "${bullets}")"
  fi

  ctype="$(jq -r '.type // "chore"' <<< "${json}" | tr '[:upper:]' '[:lower:]')"
  scope="$(jq -r '.scope // ""' <<< "${json}" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9._-]//g')"
  desc="$(jq -r '.description // ""' <<< "${json}" | tr '[:upper:]' '[:lower:]' | sed -E 's/^[`"'\'' ]+//; s/[`"'\''.! ]+$//')"
  [[ -n "${desc}" ]] || { echo "gc: empty description from fm" >&2; return 1; }
  if [[ -z "${scope}" ]]; then
    scope="$("${g[@]}" diff --cached --name-only | awk -F/ '
      { k = ($1 == "manifests" && NF >= 2) ? $2 : (NF > 1 ? $1 : "repo"); seen[k]=1 }
      END { c=0; for (k in seen) { c++; last=k } print (c == 1 ? last : "repo") }')"
  fi
  msg="${ctype}(${scope}): ${desc}"

  echo "Commit: ${msg}"
  read -r "choice?[c]ommit / [e]dit / [q]uit: "
  case "${choice:l}" in
    ""|c|y) "${g[@]}" commit --signoff -m "${msg}" ;;
    e)      "${g[@]}" commit --signoff -e -m "${msg}" ;;
    *)      echo "gc: cancelled" ;;
  esac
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
