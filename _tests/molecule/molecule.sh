#!/bin/bash

function usage() {
    echo "Usage: $0 [--changed <file>... | --list] [--keep] [--quiet] [<role or folder>...]"
    echo ""
    echo "Runs every Molecule scenario of the given projects (all of them by default) inside the Ansible execution"
    echo "environment, against systemd containers built from _tests/molecule/Dockerfile. A project is a role, named by its"
    echo "name, or any other folder with a molecule folder (one holding a plugin folder outside a role, or playbooks),"
    echo "named by its path from the repository root."
    echo ""
    echo "Options:"
    echo "  --changed     The arguments are changed files (relative to the repository root): test only the projects they belong"
    echo "                to and, for a role, the projects whose scenarios or the playbooks they import use it, or all of"
    echo "                them when the Molecule harness, ansible.cfg or the execution environment changed"
    echo "  --help        Display this help message"
    echo "  --keep        Run the scenarios one by one without removing their target, and stop at the first failed one,"
    echo "                so its target can be inspected; the next run removes it"
    echo "  --list        Only print which projects would be tested"
    echo "  --quiet       Leave out Ansible's ok and skipped hosts; changed and failed tasks, warnings and recaps stay"
}

CHANGED=0
KEEP=0
LIST=0
QUIET_ENV=()
ARGS=()
while [ $# -ge 1 ]; do
  case "$1" in
    --changed)
      CHANGED=1
      ;;
    --help)
      usage
      exit 0
      ;;
    --keep)
      KEEP=1
      ;;
    --list)
      LIST=1
      ;;
    --quiet)
      QUIET_ENV=(-e ANSIBLE_DISPLAY_OK_HOSTS=false -e ANSIBLE_DISPLAY_SKIPPED_HOSTS=false)
      ;;
    --*)
      echo "ERROR: unknown parameter \"$1\""
      usage
      exit 1
      ;;
    *)
      ARGS+=("$1")
      ;;
  esac
  shift
done

REPO_ROOT=$(git rev-parse --show-toplevel)

