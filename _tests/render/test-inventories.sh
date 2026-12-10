#!/bin/bash
# Sourced by render.sh and render-k8s.sh: the declared Apps (a variables.yaml next to their README) and their test
# inventories (<App>/tests/inventories/<name>/hosts.yaml, fixed and hand-maintained), loaded after the base inventory
# (_tests/render/base-inventory.yaml, the common levels' mandatory values). Needs REPO_ROOT.

# The variables files of the common levels: the base inventory may set what they declare
BASE_LEVELS=("${REPO_ROOT}/automation/ansible/variables.yaml" "${REPO_ROOT}/basics/docker/variables.yaml"
  "${REPO_ROOT}/kubernetes/variables.yaml")

# The folder of the README an App's folder belongs to: its own, or its nearest parent's
function readme_dir() {
  local DIR=$1
  while [ "${DIR}" != . ] && [ ! -f "${REPO_ROOT}/${DIR}/README.md" ]; do DIR=$(dirname "${DIR}"); done
  echo "${DIR}"
}
# Whether an App declares its variables: then it renders against its own test inventories
function declared() {
  [ -f "${REPO_ROOT}/$(readme_dir "$1")/variables.yaml" ]
}
# Whether a changed file is one the App's folder renders from: its own, a variables file of a parent folder, or the
# variables file of an App its own variables file takes variables from
function affects() {
  local FILE=$1 DIR=$2 OWN
  [[ "${FILE}" == "${DIR}"/* ]] && return 0
  [[ "${FILE}" == */variables.yaml ]] || return 1
  [[ "${DIR}/" == "$(dirname "${FILE}")"/* ]] && return 0
  OWN="${REPO_ROOT}/$(readme_dir "${DIR}")/variables.yaml"
  [ -f "${OWN}" ] && OWNER=$(dirname "${FILE}") yq -e '[.[] | select(.from == strenv(OWNER))] | length > 0' "${OWN}" > /dev/null 2>&1
}
# The test inventories of an App folder, one hosts.yaml per line
function test_inventories() {
  find "${REPO_ROOT}/$1/tests/inventories" -mindepth 2 -maxdepth 2 -name hosts.yaml 2>/dev/null | sort
}
# The variables files an App folder reaches: the given level files, then its own and its parent folders', the more
# specific ones last
function variables_files() {
  local DIR=$1 PARENT="" PART
  shift
  printf '%s\n' "$@"
  for PART in ${DIR//\// }; do
    PARENT=${PARENT:+${PARENT}/}${PART}
    [ -f "${REPO_ROOT}/${PARENT}/variables.yaml" ] && echo "${REPO_ROOT}/${PARENT}/variables.yaml"
  done
}
# The run-time stand-ins an App folder reaches: its own and its parent folders' tests/runtime.yaml, the more specific
# ones last. They stand in for values that other tasks fetch or register at run time, which a render run skips.
function runtime_files() {
  local DIR=$1 PARENT="" PART
  for PART in ${DIR//\// }; do
    PARENT=${PARENT:+${PARENT}/}${PART}
    [ -f "${REPO_ROOT}/${PARENT}/tests/runtime.yaml" ] && echo "${REPO_ROOT}/${PARENT}/tests/runtime.yaml"
  done
}
# The variable names an inventory sets, as host or group variables, in its file or its host_vars and group_vars folders.
# A dictionary also gives its keys as dotted names (an App's nested variables, e.g. app.port).
function inventory_names() {
  local FOLDER
  FOLDER=$(dirname "$1")
  # shellcheck disable=SC2016
  local NAMES='[.key] + [select(.value | tag == "!!map") | .key as $name | .value | keys | .[] | $name + "." + .] | .[]'
  {
    yq -r ".. | select(tag == \"!!map\" and (has(\"hosts\") or has(\"vars\")))
      | [(.hosts // {})[] | select(tag == \"!!map\") | to_entries | .[]] + [(.vars // {}) | to_entries | .[]] | .[]
      | ${NAMES}" "$1"
    find "${FOLDER}/host_vars" "${FOLDER}/group_vars" -type f \( -name '*.yaml' -o -name '*.yml' \) \
      -exec yq -r "to_entries | .[] | ${NAMES}" {} + 2>/dev/null
  } | sort -u
}
# The names of an inventory that none of the given variables files declares, comma-separated. A dictionary declared as
# a whole covers its keys; one that isn't stands for its keys, each declared by its dotted name.
function undeclared() {
  local INVENTORY=$1
  shift
  inventory_names "${INVENTORY}" | awk '
    NR == FNR { declared[$0] = 1; next }
    { names[$0] = 1; if (index($0, ".")) { split($0, part, "."); nested[part[1]] = 1 } }
    END {
      for (name in names) {
        split(name, part, ".")
        if (index(name, ".") ? !(part[1] in declared) && !(name in declared) : !(name in declared) && !(name in nested))
          print name
      }
    }' <(yq -r 'keys | .[]' "$@" | sort -u) - | sort | paste -sd ' ' | sed 's/ /, /g'
}
# What is wrong with the base inventory, if anything
function base_problem() {
  local UNDECLARED
  UNDECLARED=$(undeclared "${REPO_ROOT}/_tests/render/base-inventory.yaml" "${BASE_LEVELS[@]}")
  [ -z "${UNDECLARED}" ] || echo "sets variables the Ansible, Docker and Kubernetes levels don't declare: ${UNDECLARED}"
}
# What is wrong with a test inventory, if anything, given the variables files and run-time stand-ins its App reaches.
# It may also set the stand-ins of facts (_tests/render/facts.yaml) and run-time values, to vary them per case.
function inventory_problem() {
  local INVENTORY=$1 UNDECLARED CLASHES
  shift
  UNDECLARED=$(undeclared "${INVENTORY}" "$@" "${REPO_ROOT}/_tests/render/facts.yaml")
  if [ -n "${UNDECLARED}" ]; then
    echo "sets variables no variables file of the App declares: ${UNDECLARED}"
    return
  fi
  # Ansible drops a host that is named like a group, so it would render nowhere
  CLASHES=$(yq -r '[.. | select(tag == "!!map" and has("hosts")) | .hosts | keys | .[]] as $hosts
      | [.. | select(tag == "!!map") | to_entries[] | select((.value | tag) == "!!map")
          | select(.value | has("hosts") or has("children")) | .key] as $groups
      | $hosts - ($hosts - $groups) | unique | join(", ")' "${INVENTORY}")
  [ -z "${CLASHES}" ] || echo "hosts named like a group: ${CLASHES}"
}
