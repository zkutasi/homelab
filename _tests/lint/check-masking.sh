#!/bin/bash

function usage() {
    echo "Usage: $0"
    echo ""
    echo "Runs the fixture playbook _tests/lint/masking/masking.yaml in the execution environment, with the repository's"
    echo "ansible.cfg (and so its masking stdout callback), with --diff and -v, and fails when:"
    echo "  - the run fails"
    echo "  - a secret value of the fixture (every one contains \"Unmasked\") shows in the output: a value learned from a"
    echo "    task's result, printed by debug or a failure, or a host-only key fact in a later play's diff"
    echo "  - a line of _tests/lint/masking/expected.txt is missing from the output, so a case didn't run as intended"
    echo ""
    echo "Options:"
    echo "  --help    Display this help message"
}

while [ $# -ge 1 ]; do
  case "$1" in
    --help)
      usage
      exit 0
      ;;
    *)
      echo "ERROR: Unknown parameter: $1"
      usage
      exit 1
      ;;
  esac
  shift
done

REPO_ROOT=$(git rev-parse --show-toplevel)
FIXTURE_DIR=_tests/lint/masking
EE_IMAGE=$(yq '.ansible-navigator.execution-environment.image' "${REPO_ROOT}/.ansible-navigator.yaml")
LOG=$(mktemp)
trap 'rm -f "${LOG}"' EXIT

FAILED=0
if ! docker run --rm --user "$(id -u):$(id -g)" -e HOME=/tmp \
    -e ANSIBLE_CONFIG=/code/ansible.cfg -e ANSIBLE_CALLBACKS_ENABLED=ansible.builtin.default \
    -e ANSIBLE_LOCALHOST_WARNING=False -v "${REPO_ROOT}:/code:ro" -w /code --entrypoint ansible-playbook "${EE_IMAGE}" \
    -i "${FIXTURE_DIR}/hosts.yaml" "${FIXTURE_DIR}/masking.yaml" --diff -v > "${LOG}" 2>&1; then
  echo "FAIL masking: the fixture playbook failed:"
  tail -20 "${LOG}"
  FAILED=1
fi
if grep -q 'Unmasked' "${LOG}"; then
  echo "FAIL masking: $(grep -c 'Unmasked' "${LOG}") output line(s) show a secret value of the fixture unmasked"
  FAILED=1
fi
while IFS= read -r LINE; do
  [ -z "${LINE}" ] && continue
  grep -q -F -e "${LINE}" "${LOG}" || { echo "FAIL masking: the output lacks the line: ${LINE}"; FAILED=1; }
done < "${REPO_ROOT}/${FIXTURE_DIR}/expected.txt"
[ "${FAILED}" -eq 0 ] && echo "INFO: The masking callback hid every secret of the fixture"
exit "${FAILED}"
