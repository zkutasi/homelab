#!/bin/bash

function usage() {
    echo "Usage: $0 [<common-ansible-run-playbook.sh options>]"
    echo ""
    echo "Installs the Kubernetes cluster with kubespray's cluster.yml playbook. Run it from its own folder."
    echo "All options but --help are passed on to common-ansible-run-playbook.sh, for example --quiet or --limit."
}

EXTRA_PARAMS=()

while [ $# -ge 1 ]; do
  case "$1" in
    --help)
      usage
      exit 0
      ;;
    *)
      EXTRA_PARAMS+=("$1")
      ;;
  esac
  shift
done

SCRIPT_DIR=$(dirname "$(readlink -f "$0")")
if [ "${SCRIPT_DIR}" != "$(pwd -P)" ]; then
  echo "ERROR: Run $(basename "$0") from its own folder: ${SCRIPT_DIR}"
  exit 1
fi

CURRENT_DIR=${PWD}
REPO_ROOT=$(git rev-parse --show-toplevel)

if ! pushd kubespray-repo; then
  echo "ERROR: No kubespray-repo folder here, clone it first (see README)"
  exit 1
fi

"${REPO_ROOT}"/common-ansible-run-playbook.sh \
    --ansible-navigator-config "${REPO_ROOT}"/.ansible-navigator.yaml \
    --inventory "${CURRENT_DIR}"/inventory/hosts.yaml \
    --playbook "${CURRENT_DIR}"/kubespray-repo/cluster.yml \
    --no-check \
    --extra-args "--become" \
    "${EXTRA_PARAMS[@]}"
RC=$?

popd || exit 1
exit "${RC}"
