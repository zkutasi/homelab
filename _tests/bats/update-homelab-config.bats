#!/usr/bin/env bats
# update-homelab-config.sh: runs each config playbook for real through the playbook wrapper, re-encrypts the
# changed private files, then redeploys the listed Kubernetes Apps, but only if all of that succeeded (item 187)
# covers: update-homelab-config.sh

load helpers

PLAYBOOKS=(
  networking/reverse-proxy/caddy/deploy-caddy.yaml
  networking/reverse-proxy/caddy/configure-caddy-pihole.yaml
  networking/adblocking/pihole/configure-pihole.yaml
  dashboard/app/homepage/configure-homepage.yaml
  monitoring/uptime/gatus/central/generate-configuration.yaml
)
KUBERNETES_APP=monitoring/uptime/gatus/central

setup() {
  setup_fake_repo
  copy_into_repo update-homelab-config.sh
  SCRIPT="${FAKE_REPO}/update-homelab-config.sh"
  WRAPPER="${FAKE_REPO}/common-ansible-run-playbook.sh"
  APP_DIR="${FAKE_REPO}/${KUBERNETES_APP}"
  SOPS="${FAKE_REPO}/security/secret-mgmt/age-sops/sops.sh"
  write_stub "${SOPS}"
  STUB_ENV_VARS="PWD" write_stub "${APP_DIR}/deploy-k8s.sh"
  cd "${FAKE_REPO}" || exit 1
}

# wrapper_calls <options>...: the wrapper's logged call for each playbook, in order
function wrapper_calls() {
  local playbook
  for playbook in "${PLAYBOOKS[@]}"; do
    printf '%s\n' "common-ansible-run-playbook.sh --playbook ${FAKE_REPO}/${playbook} --no-check$(printf ' %s' "$@")"
  done | sed 's/ $//'
}

# fail_wrapper_for <playbook> <exit code>: the wrapper stub fails for this playbook only
function fail_wrapper_for() {
  write_stub "${WRAPPER}"
  sed -i "s|^exit 0$|case \"\$*\" in *$1*) exit $2;; esac\nexit 0|" "${WRAPPER}"
}

@test "--help prints the usage and succeeds" {
  run "${SCRIPT}" --help
  assert_success
  assert_output --partial "Usage:"
}

@test "every option but --help is passed on to each playbook run, and only --quiet to the re-encryption and the Kubernetes deploys too" {
  write_stub "${WRAPPER}"
  run "${SCRIPT}" --quiet --limit pihole
  assert_success
  mapfile -t CALLS < <(wrapper_calls --quiet --limit pihole)
  assert_stub_calls "${CALLS[@]}" "sops.sh --reencrypt-all --quiet" "deploy-k8s.sh --quiet" "PWD=${APP_DIR}"
}

@test "each config playbook runs for real in order, then each Kubernetes App is redeployed from its own folder" {
  write_stub "${WRAPPER}"
  run "${SCRIPT}"
  assert_success
  mapfile -t CALLS < <(wrapper_calls)
  assert_stub_calls "${CALLS[@]}" "sops.sh --reencrypt-all" "deploy-k8s.sh" "PWD=${APP_DIR}"
}

@test "a failed playbook doesn't stop the others or the re-encryption, but no Kubernetes App is redeployed and the first failure's code is passed on" {
  fail_wrapper_for configure-caddy-pihole.yaml 3
  sed -i "s|^exit 0$|case \"\$*\" in *configure-homepage.yaml*) exit 4;; esac\nexit 0|" "${WRAPPER}"
  run "${SCRIPT}"
  assert_failure 3
  assert_output --partial "ERROR: networking/reverse-proxy/caddy/configure-caddy-pihole.yaml failed"
  assert_output --partial "ERROR: dashboard/app/homepage/configure-homepage.yaml failed"
  assert_output --partial "ERROR: a config playbook or the re-encryption failed, the Kubernetes Apps are not redeployed"
  mapfile -t CALLS < <(wrapper_calls)
  assert_stub_calls "${CALLS[@]}" "sops.sh --reencrypt-all"
}

@test "a failed re-encryption skips the Kubernetes deploys and passes its code on" {
  write_stub "${WRAPPER}"
  write_stub "${SOPS}" 6
  run "${SCRIPT}"
  assert_failure 6
  assert_output --partial "ERROR: re-encrypting the private files failed"
  assert_output --partial "ERROR: a config playbook or the re-encryption failed, the Kubernetes Apps are not redeployed"
  mapfile -t CALLS < <(wrapper_calls)
  assert_stub_calls "${CALLS[@]}" "sops.sh --reencrypt-all"
}

@test "a failed Kubernetes deploy doesn't stop the next one, and its code is passed on" {
  write_stub "${WRAPPER}"
  write_stub "${APP_DIR}/deploy-k8s.sh" 5
  STUB_ENV_VARS="PWD" write_stub "${FAKE_REPO}/other/app/deploy-k8s.sh"
  sed -i "s|^  ${KUBERNETES_APP}$|&\n  other/app|" "${SCRIPT}"
  run "${SCRIPT}"
  assert_failure 5
  assert_output --partial "ERROR: ${KUBERNETES_APP}/deploy-k8s.sh failed"
  assert_stub_called "PWD=${FAKE_REPO}/other/app"
}

@test "it works from any folder of the repository" {
  write_stub "${WRAPPER}"
  mkdir -p "${FAKE_REPO}/somewhere/else"
  cd "${FAKE_REPO}/somewhere/else" || exit 1
  run "${SCRIPT}"
  assert_success
  assert_stub_called "PWD=${APP_DIR}"
}

@test "every listed playbook exists in the repository" {
  local playbook
  for playbook in $(sed -n '/^PLAYBOOKS=(/,/^)/{/^  /p}' "${REPO_ROOT}/update-homelab-config.sh"); do
    [ -f "${REPO_ROOT}/${playbook}" ] || fail "missing: ${playbook}"
  done
}

@test "every listed Kubernetes App has a deploy-k8s.sh in the repository" {
  local app
  for app in $(sed -n '/^KUBERNETES_APPS=(/,/^)/{/^  /p}' "${REPO_ROOT}/update-homelab-config.sh"); do
    [ -x "${REPO_ROOT}/${app}/deploy-k8s.sh" ] || fail "missing: ${app}/deploy-k8s.sh"
  done
}
