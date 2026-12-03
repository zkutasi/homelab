#!/bin/bash

function usage() {
    echo "Usage: $0 [--quiet]"
    echo ""
    echo "Pings all kubespray inventory hosts with Ansible, using kubespray's ansible.cfg. Run it from its own folder."
    echo ""
    echo "Options:"
    echo "  --help    Display this help message"
    echo "  --quiet   Print one line per host instead of its full result"
}

QUIET_ARGS=()
ESC=$'\033'
CR=$'\r'

while [ $# -ge 1 ]; do
  case "$1" in
    --help)
      usage
      exit 0
      ;;
    --quiet)
      QUIET_ARGS=(--one-line)
      ;;
    *)
      echo "ERROR: unknown parameter \"$1\""
      usage
      exit 1
      ;;
  esac
  shift
done

SCRIPT_DIR=$(dirname "$(readlink -f "$0")")
if [ "${SCRIPT_DIR}" != "$(pwd -P)" ]; then
  echo "ERROR: Run $(basename "$0") from its own folder: ${SCRIPT_DIR}"
  exit 1
fi

if [ ! -f kubespray-repo/ansible.cfg ]; then
  echo "ERROR: No kubespray-repo folder here, clone it first (see README)"
  exit 1
fi

CMD=(ansible --inventory inventory/hosts.yaml -m ping "${QUIET_ARGS[@]}" all)
if command -v ansible-navigator >/dev/null 2>&1; then
  echo "Using ansible-navigator..."
  ANSIBLE_NAVIGATOR_CONFIG="$(git rev-parse --show-toplevel)/.ansible-navigator.yaml"
  export ANSIBLE_NAVIGATOR_CONFIG
  CMD=(ansible-navigator exec --set-environment-variable ANSIBLE_CONFIG="${PWD}/kubespray-repo/ansible.cfg" -- "${CMD[@]}")
elif command -v ansible >/dev/null 2>&1; then
  echo "Using ansible..."
  export ANSIBLE_CONFIG="${PWD}/kubespray-repo/ansible.cfg"
else
  echo "ERROR: neither ansible-navigator nor ansible is available"
  exit 1
fi

echo "Executing command: ${CMD[*]}"
if [ "${#QUIET_ARGS[@]}" -gt 0 ]; then
  # Drops ansible-runner's encoded event data, colours, carriage returns and blank lines, as common-ansible-run-playbook.sh does
  "${CMD[@]}" 2>&1 | sed -E "s/${ESC}\[K[A-Za-z0-9+\/=]*${ESC}\[[0-9]+D${ESC}\[K//g; s/${ESC}\[[0-9;]*[mK]//g; s/${CR}//g; /^[[:space:]]*\$/d"
  RC=${PIPESTATUS[0]}
else
  "${CMD[@]}"
  RC=$?
fi
exit "${RC}"
