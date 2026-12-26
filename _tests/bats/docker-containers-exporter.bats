#!/usr/bin/env bats
# The docker-containers textfile collector script, with a stub docker
# covers: monitoring/metrics/textfile-collectors/docker-containers-exporter/config/static/docker-containers-exporter.sh

load helpers

EXPORTER=monitoring/metrics/textfile-collectors/docker-containers-exporter/config/static/docker-containers-exporter.sh

setup() {
  setup_fake_repo
  copy_into_repo "${EXPORTER}"
  SCRIPT="${FAKE_REPO}/${EXPORTER}"
  OUT="${BATS_TEST_TMPDIR}/textfiles/docker-containers.prom"
  mkdir -p "$(dirname "${OUT}")"
  IDS="${BATS_TEST_TMPDIR}/ids"
  INSPECT="${BATS_TEST_TMPDIR}/inspect"
  printf '%s\n' aaa111 bbb222 ccc333 ddd444 > "${IDS}"
  printf '%s\n' \
    '/plex-mount-check|exited|no|0' \
    '/urbackup-client|exited|unless-stopped|137' \
    '/oneshot|exited||1' \
    '/nutify|restarting|unless-stopped|2' > "${INSPECT}"
  make_docker
}

# make_docker [failing sub-command]: a docker stub that answers from the files above
function make_docker() {
  make_stub_script docker "
    case \"\$1\" in
      ${1:-none}) exit 1 ;;
      ps) cat '${IDS}' ;;
      inspect) cat '${INSPECT}' ;;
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

@test "it writes every container that isn't running, an empty restart policy as no" {
  run "${SCRIPT}" --output "${OUT}"
  assert_success
  assert_output ""
  run metrics
  assert_output 'homelab_docker_container_not_running{name="plex-mount-check",state="exited",restart_policy="no",exit_code="0"} 1
homelab_docker_container_not_running{name="urbackup-client",state="exited",restart_policy="unless-stopped",exit_code="137"} 1
homelab_docker_container_not_running{name="oneshot",state="exited",restart_policy="no",exit_code="1"} 1
homelab_docker_container_not_running{name="nutify",state="restarting",restart_policy="unless-stopped",exit_code="2"} 1'
  run grep -c '^# \(HELP\|TYPE\) ' "${OUT}"
  assert_output 2
  [ ! -e "${OUT}.tmp" ]
}

@test "it lists every non-running state and inspects only those containers" {
  run "${SCRIPT}" --output "${OUT}"
  assert_success
  assert_stub_called 'docker ps --all --quiet --no-trunc --filter status=created --filter status=restarting --filter status=paused --filter status=exited --filter status=dead'
  assert_stub_called 'docker inspect --format \{\{.Name\}\}\|\{\{.State.Status\}\}\|\{\{.HostConfig.RestartPolicy.Name\}\}\|\{\{.State.ExitCode\}\} aaa111 bbb222 ccc333 ddd444'
}

@test "with every container running it writes only the description and inspects nothing" {
  : > "${IDS}"
  run "${SCRIPT}" --output "${OUT}"
  assert_success
  run metrics
  assert_output ""
  run grep -c '^docker inspect' "${STUB_LOG}"
  assert_output 0
}

# --- failures keep the last file ---

@test "a failing docker ps fails the run and keeps the last file" {
  make_docker ps
  echo old > "${OUT}"
  run "${SCRIPT}" --output "${OUT}"
  assert_failure 1
  assert_output --partial "ERROR: Listing the containers failed"
  run cat "${OUT}"
  assert_output old
}

@test "a failing docker inspect fails the run and keeps the last file" {
  make_docker inspect
  echo old > "${OUT}"
  run "${SCRIPT}" --output "${OUT}"
  assert_failure 1
  assert_output --partial "ERROR: Inspecting the containers failed"
  run cat "${OUT}"
  assert_output old
  [ ! -e "${OUT}.tmp" ]
}
