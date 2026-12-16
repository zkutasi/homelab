#!/bin/bash

function usage() {
    echo "Usage: $0 [<file or folder>...]"
    echo ""
    echo "Fails when an Ansible task hands a secret to a module without no_log: true, which would put it into the"
    echo "target's journal (when no_target_syslog is off) and into results the masking callback can miss:"
    echo "  - a variable named like a secret (the pattern of automation/ansible/callback_plugins/masked_default.py)"
    echo "    in the arguments of command, shell, raw or a Docker exec"
    echo "  - a slurp of a .key, .pw or privkey file"
    echo "  - a kubernetes.core.k8s Secret built from templated data"
    echo "Checks the given files and the YAML files in the given folders, or every YAML file, as they are in the working"
    echo "tree (tracked files that still exist and untracked ones that aren't ignored), minus the exclude_paths of"
    echo ".ansible-lint, extra-manifests and private files. Prints file:line: task name per finding."
    echo ""
    echo "Options:"
    echo "  --help    Display this help message"
}

PATHS=()
while [ $# -ge 1 ]; do
  case "$1" in
    --help)
      usage
      exit 0
      ;;
    *)
      PATHS+=("$1")
      ;;
  esac
  shift
done

SCRIPT_DIR=$(dirname "$(readlink -f "$0")")
REPO_ROOT=$(git -C "${SCRIPT_DIR}" rev-parse --show-toplevel)
cd "${REPO_ROOT}" || exit 1

# The callback matches whole variable names; inside {{ }} the names sit among other text, so anchors become word
# boundaries
SECRET_NAME=$(sed -n 's/^SECRET_NAME = re.compile(r"\(.*\)", re.IGNORECASE)$/\1/p' automation/ansible/callback_plugins/masked_default.py)
if [ -z "${SECRET_NAME}" ]; then
  echo "ERROR: no SECRET_NAME pattern found in automation/ansible/callback_plugins/masked_default.py"
  exit 1
fi
SECRET_NAME="(?i)$(sed 's/\$/\\b/g; s/\^/\\b/g' <<< "${SECRET_NAME}")"
export SECRET_NAME

# shellcheck source=_tests/render/worktree-files.sh
source "${REPO_ROOT}/_tests/render/worktree-files.sh"

mapfile -t EXCLUDED < <(yq -r '.exclude_paths[]' .ansible-lint)
mapfile -d '' -t FILES < <(worktree_files "${PATHS[@]}" | grep -zE '\.ya?ml$')
CHECKED=()
for FILE in "${FILES[@]}"; do
  [[ "${FILE}" == */extra-manifests/* || "$(basename "${FILE}")" == *private* ]] && continue
  for EXCLUDE in "${EXCLUDED[@]}"; do
    [[ "${FILE}" == "${EXCLUDE}" || "${FILE}" == "${EXCLUDE}"/* ]] && continue 2
  done
  CHECKED+=("${FILE}")
done
[ "${#CHECKED[@]}" -eq 0 ] && exit 0

if ! FOUND=$(printf '%s\0' "${CHECKED[@]}" | xargs -0 yq -N --from-file "${SCRIPT_DIR}/check-no-log.yq"); then
  echo "ERROR: yq failed on the files above"
  exit 1
fi
if [ -n "${FOUND}" ]; then
  echo "FAIL: these tasks hand a secret to a module without no_log: true:"
  echo "${FOUND}"
  exit 1
fi
