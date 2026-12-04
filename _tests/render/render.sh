#!/bin/bash

# renovate: datasource=docker depName=docker
DOCKER_CLI_VERSION="29.9.3-cli"

function usage() {
    echo "Usage: $0 [--changed <file>...]"
    echo ""
    echo "Renders every Docker App's docker-compose.yaml.j2 and config templates against each of its own test"
    echo "inventories (<App>/tests/inventories/<name>/hosts.yaml, fixed and hand-maintained), on every host its plays"
    echo "target there, after _tests/render/base-inventory.yaml (the common levels' mandatory values), without contacting"
    echo "any host, then checks the compose files. Every App needs a variables.yaml next to its README, and every"
    echo "variable its test inventories set must be declared in a variables file the App can reach."
    echo ""
    echo "Options:"
    echo "  --changed     The arguments are changed files (relative to the repository root): render only the Apps they belong"
    echo "                to, or all of them when the render harness or the docker-compose role changed"
    echo "  --help        Display this help message"
    echo "  --keep        Keep the work folder (rendered files, the generated playbook and its log) for debugging"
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

# One play per App, in a playbook of its own: its own vars and its hosts pattern, rendering what the role renders on
# every host it targets in the App's test inventories.
# A failure is written next to the output instead of failing the play, so the host stays in the later plays.
for PLAYBOOK in "${SELECTED[@]}"; do
  APP_DIR=$(dirname "${PLAYBOOK}")
  if ! declared "${APP_DIR}"; then
    undeclared_app "${APP_DIR}"
    continue
  fi
  DECLARED[${APP_DIR}]=1
  APP_DIR="${APP_DIR}" yq -o=json -I=0 '
    ([.[] | select(.roles[]? == "docker-compose")] + [.[] | select(.roles[]?.role? == "docker-compose")])[0] | {
      "name": "Render " + strenv(APP_DIR),
      "hosts": (.hosts | ((select(tag == "!!seq") | join(",")) // .)),
      "gather_facts": false,
      "vars": (.vars + {"render_app_dir": strenv(APP_DIR)}),
      "tasks": [{"ansible.builtin.include_tasks": "/code/_tests/render/render-app.yaml"}]
    }' "${REPO_ROOT}/${PLAYBOOK}" >> "${WORK_DIR}/plays-app-${APP_DIR//\//-}.jsonl"
done
# The other playbooks: every play with template tasks renders them with the play's and the task's vars, keyed by the
# template's path below config/templates
for PLAYBOOK in "${CONFIG_SELECTED[@]}"; do
  CONFIG_DIR=$(dirname "${PLAYBOOK}")
  if ! declared "${CONFIG_DIR}"; then
    undeclared_app "${CONFIG_DIR}"
    continue
  fi
  DECLARED[${CONFIG_DIR}]=1
  CONFIG_PLAYBOOK="${PLAYBOOK}" CONFIG_DIR="${CONFIG_DIR}" yq -o=json -I=0 '
    .[] | select([.tasks[]? | has("ansible.builtin.template")] | any) | {
      "name": "Render the templates of " + strenv(CONFIG_PLAYBOOK),
      "hosts": (.hosts | ((select(tag == "!!seq") | join(",")) // .)),
      "gather_facts": false,
      "vars": ((.vars // {}) + {"render_playbook": strenv(CONFIG_PLAYBOOK)}),
      "tasks": [{
        "block": [.tasks[] | select(has("ansible.builtin.template")) | .["ansible.builtin.template"].src as $src | {
          "name": "Render " + $src,
          "ansible.builtin.set_fact": {"render_results": "{{ render_results | default({}) | combine({render_playbook ~ (render_key_suffix | default(\"\")): {\"files\": {\""
            + ($src | sub("^config/templates/"; "") | sub("\\.j2$"; "")) + "\": lookup(\"ansible.builtin.template\", \"/code/"
            + strenv(CONFIG_DIR) + "/" + $src + "\", convert_data=False)}}}, recursive=True) }}"},
          "vars": (.vars // {})}],
        "rescue": [{"name": "Record the failure", "ansible.builtin.set_fact": {"render_results":
          "{{ render_results | default({}) | combine({render_playbook ~ (render_key_suffix | default(\"\")): {\"error\": ansible_failed_task.name ~ \": \" ~ (ansible_failed_result.msg | default(\"unknown error\"))}}) }}"}}]
      }]
    }' "${REPO_ROOT}/${PLAYBOOK}" >> "${WORK_DIR}/plays-app-${CONFIG_DIR//\//-}.jsonl"
done

# The runs: one per test inventory of the App (<App>/tests/inventories/<name>/hosts.yaml), a fixed,
# hand-maintained inventory that places hosts in groups and sets every value its case needs. The common levels'
# mandatory values come from _tests/render/base-inventory.yaml, loaded before it, so the test inventory can override
# them; facts and run-time values come from _tests/render/facts.yaml and runtime.yaml. Every variable an inventory
# sets must be declared in a variables file it can reach: the common levels' (Ansible, Docker, Kubernetes: an App can
# be both a Docker and a Kubernetes App, sharing its test inventories), a test inventory also its App's own and its
# parent folders'.
mkdir -p "${WORK_DIR}/declared" "${WORK_DIR}/runs"
yq -o=json eval-all '. as $item ireduce ({}; . * $item) | {"all": {"vars": .}}' "${RENDER_DIR}/facts.yaml" "${RENDER_DIR}/runtime.yaml" \
  > "${WORK_DIR}/declared/all.json"
EXPECTED_RENDERS=()
if [ "${#DECLARED[@]}" -gt 0 ]; then
  PROBLEM=$(base_problem)
  if [ -n "${PROBLEM}" ]; then
    echo "FAIL _tests/render/base-inventory.yaml: ${PROBLEM}"
    FAILED_RUNS=1
  fi
fi
for DIR in "${!DECLARED[@]}"; do
  mapfile -t INVENTORIES < <(test_inventories "${DIR}")
  if [ "${#INVENTORIES[@]}" -eq 0 ]; then
    echo "FAIL ${DIR}: it has a variables file, but no test inventory (write one by hand, a typical case first:"
    echo "     ${DIR}/tests/inventories/typical/hosts.yaml)"
    FAILED_RUNS=1
    continue
  fi
  mapfile -t FILES < <(variables_files "${DIR}" "${BASE_LEVELS[@]}")

  for INVENTORY in "${INVENTORIES[@]}"; do
    SCENARIO=$(basename "$(dirname "${INVENTORY}")")
    LABEL="${DIR}/tests/inventories/${SCENARIO}"
    PROBLEM=$(inventory_problem "${INVENTORY}" "${FILES[@]}")
    if [ -n "${PROBLEM}" ]; then
      echo "FAIL ${LABEL}: ${PROBLEM}"
      FAILED_RUNS=1
      continue
    fi
    RUN="${WORK_DIR}/runs/${LABEL//\//-}"
    mkdir -p "${RUN}"
    # The suffix that keys each host's results; the implicit localhost (a play on localhost) takes the all group's
    yq -o=json '[.. | select(tag == "!!map" and has("hosts")) | .hosts | keys | .[]] | unique' "${INVENTORY}" \
      | jq --arg scenario "${SCENARIO}" \
          '{"all": {"hosts": (map({(.): {"render_key_suffix": ("/tests/inventories/" + $scenario + "/" + .)}}) | add),
            "vars": {"render_key_suffix": ("/tests/inventories/" + $scenario + "/localhost")}}}' \
      > "${RUN}/keys.json"
    jq -s --arg run "/work/runs/${RUN##*/}" '. + [{
        "name": "Write every host'"'"'s results at once",
        "hosts": "localhost",
        "gather_facts": false,
        "tasks": [{"name": "Write the results", "ansible.builtin.copy": {
          "content": "{{ (groups[\"all\"] + [\"localhost\"]) | map(\"extract\", hostvars) | map(attribute=\"render_results\", default={}) | combine | to_json }}",
          "dest": ($run + "/results.json"), "mode": "0644"}}]
      }]' "${WORK_DIR}/plays-app-${DIR//\//-}.jsonl" | yq -P '.' > "${RUN}/render.yaml"
    printf '%s\n' "/code/${INVENTORY#"${REPO_ROOT}"/}" > "${RUN}/inventory"
    # Every playbook of the App must render on at least one host of the test inventory
    for PLAYBOOK in "${SELECTED[@]}" "${CONFIG_SELECTED[@]}"; do
      if [ "$(dirname "${PLAYBOOK}")" = "${DIR}" ]; then
        KEY=${DIR}
        [[ " ${CONFIG_SELECTED[*]} " == *" ${PLAYBOOK} "* ]] && KEY=${PLAYBOOK}
        EXPECTED_RENDERS+=("${KEY}/tests/inventories/${SCENARIO}/")
      fi
    done
  done
done

# The docker-compose role's defaults come from an inventory of their own, loaded first: the test inventories' values
# then win over them, as inventory values win over role defaults in a real run, and no role has to be evaluated
mkdir -p "${WORK_DIR}/defaults"
yq '{"all": {"vars": .}}' "${REPO_ROOT}/automation/ansible/roles/docker-compose/defaults/main.yaml" > "${WORK_DIR}/defaults/hosts.yaml"

EE_IMAGE=$(yq '.ansible-navigator.execution-environment.image' "${REPO_ROOT}/.ansible-navigator.yaml")
# Everything runs locally in the EE container; the extra vars beat the inventory's connection settings
echo '{"ansible_connection": "local", "ansible_python_interpreter": "{{ ansible_playbook_python }}", "ansible_become": false}' \
  > "${WORK_DIR}/extra-vars.json"
DOCKER_RUN=(docker run --rm --user "$(id -u):$(id -g)" -e HOME=/tmp
  -e ANSIBLE_CONFIG=/code/ansible.cfg -e ANSIBLE_CALLBACKS_ENABLED=ansible.builtin.default -e ANSIBLE_ROLES_PATH=/code/automation/ansible/roles
  -e ANSIBLE_LOCALHOST_WARNING=False -e ANSIBLE_INVENTORY_UNPARSED_WARNING=False
  -v "${REPO_ROOT}:/code:ro" -v "${WORK_DIR}:/work" -w /work)
# The Apps' runs, each against its own inventories only, one per CPU at a time in one container
function run_declared() {
  # shellcheck disable=SC2016
  "${DOCKER_RUN[@]}" --entrypoint sh "${EE_IMAGE}" -c '
    ls /work/runs | xargs -r -P "$(nproc)" -I {} sh -c "cd /work/runs/{} && ansible-playbook -i /work/defaults/hosts.yaml \
      -i /work/declared/all.json -i /code/_tests/render/base-inventory.yaml -i keys.json -i \$(cat inventory) render.yaml -e @/work/extra-vars.json \
      > ansible.log 2>&1; echo \$? > rc"'
}
[ -n "$(ls "${WORK_DIR}/runs")" ] && run_declared
for RUN in "${WORK_DIR}"/runs/*/; do
  [ -d "${RUN}" ] || continue
  if [ "$(cat "${RUN}/rc" 2>/dev/null)" != 0 ] || [ ! -f "${RUN}/results.json" ]; then
    echo "FAIL $(sed 's|^/code/||; s|/hosts.yaml$||' "${RUN}/inventory"): ansible-playbook failed:"
    tail -10 "${RUN}/ansible.log"
    FAILED_RUNS=1
  fi
done
cat "${WORK_DIR}"/runs/*/results.json 2>/dev/null | jq -s 'add // {}' > "${WORK_DIR}/results.json"
# A test inventory on which a playbook of its App targets no host renders nothing, and tests nothing
for PREFIX in "${EXPECTED_RENDERS[@]}"; do
  if ! jq -e --arg prefix "${PREFIX}" 'keys | any(startswith($prefix))' "${WORK_DIR}/results.json" > /dev/null; then
    echo "FAIL ${PREFIX%/}: no host of the test inventory is targeted, nothing rendered"
    FAILED_RUNS=1
  fi
done

# Split the results into the output folders in one jq pass of NUL-separated records: a failure, or a file's path and
# content. Apps: out/<App>/docker-compose.yaml, expected.json and config/<file>; the other playbooks:
# out/<playbook without .yaml>/config/<file>, once per host of each test inventory, into
# out/<App>/tests/inventories/<inventory>/<host>/.
FAILED=$(( ${UNCOVERED:-0} | FAILED_RUNS ))
# The renders, as they came: keyed by App or playbook, test inventory and host
TARGETS=$(jq 'keys | map(select(test("/tests/")) | {key: ., out: ("out/" + sub("[.]yaml/tests/"; "/tests/"))})' \
  "${WORK_DIR}/results.json")
while IFS= read -r -d '' KIND && IFS= read -r -d '' TARGET && IFS= read -r -d '' CONTENT; do
  if [ "${KIND}" = error ]; then
    echo "FAIL ${TARGET}: rendering: ${CONTENT:0:400}"
    FAILED=1
  else
    mkdir -p "$(dirname "${WORK_DIR}/${TARGET}")"
    printf '%s\n' "${CONTENT}" > "${WORK_DIR}/${TARGET}"
  fi
done < <(jq -j --argjson targets "${TARGETS}" '. as $results | $targets[] | . as $t
    | $results[$t.key] as $r
    | if $r.error then ["error", $t.key, $r.error]
      else (if $r.compose then ["file", $t.out + "/docker-compose.yaml", $r.compose],
              ["file", $t.out + "/expected.json", ($r.expected | tojson)] else empty end),
           ($r.files | to_entries[] | ["file", $t.out + "/config/" + .key, .value])
      end
    | map(. + "\u0000") | add' "${WORK_DIR}/results.json")

# The rendered config files in a format with a parser: YAML through yq, JSON through jq; the others stay unchecked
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
done < <(find "${WORK_DIR}/out" -path '*/config/*' -type f \( -name '*.yaml' -o -name '*.yml' -o -name '*.json' \) | sort)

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
