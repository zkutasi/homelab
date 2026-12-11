#!/bin/bash

function usage() {
    echo "Usage: $0 [<common-ansible-run-playbook.sh options>]"
    echo ""
    echo "Brings the configurations that depend on the list of all Apps up to date: runs their playbooks for real,"
    echo "re-encrypts every private file whose content changed (sops.sh --reencrypt-all, needs SOPS_AGE_KEY_FILE), then"
    echo "redeploys the Kubernetes Apps among them with their deploy-k8s.sh, if everything before succeeded."
    echo "All options but --help are passed on to each common-ansible-run-playbook.sh run, for example --quiet or --limit;"
    echo "--quiet is also passed on to sops.sh and each deploy-k8s.sh run."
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
# The playbooks of the configurations that depend on the list of all Apps, run in this order
PLAYBOOKS=(
  networking/reverse-proxy/caddy/deploy-caddy.yaml
  networking/reverse-proxy/caddy/configure-caddy-pihole.yaml
  networking/adblocking/pihole/configure-pihole.yaml
  dashboard/app/homepage/configure-homepage.yaml
  monitoring/uptime/gatus/central/generate-configuration.yaml
)
# The folders of the Kubernetes Apps among them, redeployed with their deploy-k8s.sh after the playbooks
KUBERNETES_APPS=(
  monitoring/uptime/gatus/central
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
# Of the passed options only --quiet applies to the re-encryption and the Kubernetes deployments too
QUIET_PARAMS=()
for PARAM in "${EXTRA_PARAMS[@]}"; do
  [ "${PARAM}" = "--quiet" ] && QUIET_PARAMS=(--quiet)
done
"${REPO_ROOT}"/security/secret-mgmt/age-sops/sops.sh --reencrypt-all "${QUIET_PARAMS[@]}"
RC=$?
if [ "${RC}" -ne 0 ]; then
  echo "ERROR: re-encrypting the private files failed"
  [ "${FIRST_RC}" -eq 0 ] && FIRST_RC=${RC}
fi
if [ "${FIRST_RC}" -ne 0 ]; then
  echo "ERROR: a config playbook or the re-encryption failed, the Kubernetes Apps are not redeployed"
  exit "${FIRST_RC}"
fi

for APP in "${KUBERNETES_APPS[@]}"; do
  pushd "${REPO_ROOT}/${APP}" || exit 1
  ./deploy-k8s.sh "${QUIET_PARAMS[@]}"
  RC=$?
  popd || exit 1
  if [ "${RC}" -ne 0 ]; then
    echo "ERROR: ${APP}/deploy-k8s.sh failed"
    [ "${FIRST_RC}" -eq 0 ] && FIRST_RC=${RC}
  fi
done
exit "${FIRST_RC}"
