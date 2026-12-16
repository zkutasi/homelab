#!/bin/bash

# The script lives in the repository root; the current folder may be a nested repository (e.g. kubespray-repo)
REPO_ROOT=$(dirname "$(readlink -f "$0")")
# An ansible.cfg in the current folder wins, the same way ansible-navigator picks it (e.g. kubespray-repo)
[ -f ./ansible.cfg ] || export ANSIBLE_CONFIG="${REPO_ROOT}/ansible.cfg"
# .ansible-navigator.yaml mounts the masking callback from here, also when the current folder is outside the repository
export HOMELAB_REPO_ROOT="${REPO_ROOT}"
ANSIBLE_NAVIGATOR_CONFIG="${REPO_ROOT}/.ansible-navigator.yaml"
INVENTORY="${REPO_ROOT}/automation/ansible/homelab-ansible-inventory/inventory"

CHECK=1
DIFF=1
EXTRA_ARGS=()
LIMIT=
PLAYBOOK=
QUIET=0

function usage() {
    echo "Usage: $0 --playbook <playbook> [--inventory <inventory>] [--limit <limit>] [--no-diff] [--no-check] [--quiet] [--extra-args <args>]"
    echo ""
    echo "Options:"
    echo "  --ansible-navigator-config <config>   Specify the ansible-navigator configuration file"
    echo "  --extra-args <args>                   Specify additional arguments for the Ansible command"
    echo "  --help                                Display this help message"
    echo "  --inventory <inventory>               Specify the Ansible inventory to use"
    echo "  --limit <limit>                       Limit execution to the specified hosts or groups"
    echo "  --no-diff                             Disable diff mode"
    echo "  --no-check                            Disable check mode"
    echo "  --playbook <playbook>                 Specify the Ansible playbook to run (required)"
    echo "  --quiet                               Show only changed, failed and diff output and the recaps, without timings, colours or escape sequences"
}

function require_value() {
  if [ -z "$2" ] || [[ "$2" == --* ]]; then
    echo "ERROR: $1 needs a value"
    usage
    exit 1
  fi
}

while [ $# -ge 1 ]; do
  case "$1" in
    --ansible-navigator-config)
      require_value "$1" "$2"
      shift
      ANSIBLE_NAVIGATOR_CONFIG="$1"
      ;;
    --extra-args)
      if [ $# -lt 2 ]; then
        echo "ERROR: --extra-args needs a value"
        usage
        exit 1
      fi
      shift
      # Each value is split into words, like a shell would, but without file name globbing
      read -r -a VALUE_WORDS <<< "$1"
      EXTRA_ARGS+=("${VALUE_WORDS[@]}")
      ;;
    --help)
      usage
      exit 0
      ;;
    --inventory)
      require_value "$1" "$2"
      shift
      INVENTORY=$1
      ;;
    --limit)
      require_value "$1" "$2"
      shift
      LIMIT=$1
      ;;
    --no-check)
      CHECK=0
      ;;
    --no-diff)
      DIFF=0
      ;;
    --playbook)
      require_value "$1" "$2"
      shift
      PLAYBOOK=$1
      ;;
    --quiet)
      QUIET=1
      ;;
    *)
      echo "ERROR: unknown parameter \"$1\""
      usage
      exit 1
      ;;
  esac
  shift
done

[ -z "${PLAYBOOK}" ] && echo "ERROR: No playbook specified" && exit 1

if [ "$(pwd -P)" != "$(cd "${REPO_ROOT}" && pwd -P)" ] && [ ! -f ./ansible.cfg ]; then
  echo "ERROR: Run $(basename "$0") from the repository root (${REPO_ROOT}), or from a folder with its own ansible.cfg"
  exit 1
fi

if command -v ansible-navigator >/dev/null 2>&1; then
  echo "Using ansible-navigator..."
  export ANSIBLE_NAVIGATOR_CONFIG
  echo "ANSIBLE_NAVIGATOR_CONFIG=${ANSIBLE_NAVIGATOR_CONFIG}"
  # ansible-runner overrides ansible.cfg's callback_plugins, but appends to this variable
  CMD=(ansible-navigator run "${PLAYBOOK}" -m stdout --inventory "${INVENTORY}" --senv "ANSIBLE_CALLBACK_PLUGINS=${REPO_ROOT}/automation/ansible/callback_plugins" "${EXTRA_ARGS[@]}")
elif command -v ansible >/dev/null 2>&1; then
  echo "Using ansible-playbook..."
  CMD=(ansible-playbook --inventory "${INVENTORY}" "${PLAYBOOK}" "${EXTRA_ARGS[@]}")
else
  echo "ERROR: neither ansible-navigator nor ansible-playbook is available"
  exit 1
fi

[ "${CHECK}" -eq 1 ] && CMD+=(--check)
[ "${DIFF}" -eq 1 ] && CMD+=(--diff)
[ -n "${LIMIT}" ] && CMD+=(--limit "${LIMIT}")

if [ "${QUIET}" -eq 1 ]; then
  QUIET_ENV=(ANSIBLE_CALLBACKS_ENABLED=ansible.builtin.default ANSIBLE_DISPLAY_OK_HOSTS=false ANSIBLE_DISPLAY_SKIPPED_HOSTS=false)
  if [ "${CMD[0]}" = "ansible-navigator" ]; then
    for VAR in "${QUIET_ENV[@]}"; do
      CMD+=(--senv "${VAR}")
    done
  else
    export "${QUIET_ENV[@]}"
  fi
fi

# CMD="ansible-navigator exec -- ansible-config dump --only-change"
echo "Executing command: ${CMD[*]}"
if [ "${QUIET}" -eq 1 ]; then
  # Drops ansible-runner's encoded event data, colours, carriage returns and blank lines
  ESC=$'\033'
  CR=$'\r'
  "${CMD[@]}" 2>&1 | sed -E "s/${ESC}\[K[A-Za-z0-9+\/=]*${ESC}\[[0-9]+D${ESC}\[K//g; s/${ESC}\[[0-9;]*[mK]//g; s/${CR}//g; /^[[:space:]]*\$/d"
  exit "${PIPESTATUS[0]}"
fi
"${CMD[@]}"
