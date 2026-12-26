#!/usr/bin/env bats
# The SnapRAID textfile collector script, with a stub snapraid command
# covers: monitoring/metrics/textfile-collectors/snapraid-exporter/config/static/snapraid-prom.sh

load helpers

EXPORTER=monitoring/metrics/textfile-collectors/snapraid-exporter/config/static/snapraid-prom.sh

setup() {
  setup_fake_repo
  copy_into_repo "${EXPORTER}"
  SCRIPT="${FAKE_REPO}/${EXPORTER}"
  export TZ=UTC
  OUT="${BATS_TEST_TMPDIR}/textfiles/snapraid.prom"
  CONF="${BATS_TEST_TMPDIR}/omv-snapraid-test.conf"
  LOG="${BATS_TEST_TMPDIR}/snapraid.log"
  mkdir -p "$(dirname "${OUT}")"
  # Two content files: the newer one is the last sync
  printf '%s\n' "parity ${BATS_TEST_TMPDIR}/parity/snapraid.parity" \
    "content ${BATS_TEST_TMPDIR}/disk1/snapraid.content" "content ${BATS_TEST_TMPDIR}/disk2/snapraid.content" \
    "data d1 ${BATS_TEST_TMPDIR}/disk1/" > "${CONF}"
  mkdir -p "${BATS_TEST_TMPDIR}/disk1" "${BATS_TEST_TMPDIR}/disk2"
  touch -d '2026-12-18 22:40:00' "${BATS_TEST_TMPDIR}/disk1/snapraid.content"
  touch -d '2026-12-19 22:40:00' "${BATS_TEST_TMPDIR}/disk2/snapraid.content"
  # The job log: the last "Job ended" line counts
  printf '%s\n' '[2026-12-19 03:15:00] SnapRAID Job started.' '[2026-12-19 03:20:00] SnapRAID Job ended.' \
    '[2026-12-20 03:10:00] SnapRAID Job started.' '[2026-12-20 03:15:00] SnapRAID Job ended.' > "${LOG}"
}

# snapraid_status <exit code> <output line>...: a stub snapraid whose status run prints these lines
function snapraid_status() {
  local rc=$1
  shift
  printf '%s\n' "$@" > "${BATS_TEST_TMPDIR}/status"
  make_stub_script snapraid "cat '${BATS_TEST_TMPDIR}/status'; exit ${rc}"
}

# The metric lines of the output, in its order, once promtool's checks pass
function metrics() {
  assert_valid_metrics "${OUT}" || return 1
  grep -v '^#' "${OUT}"
}

GOOD_STATUS=('SnapRAID status report:' '' 'The oldest block was scrubbed 12 days ago, the median 5, the newest 0.' \
  '' 'No sync is in progress.' '45% of the array is not scrubbed.' 'No error detected.')
TAIL='snapraid_last_sync_timestamp_seconds 1797720000
snapraid_job_last_end_timestamp_seconds 1797736500'

# --- usage ---

@test "without an output file it prints the usage and fails" {
  run "${SCRIPT}"
  assert_failure
  assert_output --partial "Usage:"
}

@test "without a SnapRAID config it fails and writes nothing" {
  run "${SCRIPT}" "${OUT}" "${BATS_TEST_TMPDIR}/missing.conf" "${LOG}"
  assert_failure 1
  assert_output "ERROR: no SnapRAID config found"
  [ ! -e "${OUT}" ]
}

# --- status ---

@test "a good status gives the scrub ages in seconds, the unscrubbed share, no sync and no errors" {
  snapraid_status 0 "${GOOD_STATUS[@]}"
  run "${SCRIPT}" "${OUT}" "${CONF}" "${LOG}"
  assert_success
  assert_output ""
  assert_stub_calls "snapraid -c ${CONF} status"
  run metrics
  assert_output "snapraid_status_success 1
snapraid_scrub_oldest_age_seconds 1036800
snapraid_scrub_median_age_seconds 432000
snapraid_scrub_newest_age_seconds 0
snapraid_unscrubbed_percent 45
snapraid_sync_in_progress 0
snapraid_errors 0
${TAIL}"
  run grep -c '^# HELP ' "${OUT}"
  assert_output 9
  [ ! -e "${OUT}.tmp" ]
}

@test "errors and a running sync are counted" {
  snapraid_status 0 'The oldest block was scrubbed 3 days ago, the median 1, the newest 0.' \
    'A sync is in progress.' 'DANGER! In the array there are 7 errors!'
  run "${SCRIPT}" "${OUT}" "${CONF}" "${LOG}"
  assert_success
  run metrics
  assert_output "snapraid_status_success 1
snapraid_scrub_oldest_age_seconds 259200
snapraid_scrub_median_age_seconds 86400
snapraid_scrub_newest_age_seconds 0
snapraid_unscrubbed_percent 0
snapraid_sync_in_progress 1
snapraid_errors 7
${TAIL}"
}

@test "a status without a scrub line (a new array) leaves out the scrub ages" {
  snapraid_status 0 'No sync is in progress.' '100% of the array is not scrubbed.'
  run "${SCRIPT}" "${OUT}" "${CONF}" "${LOG}"
  assert_success
  run metrics
  assert_output "snapraid_status_success 1
snapraid_unscrubbed_percent 100
snapraid_sync_in_progress 0
snapraid_errors 0
${TAIL}"
}

# --- a failing status ---

@test "a failing status keeps the previous values and rewrites only the success flag, the last sync and the job end" {
  snapraid_status 0 "${GOOD_STATUS[@]}"
  "${SCRIPT}" "${OUT}" "${CONF}" "${LOG}"
  # A newer sync and job after the good run
  touch -d '2026-12-20 22:40:00' "${BATS_TEST_TMPDIR}/disk1/snapraid.content"
  echo '[2026-12-21 03:15:00] SnapRAID Job ended.' >> "${LOG}"
  snapraid_status 1 'Error: the content file is locked.'
  run "${SCRIPT}" "${OUT}" "${CONF}" "${LOG}"
  assert_success
  run metrics
  assert_output "snapraid_status_success 0
snapraid_scrub_oldest_age_seconds 1036800
snapraid_scrub_median_age_seconds 432000
snapraid_scrub_newest_age_seconds 0
snapraid_unscrubbed_percent 45
snapraid_sync_in_progress 0
snapraid_errors 0
snapraid_last_sync_timestamp_seconds 1797806400
snapraid_job_last_end_timestamp_seconds 1797822900"
  # Each HELP line once, so the file still parses
  run bash -c "grep '^# HELP ' '${OUT}' | sort | uniq -d"
  assert_output ""
}

@test "a failing status without a previous file writes only the success flag, the last sync and the job end" {
  snapraid_status 1 'Error: the content file is locked.'
  run "${SCRIPT}" "${OUT}" "${CONF}" "${LOG}"
  assert_success
  run metrics
  assert_output "snapraid_status_success 0
${TAIL}"
}

@test "without content files or a job log both timestamps are 0" {
  snapraid_status 0 "${GOOD_STATUS[@]}"
  rm "${BATS_TEST_TMPDIR}"/disk*/snapraid.content
  run "${SCRIPT}" "${OUT}" "${CONF}" "${BATS_TEST_TMPDIR}/missing.log"
  assert_success
  run bash -c "grep -E '^snapraid_[a-z_]+_timestamp_seconds ' '${OUT}'"
  assert_output "snapraid_last_sync_timestamp_seconds 0
snapraid_job_last_end_timestamp_seconds 0"
}
