#!/bin/bash

function usage() {
    echo "Usage: $0 [<common-ansible-run-playbook.sh options>]"
    echo ""
    echo "Applies the homelab config playbook for real, then redeploys Gatus."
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

"$(git rev-parse --show-toplevel)"/common-ansible-run-playbook.sh \
    --playbook "$(git rev-parse --show-toplevel)"/update-homelab-config.yaml \
    --no-check \
    "${EXTRA_PARAMS[@]}"
RC=$?
if [ "${RC}" -ne 0 ]; then
  echo "ERROR: the config playbook failed, Gatus is not redeployed"
  exit "${RC}"
fi

pushd "$(git rev-parse --show-toplevel)"/monitoring/uptime/gatus/central || exit 1
# Of the passed options only --quiet applies to the Gatus deployment too
GATUS_PARAMS=()
for PARAM in "${EXTRA_PARAMS[@]}"; do
  [ "${PARAM}" = "--quiet" ] && GATUS_PARAMS=(--quiet)
done
./deploy-k8s.sh "${GATUS_PARAMS[@]}"
RC=$?
popd || exit 1
exit "${RC}"