# A project is a folder with Molecule scenarios: a role, or any other folder (one holding a plugin folder outside a role, or playbooks).
# A role is named by its name, any other project by its path from the repository root (a top-level folder has no slash).
# project_dir <name>
function project_dir() {
  if [[ "$1" != */* && -d "${REPO_ROOT}/automation/ansible/roles/$1" ]]; then echo "automation/ansible/roles/$1"; else echo "$1"; fi
}
# The files a project's scenarios run: their own folder and the playbooks they import
# scenario_files <project>
function scenario_files() {
  local DIR LINE
  DIR="${REPO_ROOT}/$(project_dir "$1")/molecule"
  echo "${DIR}"
  grep -r -o -E 'import_playbook: +[^ ]+' "${DIR}" | while IFS= read -r LINE; do
    realpath -m "$(dirname "${LINE%%:import_playbook:*}")/${LINE##*import_playbook: }"
  done | sort -u
}
# The tested projects: every folder with a molecule folder of scenarios
ALL_PROJECTS=()
while IFS= read -r DIR; do
  [ -d "${REPO_ROOT}/${DIR}/molecule" ] || continue
  if [[ "${DIR}" == automation/ansible/roles/* ]]; then ALL_PROJECTS+=("${DIR##*/}"); else ALL_PROJECTS+=("${DIR}"); fi
done < <(git -C "${REPO_ROOT}" ls-files --cached --others --exclude-standard -- '*/molecule/*/molecule.yml' \
  | sed -E 's#/molecule/[^/]+/molecule\.yml$##' | sort -u)
# Every role of the repository has scenarios, a new one too, and so does every folder holding a plugin folder
# (*_plugins) outside a role; vendored roles are ignored by git, so they don't count
MISSING=()
while IFS= read -r DIR; do
  [ -d "${REPO_ROOT}/${DIR}" ] && [ ! -d "${REPO_ROOT}/${DIR}/molecule" ] && MISSING+=("${DIR}")
done < <(cd "${REPO_ROOT}" && {
  git ls-files --cached --others --exclude-standard -- automation/ansible/roles | cut -d/ -f1-4
  git ls-files --cached --others --exclude-standard -- '*_plugins/*' ':!automation/ansible/roles/**' \
    | sed -E 's#/[^/]+_plugins/.*$##'
} | sort -u)
if [ "${#MISSING[@]}" -gt 0 ]; then
  echo "ERROR: Roles or plugin folders without Molecule scenarios: ${MISSING[*]}"
  exit 1
fi

PROJECTS=()
if [ "${CHANGED}" -eq 1 ]; then
  declare -A SELECTED
  for FILE in "${ARGS[@]}"; do
    case "${FILE}" in
      _tests/molecule/*|automation/ansible/ansible-execution-environment/*|ansible.cfg)
        for PROJECT in "${ALL_PROJECTS[@]}"; do SELECTED[${PROJECT}]=1; done
        ;;
      automation/ansible/roles/*/*)
        CHANGED_ROLE=${FILE#automation/ansible/roles/}
        CHANGED_ROLE=${CHANGED_ROLE%%/*}
        # Its own scenarios, the scenarios that run it (in prepare, for example) and the ones importing a playbook
        # that does: `- <role>`, `- role: <role>` or include_role's `name: <role>`
        for PROJECT in "${ALL_PROJECTS[@]}"; do
          mapfile -t FILES < <(scenario_files "${PROJECT}")
          if [ "${PROJECT}" = "${CHANGED_ROLE}" ] \
              || grep -q -r -E "^\s*(- (role: )?|name: )${CHANGED_ROLE}\s*$" "${FILES[@]}" 2>/dev/null; then
            SELECTED[${PROJECT}]=1
          fi
        done
        ;;
      *)
        # A plugin outside a role, the scenarios themselves, a playbook next to the scenarios that import it, or a
        # file in a subfolder of a folder whose playbooks the scenarios import (its scripts and templates)
        for PROJECT in "${ALL_PROJECTS[@]}"; do
          [ "$(project_dir "${PROJECT}")" = "${PROJECT}" ] || continue
          [[ "${FILE}" == "${PROJECT}"/molecule/* || "${FILE}" =~ ^"${PROJECT}"/[^/]+_plugins/ ]] && SELECTED[${PROJECT}]=1
          [[ "${FILE}" == "${PROJECT}"/* && "${FILE}" != "${PROJECT}"/molecule/* ]] || continue
          REL=${FILE#"${PROJECT}"/}
          if [[ "${REL}" == */* ]]; then IMPORT="import_playbook: ../../"; else IMPORT="import_playbook: ../../${REL}"; fi
          grep -q -r -F "${IMPORT}" "${REPO_ROOT}/${PROJECT}/molecule" && SELECTED[${PROJECT}]=1
        done
        ;;
    esac
  done
  for PROJECT in "${ALL_PROJECTS[@]}"; do
    [ -n "${SELECTED[${PROJECT}]:-}" ] && PROJECTS+=("${PROJECT}")
  done
  if [ "${#PROJECTS[@]}" -eq 0 ]; then
    echo "INFO: No Molecule scenario covers the changed files"
    exit 0
  fi
elif [ "${#ARGS[@]}" -gt 0 ]; then
  for PROJECT in "${ARGS[@]}"; do
    if [ ! -d "${REPO_ROOT}/$(project_dir "${PROJECT}")/molecule" ]; then
      echo "ERROR: ${PROJECT} has no Molecule scenarios"
      exit 1
    fi
  done
  PROJECTS=("${ARGS[@]}")
else
  PROJECTS=("${ALL_PROJECTS[@]}")
fi

if [ "${LIST}" -eq 1 ]; then
  printf '%s\n' "${PROJECTS[@]}"
  exit 0
fi

# The targets are built locally, and rebuilt only when their Dockerfile changes (its hash is a label of the image)
DOCKERFILE="${REPO_ROOT}/_tests/molecule/Dockerfile"
DOCKERFILE_HASH=$(sha256sum "${DOCKERFILE}" | cut -c1-16)
# build_target <stage> <image> [<base image>]: the label holds the base image too, when it isn't the Dockerfile's own
function build_target() {
  local stage=$1 image=$2 base=${3:-} label old_image
  local build_args=()
  label="${DOCKERFILE_HASH}${base:+ ${base}}"
  [ -n "${base}" ] && build_args=(--build-arg "BASE_IMAGE=${base}")
  [ "$(docker image inspect -f '{{index .Config.Labels "homelab.dockerfile"}}' "${image}" 2>/dev/null)" = "${label}" ] && return 0
  old_image=$(docker image inspect -f '{{.Id}}' "${image}" 2>/dev/null)
  echo "INFO: Building ${image}..."
  if ! docker build -q --target "${stage}" "${build_args[@]}" --label "homelab.dockerfile=${label}" -t "${image}" - < "${DOCKERFILE}" > /dev/null; then
    echo "ERROR: Could not build ${image}"
    exit 1
  fi
  if [ -n "${old_image}" ] && [ "${old_image}" != "$(docker image inspect -f '{{.Id}}' "${image}")" ]; then
    docker rmi "${old_image}" > /dev/null 2>&1
  fi
}
build_target base homelab-molecule:testing
# The Docker target only when a selected project's scenarios use it
for PROJECT in "${PROJECTS[@]}"; do
  if grep -q -r -F homelab-molecule-docker:testing "${REPO_ROOT}/$(project_dir "${PROJECT}")/molecule"; then
    build_target docker homelab-molecule-docker:testing
    break
  fi
done
# The Debian target, for the scenarios of the Debian-only hosts, only when a selected project's scenarios use it
for PROJECT in "${PROJECTS[@]}"; do
  if grep -q -r -F homelab-molecule-debian:testing "${REPO_ROOT}/$(project_dir "${PROJECT}")/molecule"; then
    build_target base homelab-molecule-debian:testing debian:12
    break
  fi
done

# Molecule drives the host's Docker through its socket, as the socket's group
EE_IMAGE=$(yq '.ansible-navigator.execution-environment.image' "${REPO_ROOT}/.ansible-navigator.yaml")
DOCKER_GID=$(stat -c %g /var/run/docker.sock)
TTY=()
[ -t 1 ] && TTY=(-t)
FAILED=()
for PROJECT in "${PROJECTS[@]}"; do
  echo "INFO: Testing ${PROJECT}..."
  # molecule ARGS..., in the project's folder inside the execution environment
  function molecule_in_ee() {
    docker run --rm "${TTY[@]}" --user "$(id -u):$(id -g)" --group-add "${DOCKER_GID}" -e HOME=/tmp "${QUIET_ENV[@]}" \
      -v /var/run/docker.sock:/var/run/docker.sock -v "${REPO_ROOT}:/code" -w "/code/$(project_dir "${PROJECT}")" \
      --entrypoint molecule "${EE_IMAGE}" -c /code/_tests/molecule/config.yml "$@"
  }
  # molecule_checked ARGS...: molecule_in_ee, failing also when Ansible printed a warning, as every real run of the code
  # under test would print it too; only the warnings' first lines, as Ansible wraps a warning without marking its end
  function molecule_checked() {
    local log rc
    log=$(mktemp)
    molecule_in_ee "$@" 2>&1 | tee "${log}"
    rc=${PIPESTATUS[0]}
    if sed 's/\x1b\[[0-9;]*m//g' "${log}" | grep -q -E '^\[(DEPRECATION )?WARNING\]'; then
      echo "ERROR: Ansible printed warnings in ${PROJECT}'s scenarios:"
      sed 's/\x1b\[[0-9;]*m//g' "${log}" | grep -E '^\[(DEPRECATION )?WARNING\]' | head -5
      rc=1
    fi
    rm -f "${log}"
    return "${rc}"
  }
  if [ "${KEEP}" -eq 0 ]; then
    molecule_checked test --all || FAILED+=("${PROJECT}")
    continue
  fi
  # --destroy=never also skips the destroy each scenario starts with, so the scenarios run one by one here,
  # each after removing the previous one's target, and the run stops at the first failure
  for SCENARIO_DIR in "${REPO_ROOT}/$(project_dir "${PROJECT}")"/molecule/*/; do
    SCENARIO=$(basename "${SCENARIO_DIR}")
    molecule_in_ee destroy -s "${SCENARIO}" > /dev/null
    if ! molecule_checked test -s "${SCENARIO}" --destroy=never; then
      FAILED+=("${PROJECT}")
      echo "INFO: Kept the target of ${PROJECT}'s failed scenario ${SCENARIO}; look inside with: docker exec -it $(docker ps --filter label=owner=molecule --format '{{.Names}}' | head -n 1) bash"
      break 2
    fi
  done
done
if [ "${#FAILED[@]}" -gt 0 ]; then
  echo "ERROR: Molecule failed for: ${FAILED[*]}"
  exit 1
fi
echo "INFO: All scenarios passed for: ${PROJECTS[*]}"
