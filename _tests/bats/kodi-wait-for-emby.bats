#!/usr/bin/env bats
# The htpc host's Kodi launcher, which waits for Emby first, with stub docker, curl, jq, sleep and flatpak
# covers: basics/scripts/files/htpc/kodi-wait-for-emby.sh

load helpers

LAUNCHER=basics/scripts/files/htpc/kodi-wait-for-emby.sh
API_URL=http://localhost:8096/emby/System/Info/Public

setup() {
  setup_fake_repo
  copy_into_repo "${LAUNCHER}"
  SCRIPT="${FAKE_REPO}/${LAUNCHER}"
  make_stub docker 0 true
  make_stub curl 0 '{"LocalAddresses":["192.0.2.10"]}'
  make_stub jq
  make_stub sleep
  make_stub flatpak
}

# docker_running_after <n>: a docker stub whose container is running from its <n>th inspect on
function docker_running_after() {
  make_stub_script docker "
    COUNT=\$((\$(cat '${BATS_TEST_TMPDIR}/inspects' 2>/dev/null || echo 0) + 1))
    echo \"\${COUNT}\" > '${BATS_TEST_TMPDIR}/inspects'
    if [ \"\${COUNT}\" -ge $1 ]; then echo true; else echo false; fi"
}

@test "--help prints the usage" {
  run "${SCRIPT}" --help
  assert_success
  assert_output --partial "Usage:"
  assert_stub_not_called flatpak
}

@test "an unknown option is refused" {
  run "${SCRIPT}" --bogus
  assert_failure 1
  assert_output --partial 'ERROR: unknown parameter "--bogus"'
  assert_stub_not_called flatpak
}

@test "with Emby up it checks its API, waits a minute and launches Kodi" {
  run "${SCRIPT}"
  assert_success
  assert_output "Sleeping for a bit to get things settle...
Emby is ready. Launching Kodi..."
  assert_stub_calls \
    "docker inspect -f \\{\\{.State.Running\\}\\} emby" \
    "curl -fs --max-time 5 ${API_URL}" \
    "curl -fsS --max-time 5 ${API_URL}" \
    "jq -e .LocalAddresses" \
    "sleep 60" \
    "flatpak run --branch=stable --arch=x86_64 --command=kodi tv.kodi.Kodi --standalone -fs"
}

@test "it waits for the container to start" {
  docker_running_after 3
  run "${SCRIPT}"
  assert_success
  assert_line --index 0 "Waiting for Emby container to start..."
  assert_line --index 1 "Waiting for Emby container to start..."
  assert_line --index 2 "Sleeping for a bit to get things settle..."
  assert_stub_called "flatpak run --branch=stable --arch=x86_64 --command=kodi tv.kodi.Kodi --standalone -fs"
}

@test "a container that doesn't start within a minute fails without Kodi" {
  make_stub docker 0 false
  run "${SCRIPT}"
  assert_failure 1
  assert_line "ERROR: Timeout waiting for Emby container to start."
  run grep -c '^sleep 2$' "${STUB_LOG}"
  assert_output 30
  assert_stub_not_called curl
  assert_stub_not_called flatpak
}

@test "an API answer without LocalAddresses fails without Kodi" {
  make_stub jq 1
  run "${SCRIPT}"
  assert_failure 1
  assert_output "ERROR: Emby API returned unexpected response"
  assert_stub_not_called flatpak
}
