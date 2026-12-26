# shellcheck shell=bash
# Shared setup for the bats tests: the assertion libraries, a throwaway repository per test and stub commands.
# Load it with `load helpers` (or `load ../helpers` from a sub-folder) and call setup_fake_repo in setup().

bats_load_library bats-support
bats_load_library bats-assert

# The real repository, mounted read-only; scripts under test are copied from here into the fake repository
REPO_ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)

# Creates the fake repository (a folder with an empty .git marker) and puts the stub folder first on PATH,
# with the git stub in it. Stubs log their calls, one line each, into STUB_LOG.
function setup_fake_repo() {
  FAKE_REPO="${BATS_TEST_TMPDIR}/repo"
  STUB_DIR="${BATS_TEST_TMPDIR}/stubs"
  STUB_LOG="${BATS_TEST_TMPDIR}/stub-calls.log"
  mkdir -p "${FAKE_REPO}/.git" "${STUB_DIR}"
  : > "${STUB_LOG}"
  cp "${REPO_ROOT}/_tests/bats/stubs/git" "${STUB_DIR}/git"
  PATH="${STUB_DIR}:${PATH}"
}

# copy_into_repo <path>...: copies files of the real repository to the same paths in the fake one
function copy_into_repo() {
  local file
  for file in "$@"; do
    mkdir -p "${FAKE_REPO}/$(dirname "${file}")"
    cp -p "${REPO_ROOT}/${file}" "${FAKE_REPO}/${file}"
  done
}

# write_stub <path> [exit code] [output]: an executable that logs one line into STUB_LOG, its name followed by
# its arguments shell-quoted (so "two words" is logged as two\ words), prints the output (if any) and exits
# with the code (default 0). With STUB_ENV_VARS set to variable names, it also logs "NAME=value" (or
# "NAME unset") lines for them, after the call line.
function write_stub() {
  local path=$1 rc=${2:-0} output=${3:-} var
  mkdir -p "$(dirname "${path}")"
  {
    echo '#!/bin/bash'
    # One write per call, so stubs running at the same time (in a pipeline) don't mix their lines
    echo "STUB_LINE=\$(printf '%s' $(basename "${path}"); [ \$# -gt 0 ] && printf ' %q' \"\$@\"); echo \"\${STUB_LINE}\" >> \"${STUB_LOG}\""
    for var in ${STUB_ENV_VARS:-}; do
      echo "if [ -n \"\${${var}+set}\" ]; then echo \"${var}=\${${var}}\"; else echo \"${var} unset\"; fi >> \"${STUB_LOG}\""
    done
    [ -n "${output}" ] && printf 'echo %q\n' "${output}"
    echo "exit ${rc}"
  } > "${path}"
  chmod +x "${path}"
}

# make_stub <command> [exit code] [output]: a stub command on PATH
function make_stub() {
  write_stub "${STUB_DIR}/$1" "${2:-0}" "${3:-}"
}

# make_stub_script <command> <bash code>: a stub on PATH that logs its call like make_stub, then runs the code,
# which sees the call's arguments as "$@" (for stubs that answer differently per sub-command)
function make_stub_script() {
  local path="${STUB_DIR}/$1"
  {
    echo '#!/bin/bash'
    echo "STUB_LINE=\$(printf '%s' $1; [ \$# -gt 0 ] && printf ' %q' \"\$@\"); echo \"\${STUB_LINE}\" >> \"${STUB_LOG}\""
    printf '%s\n' "$2"
  } > "${path}"
  chmod +x "${path}"
}

# assert_valid_metrics <file>: the file passes promtool's checks of the Prometheus text format and of the metric
# naming conventions (base units, _total for counters, help texts); prints the findings otherwise
function assert_valid_metrics() {
  local findings
  if ! findings=$(promtool check metrics < "$1" 2>&1); then
    printf 'promtool check metrics fails on %s:\n%s\n' "$1" "${findings}"
    return 1
  fi
}

# assert_stub_calls <line>...: the stub log holds exactly these lines, in this order (and nothing else)
function assert_stub_calls() {
  run cat "${STUB_LOG}"
  assert_output "$(printf '%s\n' "$@")"
}

# assert_stub_called <line>: the stub log holds exactly this line
function assert_stub_called() {
  run grep -Fx -- "$1" "${STUB_LOG}"
  assert_success
}

# assert_stub_not_called <command>: no logged call of this command
function assert_stub_not_called() {
  run grep -E -- "^$1( |$)" "${STUB_LOG}"
  assert_failure
}
