#!/bin/bash

# renovate: datasource=docker depName=docker
DOCKER_CLI_VERSION="29.10.2-cli"
# renovate: datasource=docker depName=koalaman/shellcheck
SHELLCHECK_VERSION="v0.12.0"

function usage() {
    echo "Usage: $0 [--changed <file>...]"
    echo ""
    echo "Renders every Docker App's docker-compose.yaml.j2 and config templates against each of its own test"
    echo "inventories (<App>/tests/inventories/<name>/hosts.yaml, fixed and hand-maintained), by running its own playbooks"
    echo "locally with --tags render-test, on every host they target there, after _tests/render/base-inventory.yaml (the"
    echo "common levels' mandatory values), without contacting any host, then checks the compose files. Every App needs a"
    echo "variables.yaml next to its README, and every variable its test inventories set must be declared in a variables"
    echo "file the App can reach."
    echo "A test inventory with an expected-failure.txt next to its hosts.yaml is a negative case: it passes only when its"
    echo "run fails with the message the file holds."
    echo ""
    echo "Options:"
    echo "  --changed     The arguments are changed files (relative to the repository root): render only the Apps they belong"
    echo "                to, or all of them when the render harness or the docker-compose role changed"
    echo "  --help        Display this help message"
    echo "  --keep        Keep the work folder (rendered files, each run's playbook and log) for debugging"
}

CHANGED=0
CHANGED_FILES=()
KEEP=0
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
    --*)
      echo "ERROR: unknown parameter \"$1\""
      usage
      exit 1
      ;;
    *)
      CHANGED_FILES+=("$1")
      ;;
  esac
  shift
done
if [ "${CHANGED}" -eq 0 ] && [ "${#CHANGED_FILES[@]}" -gt 0 ]; then
  echo "ERROR: file arguments need --changed"
  usage
  exit 1
fi

REPO_ROOT=$(git rev-parse --show-toplevel)
RENDER_DIR="${REPO_ROOT}/_tests/render"
# shellcheck source=_tests/render/worktree-files.sh
source "${RENDER_DIR}/worktree-files.sh"

# shellcheck source=_tests/render/test-inventories.sh
source "${RENDER_DIR}/test-inventories.sh"

