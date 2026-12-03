#!/bin/bash

function usage() {
    echo "Usage: $0 [--quiet]"
    echo ""
    echo "Pings all Linux and Windows inventory hosts with Ansible."
    echo ""
    echo "Options:"
    echo "  --help    Display this help message"
    echo "  --quiet   Print one line per host instead of its full result"
}

QUIET_ARGS=()
FAILED=0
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

for group in linux windows; do
  echo "Pinging ${group} hosts..."

  ansible_module="ping"
  if [ "${group}" == "windows" ]; then
    ansible_module="ansible.windows.win_ping"
  fi

  CMD=(ansible --inventory homelab-ansible-inventory/inventory -m "${ansible_module}" --limit "${group}" "${QUIET_ARGS[@]}" all)
  if command -v ansible-navigator >/dev/null 2>&1; then
    echo "Using ansible-navigator..."
    REPO_ROOT=$(git rev-parse --show-toplevel)
    export ANSIBLE_NAVIGATOR_CONFIG="${REPO_ROOT}/.ansible-navigator.yaml"
    CMD=(ansible-navigator exec -- "${CMD[@]}")
  elif command -v ansible >/dev/null 2>&1; then
    echo "Using ansible..."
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
  [ "${RC}" -ne 0 ] && FAILED=1
done
exit "${FAILED}"
