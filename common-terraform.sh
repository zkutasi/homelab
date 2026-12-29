#!/bin/bash

# The script lives in the repository root
REPO_ROOT=$(dirname "$(readlink -f "$0")")
# The saved plan, in the project folder
PLAN_FILE=tfplan

function usage() {
    echo "Usage: $0 --command <init|plan|apply|destroy> --project <folder> [--vms-only] [<terraform options>]"
    echo ""
    echo "Runs a Terraform command in a project folder. Every file Terraform writes is readable by the owner only,"
    echo "as the state files hold secrets. All other options are passed on to terraform."
    echo ""
    echo "plan saves the plan as ${PLAN_FILE} in the project folder, and apply applies only that saved plan, then"
    echo "removes it: the apply does exactly what the reviewed plan showed."
    echo ""
    echo "Options:"
    echo "  --command <command>   The Terraform command: init, plan, apply or destroy (required)"
    echo "  --help                Display this help message"
    echo "  --project <folder>    The project folder, absolute or relative to the current folder (required)"
    echo "  --vms-only            With destroy: destroy only the project's Proxmox VMs, keeping its images and snippets"
}

function require_value() {
  if [ -z "$2" ] || [[ "$2" == --* ]]; then
    echo "ERROR: $1 needs a value"
    usage
    exit 1
  fi
}

COMMAND=
PROJECT=
VMS_ONLY=0
EXTRA_PARAMS=()

while [ $# -ge 1 ]; do
  case "$1" in
    --command)
      require_value "$1" "$2"
      shift
      COMMAND="$1"
      ;;
    --help)
      usage
      exit 0
      ;;
    --project)
      require_value "$1" "$2"
      shift
      PROJECT="$1"
      ;;
    --vms-only)
      VMS_ONLY=1
      ;;
    *)
      EXTRA_PARAMS+=("$1")
      ;;
  esac
  shift
done

case "${COMMAND}" in
  init|plan|apply|destroy)
    ;;
  "")
    echo "ERROR: --command is required"
    usage
    exit 1
    ;;
  *)
    echo "ERROR: unknown command \"${COMMAND}\", use init, plan, apply or destroy"
    usage
    exit 1
    ;;
esac

if [ -z "${PROJECT}" ]; then
  echo "ERROR: --project is required"
  usage
  exit 1
fi

if [ ! -d "${PROJECT}" ]; then
  echo "ERROR: No project folder ${PROJECT}"
  exit 1
fi

if [ "${VMS_ONLY}" -eq 1 ] && [ "${COMMAND}" != "destroy" ]; then
  echo "ERROR: --vms-only works only with --command destroy"
  usage
  exit 1
fi

# Without its variables file, Terraform would ask for every variable interactively
if [ "${COMMAND}" != "init" ] && [ ! -f "${PROJECT}/terraform.tfvars" ] && [ -f "${PROJECT}/terraform.tfvars_encrypted" ]; then
  echo "ERROR: ${PROJECT}/terraform.tfvars is missing, decrypt it first:" \
    "${REPO_ROOT}/security/secret-mgmt/age-sops/sops.sh --decrypt ${PROJECT}/terraform.tfvars_encrypted"
  exit 1
fi

# The state files hold secrets: the files Terraform writes are readable by the owner only
umask 077

if [ "${COMMAND}" == "apply" ] && [ ! -f "${PROJECT}/${PLAN_FILE}" ]; then
  echo "ERROR: No saved plan in ${PROJECT}, run --command plan first"
  exit 1
fi

TARGETS=()
if [ "${VMS_ONLY}" -eq 1 ]; then
  if ! STATE=$(terraform -chdir="${PROJECT}" state list); then
    echo "ERROR: Could not read the state of ${PROJECT}"
    exit 1
  fi
  # One target per VM resource, covering all its instances
  while read -r RESOURCE; do
    TARGETS+=("-target=${RESOURCE}")
  done < <(grep '^proxmox_virtual_environment_vm\.' <<< "${STATE}" | sed 's/\[.*//' | sort -u)
  if [ "${#TARGETS[@]}" -eq 0 ]; then
    echo "INFO: No VMs in the state of ${PROJECT}, nothing to destroy"
    exit 0
  fi
fi

case "${COMMAND}" in
  plan)
    terraform -chdir="${PROJECT}" plan -out="${PLAN_FILE}" "${EXTRA_PARAMS[@]}"
    ;;
  apply)
    # A plan is applied once: after a failed apply it is stale, and Terraform would refuse it anyway
    terraform -chdir="${PROJECT}" apply "${EXTRA_PARAMS[@]}" "${PLAN_FILE}"
    RC=$?
    rm -f "${PROJECT:?}/${PLAN_FILE}"
    exit "${RC}"
    ;;
  *)
    terraform -chdir="${PROJECT}" "${COMMAND}" "${TARGETS[@]}" "${EXTRA_PARAMS[@]}"
    ;;
esac
