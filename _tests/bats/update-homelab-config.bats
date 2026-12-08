#!/usr/bin/env bats
# update-homelab-config.sh: runs each config playbook for real through the playbook wrapper, then redeploys
# Gatus, but only if all of them succeeded (item 187)
# covers: update-homelab-config.sh

load helpers

PLAYBOOKS=(
  networking/reverse-proxy/caddy/deploy-caddy.yaml
  networking/reverse-proxy/caddy/configure-caddy-pihole.yaml
  networking/adblocking/pihole/configure-pihole.yaml
  dashboard/app/homepage/configure-homepage.yaml
  monitoring/uptime/gatus/central/generate-configuration.yaml
)

setup() {
  setup_fake_repo
  copy_into_repo update-homelab-config.sh
  SCRIPT="${FAKE_REPO}/update-homelab-config.sh"
  WRAPPER="${FAKE_REPO}/common-ansible-run-playbook.sh"
  GATUS_DIR="${FAKE_REPO}/monitoring/uptime/gatus/central"
  STUB_ENV_VARS="PWD" write_stub "${GATUS_DIR}/deploy-k8s.sh"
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

@test "every option but --help is passed on to each playbook run, and only --quiet to Gatus too" {
  write_stub "${WRAPPER}"
  run "${SCRIPT}" --quiet --limit pihole
  assert_success
  mapfile -t CALLS < <(wrapper_calls --quiet --limit pihole)
  assert_stub_calls "${CALLS[@]}" "deploy-k8s.sh --quiet" "PWD=${GATUS_DIR}"
}

@test "each config playbook runs for real in order, then Gatus is redeployed from its own folder" {
  write_stub "${WRAPPER}"
  run "${SCRIPT}"
  assert_success
  mapfile -t CALLS < <(wrapper_calls)
  assert_stub_calls "${CALLS[@]}" "deploy-k8s.sh" "PWD=${GATUS_DIR}"
}

@test "a failed playbook doesn't stop the others, but Gatus is skipped and the first failure's code is passed on" {
  fail_wrapper_for configure-caddy-pihole.yaml 3
  sed -i "s|^exit 0$|case \"\$*\" in *configure-homepage.yaml*) exit 4;; esac\nexit 0|" "${WRAPPER}"
  run "${SCRIPT}"
  assert_failure 3
  assert_output --partial "ERROR: networking/reverse-proxy/caddy/configure-caddy-pihole.yaml failed"
  assert_output --partial "ERROR: dashboard/app/homepage/configure-homepage.yaml failed"
  assert_output --partial "ERROR: a config playbook failed, Gatus is not redeployed"
  mapfile -t CALLS < <(wrapper_calls)
  assert_stub_calls "${CALLS[@]}"
}

@test "a failed Gatus deploy is reported through the exit code" {
  write_stub "${WRAPPER}"
  write_stub "${GATUS_DIR}/deploy-k8s.sh" 5
  run "${SCRIPT}"
  assert_failure 5
}

@test "it works from any folder of the repository" {
  write_stub "${WRAPPER}"
  mkdir -p "${FAKE_REPO}/somewhere/else"
  cd "${FAKE_REPO}/somewhere/else" || exit 1
  run "${SCRIPT}"
  assert_success
  assert_stub_called "PWD=${GATUS_DIR}"
}

@test "every listed playbook exists in the repository" {
  local playbook
  for playbook in $(sed -n '/^PLAYBOOKS=(/,/^)/{/^  /p}' "${REPO_ROOT}/update-homelab-config.sh"); do
    [ -f "${REPO_ROOT}/${playbook}" ] || fail "missing: ${playbook}"
  done
}