# The Docker Apps: every deploy playbook with a play using the docker-compose role (`- docker-compose`, or
# `- role: docker-compose` with options such as a `when`), committed or not, minus the skipped ones
mapfile -t PLAYBOOKS < <(cd "${REPO_ROOT}" && git grep --untracked -l -E '^\s+- (role: )?docker-compose$' -- '*deploy*.yaml' ':!:_templates/**' | sort)
declare -A SKIP
while IFS=$'\t' read -r APP_DIR REASON; do
  [[ -z "${APP_DIR}" || "${APP_DIR}" == \#* ]] && continue
  SKIP[${APP_DIR}]=${REASON}
done < "${RENDER_DIR}/skip.tsv"
# Other playbooks whose template tasks write an App's config, listed with what they write
mapfile -t CONFIG_PLAYBOOKS < <(grep -v '^#' "${RENDER_DIR}/playbooks.tsv" | cut -f1)

# --changed: an App is selected when one of its own files changed; the harness or the role select all of them
SELECTED=()
FULL=1
if [ "${CHANGED}" -eq 1 ]; then
  FULL=0
  for FILE in "${CHANGED_FILES[@]}"; do
    case "${FILE}" in
      _tests/render/*|automation/ansible/roles/docker-compose/*|ansible.cfg|automation/ansible/variables.yaml|basics/docker/variables.yaml)
        FULL=1
        ;;
    esac
  done
fi
for PLAYBOOK in "${PLAYBOOKS[@]}"; do
  APP_DIR=$(dirname "${PLAYBOOK}")
  [ -n "${SKIP[${APP_DIR}]+set}" ] && continue
  if [ "${FULL}" -eq 0 ]; then
    MATCH=0
    for FILE in "${CHANGED_FILES[@]}"; do
      affects "${FILE}" "${APP_DIR}" && MATCH=1
    done
    [ "${MATCH}" -eq 0 ] && continue
  fi
  SELECTED+=("${PLAYBOOK}")
done
# A full run covers every compose template: an App the selection above misses fails instead of passing unseen
if [ "${FULL}" -eq 1 ]; then
  declare -A COVERED
  for PLAYBOOK in "${PLAYBOOKS[@]}"; do COVERED[$(dirname "${PLAYBOOK}")]=1; done
  while read -r APP_DIR; do
    if [ -z "${COVERED[${APP_DIR}]+set}" ] && [ -z "${SKIP[${APP_DIR}]+set}" ]; then
      echo "FAIL ${APP_DIR}: has a docker-compose.yaml.j2, but no deploy playbook using the docker-compose role was found"
      UNCOVERED=1
    fi
  done < <(cd "${REPO_ROOT}" && worktree_files '*docker-compose.yaml.j2' ':!:_templates/**' ':!:_tests/**' | xargs -0 -r -n 1 dirname | sort -u)
fi
CONFIG_SELECTED=()
for PLAYBOOK in "${CONFIG_PLAYBOOKS[@]}"; do
  if [ "${FULL}" -eq 0 ]; then
    MATCH=0
    for FILE in "${CHANGED_FILES[@]}"; do
      affects "${FILE}" "$(dirname "${PLAYBOOK}")" && MATCH=1
    done
    [ "${MATCH}" -eq 0 ] && continue
  fi
  CONFIG_SELECTED+=("${PLAYBOOK}")
done
if [ $((${#SELECTED[@]} + ${#CONFIG_SELECTED[@]})) -eq 0 ]; then
  echo "INFO: No Docker App is affected by the changed files"
  exit 0
fi
echo "INFO: Rendering ${#SELECTED[@]} Docker App(s), ${#SKIP[@]} skipped (see _tests/render/skip.tsv)," \
  "and the templates of ${#CONFIG_SELECTED[@]} other playbook(s) (see _tests/render/playbooks.tsv)"

WORK_DIR=$(mktemp -d)
if [ "${KEEP}" -eq 1 ]; then
  echo "INFO: Keeping the work folder ${WORK_DIR}"
else
  trap 'rm -rf "${WORK_DIR}"' EXIT
fi
mkdir -p "${WORK_DIR}/out"

# The Apps' folders, each rendered against its own test inventories; an App without a variables file next to its
# README has none, and fails
declare -A DECLARED
FAILED_RUNS=0
function undeclared_app() {
  echo "FAIL $1: no variables.yaml next to its README (declare its variables, {} for none, then write a typical"
  echo "     case: $1/tests/inventories/typical/hosts.yaml)"
  FAILED_RUNS=1
}

# The runs: one per test inventory of each declared App (<App>/tests/inventories/<name>/hosts.yaml), a fixed,
# hand-maintained inventory that places hosts in groups and sets every value its case needs. Each run is the App's own
# playbooks as they are, with --tags render-test: the docker-compose role (and the other playbooks' tagged template
# tasks) only write their files, into out/<App>/tests/inventories/<name>/<host>/ as the host's docker_compose_rootdir,
# and nothing else runs. The common levels' mandatory values come from _tests/render/base-inventory.yaml and the
# facts from _tests/render/facts.yaml, loaded before the test inventory, so it can override them; values that other
# tasks fetch at run time come from the App's and its parent folders' tests/runtime.yaml. Every variable an inventory
# sets must be declared in a variables file it can reach: the common levels' (Ansible, Docker, Kubernetes: an App can
# be both a Docker and a Kubernetes App, sharing its test inventories), its App's own and its parent folders'.
declare -A PLAYBOOKS_OF
for PLAYBOOK in "${SELECTED[@]}" "${CONFIG_SELECTED[@]}"; do
  APP_DIR=$(dirname "${PLAYBOOK}")
  if ! declared "${APP_DIR}"; then
    [ -n "${DECLARED[${APP_DIR}]+set}" ] || undeclared_app "${APP_DIR}"
    DECLARED[${APP_DIR}]=0
    continue
  fi
  DECLARED[${APP_DIR}]=1
  PLAYBOOKS_OF[${APP_DIR}]+="${PLAYBOOK} "
done
mkdir -p "${WORK_DIR}/runs"
yq -o=json '{"all": {"vars": .}}' "${RENDER_DIR}/facts.yaml" > "${WORK_DIR}/facts.json"
if [ "${#PLAYBOOKS_OF[@]}" -gt 0 ]; then
  PROBLEM=$(base_problem)
  if [ -n "${PROBLEM}" ]; then
    echo "FAIL _tests/render/base-inventory.yaml: ${PROBLEM}"
    FAILED_RUNS=1
  fi
fi
for DIR in "${!PLAYBOOKS_OF[@]}"; do
  mapfile -t INVENTORIES < <(test_inventories "${DIR}")
  if [ "${#INVENTORIES[@]}" -eq 0 ]; then
    echo "FAIL ${DIR}: it has a variables file, but no test inventory (write one by hand, a typical case first:"
    echo "     ${DIR}/tests/inventories/typical/hosts.yaml)"
    FAILED_RUNS=1
    continue
  fi
  mapfile -t FILES < <(variables_files "${DIR}" "${BASE_LEVELS[@]}")
  mapfile -t RUNTIME < <(runtime_files "${DIR}")
  for INVENTORY in "${INVENTORIES[@]}"; do
    LABEL="${DIR}/tests/inventories/$(basename "$(dirname "${INVENTORY}")")"
    PROBLEM=$(inventory_problem "${INVENTORY}" "${FILES[@]}" "${RUNTIME[@]}")
    if [ -n "${PROBLEM}" ]; then
      echo "FAIL ${LABEL}: ${PROBLEM}"
      FAILED_RUNS=1
      continue
    fi
    RUN="${WORK_DIR}/runs/${LABEL//\//-}"
    mkdir -p "${RUN}" "${WORK_DIR}/out/${LABEL}/localhost"
    printf '%s\n' "${LABEL}" > "${RUN}/label"
    printf '%s\n' "/code/${INVENTORY#"${REPO_ROOT}"/}" > "${RUN}/inventory"
    # A negative case: the one message its run must fail with, next to its hosts.yaml
    EXPECTED_FAILURE="$(dirname "${INVENTORY}")/expected-failure.txt"
    [ -f "${EXPECTED_FAILURE}" ] && cp "${EXPECTED_FAILURE}" "${RUN}/expected-failure"
    # The App's run-time stand-ins, the more specific folders' last
    if [ "${#RUNTIME[@]}" -gt 0 ]; then
      yq -o=json eval-all '. as $item ireduce ({}; . * $item) | {"all": {"vars": .}}' "${RUNTIME[@]}"
    else
      echo '{"all": {"vars": {}}}'
    fi > "${RUN}/runtime.json"
    # Each host renders into its own folder: its docker_compose_rootdir, with the paths that other playbooks write
    # outside of it below it (the home folder made beforehand, as it always exists on a host), their files owned by the
    # running user, and no service restarted
    yq '[.. | select(tag == "!!map" and has("hosts")) | .hosts | select(tag == "!!map") | keys | .[]] | unique | .[]' \
      "${INVENTORY}" | while read -r HOST; do mkdir -p "${WORK_DIR}/out/${LABEL}/${HOST}/home"; done
    jq -n --arg out "/work/out/${LABEL}" '{"docker_compose_rootdir": ($out + "/{{ inventory_hostname }}"),
      "docker_config_dir": ($out + "/{{ inventory_hostname }}/etc/docker"),
      "scripts_dir": ($out + "/{{ inventory_hostname }}/home"),
      "docker_compose_set_owners": false, "docker_compose_start_stack": false,
      "docker_config_owner": "{{ omit }}", "docker_config_group": "{{ omit }}", "docker_restart_on_config_change": false,
      "scripts_ownership_user": "{{ omit }}", "scripts_ownership_group": "{{ omit }}",
      "etcd_backup_script_dir": ($out + "/{{ inventory_hostname }}/home"),
      "etcd_backup_cron_dir": ($out + "/{{ inventory_hostname }}/home"),
      "etcd_backup_owner": "{{ omit }}", "etcd_backup_group": "{{ omit }}",
      "termix_hosts_json": ($out + "/localhost/termix_hosts.json")}' > "${RUN}/out-vars.json"
    {
      for PLAYBOOK in ${PLAYBOOKS_OF[${DIR}]}; do
        echo "- ansible.builtin.import_playbook: /code/${PLAYBOOK}"
      done
    } > "${RUN}/render.yaml"
  done
done

EE_IMAGE=$(yq '.ansible-navigator.execution-environment.image' "${REPO_ROOT}/.ansible-navigator.yaml")
# The same variable-name pattern the masking callback uses
SECRET_NAME=$(sed -n 's/^SECRET_NAME = re.compile(r"\(.*\)", re.IGNORECASE)$/\1/p' "${REPO_ROOT}/automation/ansible/callback_plugins/masked_default.py")
# Everything runs locally in the EE container; the extra vars beat the inventory's connection settings
echo '{"ansible_connection": "local", "ansible_python_interpreter": "{{ ansible_playbook_python }}", "ansible_become": false,
  "ansible_remote_tmp": "/tmp/.ansible/tmp"}' \
  > "${WORK_DIR}/extra-vars.json"
DOCKER_RUN=(docker run --rm --user "$(id -u):$(id -g)" -e HOME=/tmp
  -e ANSIBLE_CONFIG=/code/ansible.cfg -e ANSIBLE_CALLBACKS_ENABLED=ansible.builtin.default -e ANSIBLE_ROLES_PATH=/code/automation/ansible/roles
  -e ANSIBLE_LOCALHOST_WARNING=False -e ANSIBLE_INVENTORY_UNPARSED_WARNING=False -e ANSIBLE_GATHERING=explicit
  -v "${REPO_ROOT}:/code:ro" -v "${WORK_DIR}:/work" -w /work)
# The runs, one per CPU at a time in one container; after each, ansible-inventory records every host's variables as
# Ansible resolves them from the same inventories, for the rule checks (the host's id)
function run_all() {
  # shellcheck disable=SC2016
  "${DOCKER_RUN[@]}" --entrypoint sh "${EE_IMAGE}" -c '
    ls /work/runs | xargs -r -P "$(nproc)" -I {} sh -c "R=/work/runs/{}; cd \$R \
      && INVENTORIES=\"-i /work/facts.json -i /code/_tests/render/base-inventory.yaml -i \$R/runtime.json -i \$(cat \$R/inventory)\" \
      && ansible-playbook \$INVENTORIES \$R/render.yaml --tags render-test --diff -e @/work/extra-vars.json -e @\$R/out-vars.json \
        > \$R/ansible.log 2>&1; echo \$? > \$R/rc; ansible-inventory \$INVENTORIES --list > \$R/hostvars.json 2>> \$R/ansible.log"'
}
[ -n "$(ls "${WORK_DIR}/runs")" ] && run_all
for RUN in "${WORK_DIR}"/runs/*/; do
  [ -d "${RUN}" ] || continue
  LABEL=$(cat "${RUN}/label")
  if [ -f "${RUN}/expected-failure" ]; then
    # Compared with runs of white space squeezed, as the YAML result format wraps long values
    MESSAGE=$(tr -s '[:space:]' ' ' < "${RUN}/expected-failure" | sed 's/ $//')
    if [ "$(cat "${RUN}/rc" 2>/dev/null)" = 0 ]; then
      echo "FAIL ${LABEL}: ansible-playbook passed, but must fail with: ${MESSAGE}"
      FAILED_RUNS=1
    elif ! tr -s '[:space:]' ' ' < "${RUN}/ansible.log" | grep -q -F -e "${MESSAGE}"; then
      echo "FAIL ${LABEL}: ansible-playbook failed, but not with: ${MESSAGE}"
      tail -10 "${RUN}/ansible.log"
      FAILED_RUNS=1
    fi
  elif [ "$(cat "${RUN}/rc" 2>/dev/null)" != 0 ]; then
    echo "FAIL ${LABEL}: ansible-playbook failed:"
    tail -10 "${RUN}/ansible.log"
    FAILED_RUNS=1
  # A test inventory on which no play of its App targets a host tests nothing
  elif awk '/^PLAY \[/ { plays++ } /^skipping: no hosts matched/ { unmatched++ }
            END { exit plays != unmatched }' "${RUN}/ansible.log"; then
    echo "FAIL ${LABEL}: no play of the App targets a host of the test inventory, nothing rendered"
    FAILED_RUNS=1
  fi
  # An Ansible warning shows on every real run of the playbook too (a lookup that finds nothing, a deprecated option)
  if grep -q -E '^\[(DEPRECATION )?WARNING\]' "${RUN}/ansible.log"; then
    # Their first lines only, as Ansible wraps a warning without marking where it ends; --keep keeps the whole log
    echo "FAIL ${LABEL}: ansible-playbook printed warnings:"
    grep -E '^\[(DEPRECATION )?WARNING\]' "${RUN}/ansible.log" | head -5
    FAILED_RUNS=1
  fi
  # The masking stdout callback (automation/ansible/callback_plugins/masked_default.py) hides the values of
  # secret-named variables in the run's output and diffs; a value it missed names its variable, never the value
  jq -r --arg pattern "${SECRET_NAME}" '._meta.hostvars[] | .. | objects | to_entries[] | select(.key | test($pattern; "i"))
    | .key as $name | .value | .. | strings | select(length >= 6 and (contains("{{") | not)) | [$name, .] | @tsv' \
    "${RUN}/hostvars.json" 2>/dev/null | sort -u | while IFS=$'\t' read -r NAME VALUE; do
      grep -q -F -e "${VALUE}" "${RUN}/ansible.log" && echo "FAIL ${LABEL}: the value of ${NAME} shows unmasked in the Ansible output"
    done > "${RUN}/unmasked"
  if [ -s "${RUN}/unmasked" ]; then
    cat "${RUN}/unmasked"
    FAILED_RUNS=1
  fi
done
find "${WORK_DIR}/out" -mindepth 1 -type d -empty -delete

# What the rule checks expect of each rendered compose file, next to it: the host's id (as its run's inventories
# resolve it), its docker_compose_rootdir as the run saw it, the project (the folder) and the images its App pins
FAILED=$(( ${UNCOVERED:-0} | FAILED_RUNS ))
while read -r COMPOSE; do
  PROJECT_DIR=$(dirname "${COMPOSE}")
  HOST_DIR=$(dirname "${PROJECT_DIR}")
  LABEL=${HOST_DIR#"${WORK_DIR}"/out/}
  LABEL=${LABEL%/*}
  APP_DIR=${LABEL%%/tests/inventories/*}
  IMAGES=$(cd "${REPO_ROOT}" && for PLAYBOOK in ${PLAYBOOKS_OF[${APP_DIR}]}; do yq -o=json '[.[].vars.requested_image_version // {}]' "${PLAYBOOK}"; done \
    | jq -s 'add | add // {}')
  jq --arg host "$(basename "${HOST_DIR}")" --arg rootdir "/work/${HOST_DIR#"${WORK_DIR}"/}" \
    --arg project "$(basename "${PROJECT_DIR}")" --argjson images "${IMAGES}" \
    '{id: (._meta.hostvars[$host].id // ""), rootdir: $rootdir, project: $project, images: $images}' \
    "${WORK_DIR}/runs/${LABEL//\//-}/hostvars.json" > "${PROJECT_DIR}/expected.json"
done < <(find "${WORK_DIR}/out" -name docker-compose.yaml | sort)

# The rendered config files in a format with a parser: YAML through yq, JSON through jq; the others stay unchecked, but
# for the shell scripts below
while read -r FILE; do
  case "${FILE}" in
    *.json) ERROR=$(jq empty "${FILE}" 2>&1) ;;
    *) ERROR=$(yq '.' "${FILE}" 2>&1 > /dev/null) ;;
  esac
  if [ -n "${ERROR}" ]; then
    REL=${FILE#"${WORK_DIR}"/}
    echo "FAIL ${REL#out/}: ${ERROR}" | head -3
    FAILED=1
  fi
done < <(find "${WORK_DIR}/out" -type f \( -name '*.yaml' -o -name '*.yml' -o -name '*.json' \) \
  ! -name docker-compose.yaml ! -name expected.json | sort)

# Every rendered shell script goes through shellcheck at warning level, like the static ones on commit, in one
# container
mapfile -t SCRIPTS < <(cd "${WORK_DIR}" && find out -type f -name '*.sh' | sort)
if [ "${#SCRIPTS[@]}" -gt 0 ] && ! docker run --rm --user "$(id -u):$(id -g)" -v "${WORK_DIR}:/work:ro" -w /work \
    "koalaman/shellcheck:${SHELLCHECK_VERSION}" --severity=warning --format=gcc "${SCRIPTS[@]}" > "${WORK_DIR}/shellcheck.log" 2>&1; then
  sed 's|^out/|FAIL |' "${WORK_DIR}/shellcheck.log"
  FAILED=1
fi

# docker compose config validates every rendered compose file, in one container, one file per CPU at a time
docker run --rm --user "$(id -u):$(id -g)" -v "${WORK_DIR}:/work" -w /work --entrypoint sh "docker:${DOCKER_CLI_VERSION}" -c '
  find out -name docker-compose.yaml | sort | xargs -r -n 1 -P "$(nproc)" sh -c '"'"'
    out=$(docker compose -f "$1" config --format json 2>&1) \
      && echo "${out}" > "${1%/*}/normalized.json" \
      || echo "FAIL ${1#out/}: docker compose config: ${out}" | head -3'"'"' _' \
  > "${WORK_DIR}/compose.log"
if [ -s "${WORK_DIR}/compose.log" ]; then
  cat "${WORK_DIR}/compose.log"
  FAILED=1
fi

# Docker refuses two containers with the same name on one host, so no two Apps may share a container_name (an App's
# renders on its test hosts count as the App once)
if [ "${FULL}" -eq 1 ]; then
  while read -r NORMALIZED; do
    APP=${NORMALIZED#"${WORK_DIR}"/out/}
    APP=${APP%/normalized.json}
    jq -r --arg app "${APP%%/tests/*}" '.services[] | select(.container_name) | [.container_name, $app] | @tsv' "${NORMALIZED}"
  done < <(find "${WORK_DIR}/out" -name normalized.json | sort) | sort -u \
    | awk -F '\t' '{ apps[$1] = apps[$1] " " $2; count[$1]++ }
        END { for (name in count) if (count[name] > 1) print "FAIL container_name " name " is used by:" apps[name] }' \
    > "${WORK_DIR}/duplicates.log"
  if [ -s "${WORK_DIR}/duplicates.log" ]; then
    cat "${WORK_DIR}/duplicates.log"
    FAILED=1
  fi
fi

# The README's Docker App rules, minus the deviations accepted in allowlist.tsv, which names Apps: an App's renders
# on its test hosts are matched by the App
"${RENDER_DIR}/check-conventions.sh" "${WORK_DIR}/out" > "${WORK_DIR}/violations.tsv"
grep -v '^#' "${RENDER_DIR}/allowlist.tsv" | cut -f1-3 | sort -u > "${WORK_DIR}/allowed.tsv"
while IFS=$'\t' read -r RENDER SERVICE RULE DETAIL; do
  if ! grep -qxF "${RENDER%%/tests/*}"$'\t'"${SERVICE}"$'\t'"${RULE}" "${WORK_DIR}/allowed.tsv"; then
    echo "FAIL ${RENDER} / ${SERVICE}: ${RULE}: ${DETAIL}"
    FAILED=1
  fi
done < "${WORK_DIR}/violations.tsv"
# An entry that matches no violation any more (fixed, renamed or removed) only hides a future mistake
if [ "${FULL}" -eq 1 ]; then
  cut -f1-3 "${WORK_DIR}/violations.tsv" | sed 's|/tests/[^\t]*\t|\t|' | sort -u > "${WORK_DIR}/found.tsv"
  while IFS=$'\t' read -r APP SERVICE RULE; do
    if [ -z "${SKIP[${APP}]+set}" ] && ! grep -qxF "${APP}"$'\t'"${SERVICE}"$'\t'"${RULE}" "${WORK_DIR}/found.tsv"; then
      echo "FAIL allowlist.tsv: ${APP} / ${SERVICE} / ${RULE} matches nothing any more, remove it"
      FAILED=1
    fi
  done < "${WORK_DIR}/allowed.tsv"
fi

[ "${FAILED}" -eq 0 ] && echo "INFO: All ${#SELECTED[@]} App(s) rendered, passed docker compose config and follow the Docker App rules"
exit "${FAILED}"
