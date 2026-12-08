#!/bin/bash

function usage() {
    echo "Usage: $0 [<common-ansible-run-playbook.sh options>]"
    echo ""
    echo "Runs the playbooks of the configurations that depend on the list of all Apps for real (the reverse proxy,"
    echo "the local DNS entries, the dashboard and the Gatus configuration), then redeploys Gatus if all of them succeeded."
    echo "All options but --help are passed on to each common-ansible-run-playbook.sh run, for example --quiet or --limit."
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

REPO_ROOT=$(git rev-parse --show-toplevel)
PLAYBOOKS=(
  networking/reverse-proxy/caddy/deploy-caddy.yaml
  networking/reverse-proxy/caddy/configure-caddy-pihole.yaml
  networking/adblocking/pihole/configure-pihole.yaml
  dashboard/app/homepage/configure-homepage.yaml
  monitoring/uptime/gatus/central/generate-configuration.yaml
)
FIRST_RC=0
for PLAYBOOK in "${PLAYBOOKS[@]}"; do
  "${REPO_ROOT}"/common-ansible-run-playbook.sh --playbook "${REPO_ROOT}/${PLAYBOOK}" --no-check "${EXTRA_PARAMS[@]}"
  RC=$?
  if [ "${RC}" -ne 0 ]; then
    echo "ERROR: ${PLAYBOOK} failed"
    [ "${FIRST_RC}" -eq 0 ] && FIRST_RC=${RC}
  fi
done
if [ "${FIRST_RC}" -ne 0 ]; then
  echo "ERROR: a config playbook failed, Gatus is not redeployed"
  exit "${FIRST_RC}"
fi

pushd "${REPO_ROOT}"/monitoring/uptime/gatus/central || exit 1
# Of the passed options only --quiet applies to the Gatus deployment too
GATUS_PARAMS=()
for PARAM in "${EXTRA_PARAMS[@]}"; do
  [ "${PARAM}" = "--quiet" ] && GATUS_PARAMS=(--quiet)
done
./deploy-k8s.sh "${GATUS_PARAMS[@]}"
RC=$?
popd || exit 1
exit "${RC}"
