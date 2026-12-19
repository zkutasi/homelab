#!/usr/bin/env bats
# nebula-sync's sync-on-change.sh: starts the one-shot sync container only when what it copies changed on the primary
# Pi-hole since the last successful sync, or with --force, and keeps the last state when a sync or a read fails.
# covers: networking/adblocking/nebula-sync/config/static/scripts/sync-on-change.sh

load helpers

SCRIPT=networking/adblocking/nebula-sync/config/static/scripts/sync-on-change.sh

setup() {
  setup_fake_repo
  # The script keeps its state next to itself, as in the App's folder on the host
  copy_into_repo "${SCRIPT}"
  RUN="${FAKE_REPO}/${SCRIPT}"
  # The fake Pi-hole answers each read with the content of a file named after it; a read without its file fails, as
  # does starting the sync while START_FAILS exists
  PIHOLE="${BATS_TEST_TMPDIR}/pihole"
  mkdir -p "${PIHOLE}"
  echo "192.0.2.10 nas.example.com" > "${PIHOLE}/dns.hosts"
  echo "cname.example.com,nas.example.com" > "${PIHOLE}/dns.cnameRecords"
  echo "0|ads.example.com|1|" > "${PIHOLE}/sqlite3"
  make_stub_script docker "
    case \"\$1\" in
      exec)
        if [ \"\$4\" = sqlite3 ]; then READ=sqlite3; else READ=\$5; fi
        cat \"${PIHOLE}/\${READ}\" 2> /dev/null
        ;;
      start)
        [ ! -e \"${PIHOLE}/START_FAILS\" ]
        ;;
    esac"
}

# The calls of one run: the three reads, then the start of the sync container if it ran
function reads_then() {
  local start=$1
  local calls=(
    "docker exec pihole pihole-FTL --config dns.hosts"
    "docker exec pihole pihole-FTL --config dns.cnameRecords"
  )
  run grep -c -E '^docker exec pihole pihole-FTL sqlite3 -readonly /etc/pihole/gravity.db ' "${STUB_LOG}"
  assert_output 1
  run grep -v -E '^docker exec pihole pihole-FTL sqlite3 ' "${STUB_LOG}"
  [ "${start}" = start ] && calls+=("docker start --attach nebula-sync")
  assert_output "$(printf '%s\n' "${calls[@]}")"
}

function sync_once() {
  "${RUN}"
  : > "${STUB_LOG}"
}

@test "the first run syncs and keeps what it synced" {
  run "${RUN}"
  assert_success
  reads_then start
  assert [ -s "${FAKE_REPO}/${SCRIPT%/*}/last-synced.sha256" ]
}

@test "a run after an unchanged Pi-hole only reads" {
  sync_once
  run "${RUN}"
  assert_success
  reads_then none
}

@test "--force syncs although nothing changed" {
  sync_once
  run "${RUN}" --force
  assert_success
  reads_then start
}

@test "a change to any of the copied data syncs again" {
  local read
  sync_once
  for read in dns.hosts dns.cnameRecords sqlite3; do
    echo "changed" >> "${PIHOLE}/${read}"
    run "${RUN}"
    assert_success
    reads_then start
    : > "${STUB_LOG}"
  done
}

@test "a failed sync fails the run and keeps the old state, so the next run retries" {
  sync_once
  local state="${FAKE_REPO}/${SCRIPT%/*}/last-synced.sha256" before
  before=$(cat "${state}")
  echo "changed" >> "${PIHOLE}/dns.hosts"
  touch "${PIHOLE}/START_FAILS"
  run "${RUN}"
  assert_failure 1
  assert_equal "$(cat "${state}")" "${before}"
  rm "${PIHOLE}/START_FAILS"
  : > "${STUB_LOG}"
  run "${RUN}"
  assert_success
  reads_then start
}

@test "a Pi-hole that can't be read fails the run without syncing, whichever read fails" {
  local read
  sync_once
  for read in dns.hosts dns.cnameRecords sqlite3; do
    mv "${PIHOLE}/${read}" "${PIHOLE}/${read}.away"
    run "${RUN}" --force
    assert_failure 1
    assert_stub_not_called "docker start"
    mv "${PIHOLE}/${read}.away" "${PIHOLE}/${read}"
    : > "${STUB_LOG}"
  done
}

@test "DOCKER_CLI names the Docker CLI to call, as the cron job sets it" {
  make_stub_script other-docker 'exit 0'
  DOCKER_CLI="${STUB_DIR}/other-docker" run "${RUN}"
  assert_success
  assert_stub_called "other-docker start --attach nebula-sync"
  assert_stub_not_called docker
}
