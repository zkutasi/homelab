#!/usr/bin/env bats
# The systemd-units textfile collector script, with a stub systemctl
# covers: monitoring/metrics/textfile-collectors/systemd-units-exporter/config/static/systemd-units-exporter.sh

load helpers

EXPORTER=monitoring/metrics/textfile-collectors/systemd-units-exporter/config/static/systemd-units-exporter.sh

setup() {
  setup_fake_repo
  copy_into_repo "${EXPORTER}"
  SCRIPT="${FAKE_REPO}/${EXPORTER}"
  OUT="${BATS_TEST_TMPDIR}/textfiles/systemd-units.prom"
  mkdir -p "$(dirname "${OUT}")"
  FAILED="${BATS_TEST_TMPDIR}/failed"
  ALL="${BATS_TEST_TMPDIR}/all"
  SHOW="${BATS_TEST_TMPDIR}/show"
  printf '%s\n' \
    'quotaon.service loaded failed failed Enable File System Quotas' \
    'systemd-fsck@dev-disk-by\x2duuid-1234.service loaded failed failed File System Check' > "${FAILED}"
  printf '%s\n' \
    'cron.service loaded active running Regular background program processing daemon' \
    'docker.service loaded active running Docker Application Container Engine' \
    'quotaon.service loaded failed failed Enable File System Quotas' \
    'systemd-fsck@dev-disk-by\x2duuid-1234.service loaded failed failed File System Check' > "${ALL}"
  # systemctl show prints the properties in its own order, not in the requested one
  printf '%s\n' \
    'Id=cron.service' 'NRestarts=0' '' \
    'NRestarts=12' 'Id=docker.service' '' \
    'Id=quotaon.service' 'NRestarts=3' '' \
    'Id=systemd-fsck@dev-disk-by\x2duuid-1234.service' 'NRestarts=0' > "${SHOW}"
  make_systemctl
}

# make_systemctl [failing sub-command]: a systemctl stub that answers from the files above
function make_systemctl() {
  make_stub_script systemctl "
    case \"\$1 \$*\" in
      '${1:-none} '*) exit 1 ;;
      *--state=failed*) cat '${FAILED}' ;;
      list-units*) cat '${ALL}' ;;
      show*) cat '${SHOW}' ;;
    esac"
}

# The metric lines of the output, in order, once promtool's checks pass
function metrics() {
  assert_valid_metrics "${OUT}" || return 1
  grep -v '^#' "${OUT}"
}

# --- usage ---

@test "without --output it prints the usage and fails" {
  run "${SCRIPT}"
  assert_failure 1
  assert_output --partial "Usage:"
}

@test "an unknown option is refused" {
  run "${SCRIPT}" --bogus
  assert_failure 1
  assert_output --partial "ERROR: Unknown parameter: --bogus"
}

# --- output ---

@test "it writes the failed services and the services restarted at least once, with escaped names" {
  run "${SCRIPT}" --output "${OUT}"
  assert_success
  assert_output ""
  run metrics
  assert_output 'node_systemd_unit_state{name="quotaon.service",state="failed",type="service"} 1
node_systemd_unit_state{name="systemd-fsck@dev-disk-by\\x2duuid-1234.service",state="failed",type="service"} 1
node_systemd_service_restart_total{name="docker.service"} 12
node_systemd_service_restart_total{name="quotaon.service"} 3'
  run grep -c '^# \(HELP\|TYPE\) ' "${OUT}"
  assert_output 4
  [ ! -e "${OUT}.tmp" ]
}

@test "it asks systemctl only for the listed services' Id and NRestarts" {
  run "${SCRIPT}" --output "${OUT}"
  assert_success
  assert_stub_called 'systemctl show -p Id -p NRestarts cron.service docker.service quotaon.service systemd-fsck@dev-disk-by\\x2duuid-1234.service'
}

@test "without failed services or restarts it writes only the descriptions" {
  : > "${FAILED}"
  printf '%s\n' 'Id=cron.service' 'NRestarts=0' > "${SHOW}"
  run "${SCRIPT}" --output "${OUT}"
  assert_success
  run metrics
  assert_output ""
}

@test "a systemd without NRestarts gives the failed services only" {
  printf '%s\n' 'Id=cron.service' 'NRestarts=' '' 'Id=quotaon.service' > "${SHOW}"
  run "${SCRIPT}" --output "${OUT}"
  assert_success
  run metrics
  assert_output 'node_systemd_unit_state{name="quotaon.service",state="failed",type="service"} 1
node_systemd_unit_state{name="systemd-fsck@dev-disk-by\\x2duuid-1234.service",state="failed",type="service"} 1'
}

@test "--ignore leaves the listed services out of the failed ones, but not out of the restart counts" {
  run "${SCRIPT}" --output "${OUT}" --ignore 'other.service,quotaon.service'
  assert_success
  run metrics
  assert_output 'node_systemd_unit_state{name="systemd-fsck@dev-disk-by\\x2duuid-1234.service",state="failed",type="service"} 1
node_systemd_service_restart_total{name="docker.service"} 12
node_systemd_service_restart_total{name="quotaon.service"} 3'
}

@test "--ignore matches whole service names only" {
  run "${SCRIPT}" --output "${OUT}" --ignore 'quotaon'
  assert_success
  run grep -c '^node_systemd_unit_state{' "${OUT}"
  assert_output 2
}

@test "without any service it doesn't call systemctl show" {
  : > "${FAILED}"
  : > "${ALL}"
  run "${SCRIPT}" --output "${OUT}"
  assert_success
  run grep -c '^systemctl show' "${STUB_LOG}"
  assert_output 0
}

# --- failures keep the last file ---

@test "a failing systemctl list-units fails the run and keeps the last file" {
  make_systemctl list-units
  echo old > "${OUT}"
  run "${SCRIPT}" --output "${OUT}"
  assert_failure 1
  assert_output --partial "ERROR: Listing the failed services failed"
  run cat "${OUT}"
  assert_output old
}

@test "a failing systemctl show fails the run and keeps the last file" {
  make_systemctl show
  echo old > "${OUT}"
  run "${SCRIPT}" --output "${OUT}"
  assert_failure 1
  assert_output --partial "ERROR: Reading the services' restart counts failed"
  run cat "${OUT}"
  assert_output old
  [ ! -e "${OUT}.tmp" ]
}
