#!/bin/bash

# The CRD schemas for kubeconform, from one commit of the CRDs-catalog
# renovate: datasource=git-refs depName=https://github.com/datreeio/CRDs-catalog currentValue=main
CRDS_CATALOG_COMMIT="784ec895547a36e548e6810b41f27baade3a0890"

function usage() {
    echo "Usage: $0 [--changed <file>...]"
    echo ""
    echo "Generates the private files of every Kubernetes App from each of its own test inventories"
    echo "(<App>/tests/inventories/<name>/hosts.yaml, after _tests/render/base-inventory.yaml), the way its"
    echo "generate-configuration.yaml does, each into a copy of the App's folder in a work folder, then renders each Helm"
    echo "or Kustomize App there through its own deploy-k8s.sh --template-output, for the cluster's Kubernetes version."
    echo "Then kubeconform -strict validates the renders and every App's extra manifests (CRD schemas from the pinned"
    echo "CRDs-catalog), and check-k8s-conventions.sh checks the Kubernetes App rules, minus allowlist-k8s.tsv."
    echo "Neither the repository nor any host or cluster is touched; chart and schema downloads need the network and are"
    echo "cached in ${HOME}/.cache/homelab-tests. Apps in skip-k8s.tsv are left out."
    echo "Every App needs a variables.yaml next to its README, and every variable its test inventories set must be declared"
    echo "in a variables file the App can reach."
    echo ""
    echo "Options:"
    echo "  --changed     The arguments are changed files (relative to the repository root): handle only the Apps they"
    echo "                belong to, or all of them when the render harness, a common-*.sh helper or the"
    echo "                Kubernetes version (kubernetes/k8s-install/kubespray/run-upgrade.sh) changed"
    echo "  --help        Display this help message"
    echo "  --keep        Keep the work folder (the App copies, the generated playbook and its log) for debugging"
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

# The Kubernetes Apps: every folder with a deploy-k8s.sh in the working tree, minus the skipped ones
mapfile -t APP_DIRS < <(cd "${REPO_ROOT}" && worktree_files '*/deploy-k8s.sh' ':!:_templates/**' ':!:_tests/**' | xargs -0 -r -n 1 dirname | sort)
declare -A SKIP
while IFS=$'\t' read -r APP_DIR REASON; do
  [[ -z "${APP_DIR}" || "${APP_DIR}" == \#* ]] && continue
  SKIP[${APP_DIR}]=${REASON}
done < "${RENDER_DIR}/skip-k8s.tsv"

# --changed: an App is selected when one of its own files changed, a file belonging to the deepest App folder that
# holds it (App folders can be nested, like kubernetes/ and the Apps below it); the harness, a helper or the
# Kubernetes version select all
FULL=1
declare -A CHANGED_APPS
if [ "${CHANGED}" -eq 1 ]; then
  FULL=0
  for FILE in "${CHANGED_FILES[@]}"; do
    case "${FILE}" in
      _tests/render/*|common-*.sh|ansible.cfg|kubernetes/k8s-install/kubespray/run-upgrade.sh)
        FULL=1
        ;;
      automation/ansible/variables.yaml|kubernetes/variables.yaml)
        FULL=1
        ;;
    esac
    OWNER=
    for APP_DIR in "${APP_DIRS[@]}"; do
      [[ "${FILE}" == "${APP_DIR}"/* && ${#APP_DIR} -gt ${#OWNER} ]] && OWNER=${APP_DIR}
      # A variables file selects every App that reaches it: below its folder, or taking variables from it
      [[ "${FILE}" == */variables.yaml ]] && affects "${FILE}" "${APP_DIR}" && CHANGED_APPS[${APP_DIR}]=1
    done
    [ -n "${OWNER}" ] && CHANGED_APPS[${OWNER}]=1
  done
fi
SELECTED=()
for APP_DIR in "${APP_DIRS[@]}"; do
  [ -n "${SKIP[${APP_DIR}]+set}" ] && continue
  [ "${FULL}" -eq 0 ] && [ -z "${CHANGED_APPS[${APP_DIR}]+set}" ] && continue
  SELECTED+=("${APP_DIR}")
done
if [ "${#SELECTED[@]}" -eq 0 ]; then
  echo "INFO: No Kubernetes App is affected by the changed files"
  exit 0
fi
echo "INFO: Handling ${#SELECTED[@]} Kubernetes App(s), ${#SKIP[@]} skipped (see _tests/render/skip-k8s.tsv)"

# An App with a generate playbook generates its files once per test inventory, after the base inventory, each in a
# copy of its own (scenarios/<App>/tests/inventories/<name>/ in the work folder), rendered and checked there; the
# Apps without one are rendered as they are, in one shared copy. Every variable a test inventory sets must be declared
# in a variables file the App reaches: the common levels' (an App can be both a Docker and a Kubernetes App, sharing
# its test inventories), its own and its parent folders'. An App without a variables file next to its README fails.
FAILED=0
SHARED=()
SCENARIOS=()
for APP_DIR in "${SELECTED[@]}"; do
  if ! declared "${APP_DIR}"; then
    echo "FAIL ${APP_DIR}: no variables.yaml next to its README (declare its variables, {} for none, then write a"
    echo "     typical case: ${APP_DIR}/tests/inventories/typical/hosts.yaml)"
    FAILED=1
    continue
  fi
  if [ ! -f "${REPO_ROOT}/${APP_DIR}/generate-configuration.yaml" ]; then
    SHARED+=("${APP_DIR}")
    continue
  fi
  mapfile -t INVENTORIES < <(test_inventories "${APP_DIR}")
  if [ "${#INVENTORIES[@]}" -eq 0 ]; then
    echo "FAIL ${APP_DIR}: it has a variables file, but no test inventory (write one by hand, a typical case first:"
    echo "     ${APP_DIR}/tests/inventories/typical/hosts.yaml)"
    FAILED=1
    continue
  fi
  mapfile -t FILES < <(variables_files "${APP_DIR}" "${BASE_LEVELS[@]}")
  mapfile -t RUNTIME < <(runtime_files "${APP_DIR}")
  for INVENTORY in "${INVENTORIES[@]}"; do
    LABEL="${APP_DIR}/tests/inventories/$(basename "$(dirname "${INVENTORY}")")"
    PROBLEM=$(inventory_problem "${INVENTORY}" "${FILES[@]}" "${RUNTIME[@]}")
    if [ -n "${PROBLEM}" ]; then
      echo "FAIL ${LABEL}: ${PROBLEM}"
      FAILED=1
      continue
    fi
    SCENARIOS+=("${LABEL}")
  done
done
if [ "${#SCENARIOS[@]}" -gt 0 ]; then
  PROBLEM=$(base_problem)
  if [ -n "${PROBLEM}" ]; then
    echo "FAIL _tests/render/base-inventory.yaml: ${PROBLEM}"
    FAILED=1
  fi
fi
# Nothing left to render: every selected App failed above
if [ $((${#SHARED[@]} + ${#SCENARIOS[@]})) -eq 0 ]; then
  exit "${FAILED}"
fi

WORK_DIR=$(mktemp -d)
if [ "${KEEP}" -eq 1 ]; then
  echo "INFO: Keeping the work folder ${WORK_DIR}"
else
  trap 'rm -rf "${WORK_DIR}"' EXIT
fi

# The work copy: the files of each App as they are in the working tree, committed or not (never the ignored real
# private files), plus the root helpers. Symlinks
# are copied as links, never followed, and the ones to the internal CA's certificate and key become dummy files, so
# the real CA key is never read.
mkdir -p "${WORK_DIR}/repo"
(cd "${REPO_ROOT}" && worktree_files "${SHARED[@]}" 'common-*.sh' | xargs -0 -r cp -P --parents -t "${WORK_DIR}/repo") || exit 1
# A test inventory's copy holds its App's own files (not those of the Apps nested in it, nor its tests) and the helpers
for LABEL in "${SCENARIOS[@]}"; do
  APP_DIR=${LABEL%%/tests/inventories/*}
  EXCLUDES=(":!:${APP_DIR}/tests/**")
  for NESTED in "${APP_DIRS[@]}"; do
    [[ "${NESTED}" == "${APP_DIR}"/* ]] && EXCLUDES+=(":!:${NESTED}/**")
  done
  mkdir -p "${WORK_DIR}/scenarios/${LABEL}/repo/.git" "${WORK_DIR}/scenarios/${LABEL}/out"
  (cd "${REPO_ROOT}" && worktree_files "${APP_DIR}" 'common-*.sh' "${EXCLUDES[@]}" \
    | xargs -0 -r cp -P --parents -t "${WORK_DIR}/scenarios/${LABEL}/repo") || exit 1
done
while IFS= read -r -d '' LINK; do
  if [[ "$(readlink "${LINK}")" == */security/certificates/certs/* ]]; then
    rm -f "${LINK}"
    echo "DUMMY $(basename "${LINK}") FOR THE RENDER TESTS" > "${LINK}"
  fi
done < <(find "${WORK_DIR}" -type l -print0)

# One playbook per App with a generate playbook, next to it in the copy, so that its relative paths (template
# sources, file lookups) resolve in the App's copied folder: the source and target of each of its template tasks
function generate_play() {
  export APP_DIR=$1 RENDER_REPO=$2
  yq -P '[{
      "name": "Generate " + strenv(APP_DIR),
      "hosts": "localhost",
      "gather_facts": false,
      "tasks": [{"ansible.builtin.include_tasks": "/code/_tests/render/generate-app.yaml",
        "vars": {"render_app_dir": strenv(APP_DIR), "render_repo": strenv(RENDER_REPO),
          "render_templates": [.[].tasks[] | select(has("ansible.builtin.template")) | .["ansible.builtin.template"] | {"src": .src, "dest": .dest}]}}]
    }]' "${REPO_ROOT}/${APP_DIR}/generate-configuration.yaml" > "${WORK_DIR}/${RENDER_REPO#/work/}/${APP_DIR}/render-generate.yaml"
  echo "- ansible.builtin.import_playbook: ${RENDER_REPO}/${APP_DIR}/render-generate.yaml"
}
# The last play of a generate playbook: the results and the internal domain (for the rule checks), into the given folder
function write_results_play() {
  sed "s|@ROOT@|$1|" << 'EOF'
- name: Write the results
  hosts: localhost
  gather_facts: false
  tasks:
    - name: Write the results
      ansible.builtin.copy:
        content: "{{ render_results | default({}) | to_json }}"
        dest: @ROOT@/results.json
        mode: "0644"
    - name: Write the internal domain, for the rule checks
      ansible.builtin.copy:
        content: "{{ kubernetes_internal_domain }}"
        dest: @ROOT@/internal-domain
        mode: "0644"
EOF
}
# The shared copy's Apps have nothing to generate: its run only writes the internal domain, from the base inventory
write_results_play /work > "${WORK_DIR}/generate.yaml"
: > "${WORK_DIR}/scenarios.list"
for LABEL in "${SCENARIOS[@]}"; do
  ROOT="/work/scenarios/${LABEL}"
  { generate_play "${LABEL%%/tests/inventories/*}" "${ROOT}/repo"; write_results_play "${ROOT}"; } \
    > "${WORK_DIR}/scenarios/${LABEL}/generate.yaml"
  # The App's run-time stand-ins (its own and its parent folders' tests/runtime.yaml), before the test inventory
  mapfile -t RUNTIME < <(runtime_files "${LABEL%%/tests/inventories/*}")
  if [ "${#RUNTIME[@]}" -gt 0 ]; then
    yq -o=json eval-all '. as $item ireduce ({}; . * $item) | {"all": {"vars": .}}' "${RUNTIME[@]}"
  else
    echo '{"all": {"vars": {}}}'
  fi > "${WORK_DIR}/scenarios/${LABEL}/runtime.json"
  printf '%s\n' "${LABEL}" >> "${WORK_DIR}/scenarios.list"
done

EE_IMAGE=$(yq '.ansible-navigator.execution-environment.image' "${REPO_ROOT}/.ansible-navigator.yaml")
DOCKER_RUN=(docker run --rm --user "$(id -u):$(id -g)" -e HOME=/tmp
  -e ANSIBLE_CONFIG=/code/ansible.cfg -e ANSIBLE_CALLBACKS_ENABLED=ansible.builtin.default
  -e ANSIBLE_LOCALHOST_WARNING=False -e ANSIBLE_INVENTORY_UNPARSED_WARNING=False
  -v "${REPO_ROOT}:/code:ro" -v "${WORK_DIR}:/work" -w /work)
EXTRA_VARS='{"ansible_connection": "local", "ansible_python_interpreter": "{{ ansible_playbook_python }}", "ansible_become": false}'
# The shared copy's run (the internal domain only), and the test inventories' runs (one per CPU at a time, in one container), side by side
"${DOCKER_RUN[@]}" --entrypoint ansible-playbook "${EE_IMAGE}" \
    -i /code/_tests/render/base-inventory.yaml /work/generate.yaml -e "${EXTRA_VARS}" > "${WORK_DIR}/ansible.log" 2>&1 &
SHARED_PID=$!
if [ -s "${WORK_DIR}/scenarios.list" ]; then
  # shellcheck disable=SC2016
  "${DOCKER_RUN[@]}" -e EXTRA_VARS="${EXTRA_VARS}" --entrypoint sh "${EE_IMAGE}" -c '
    xargs -r -P "$(nproc)" -I {} sh -c "cd \"/work/scenarios/{}\" && ansible-playbook -i /code/_tests/render/base-inventory.yaml \
      -i runtime.json -i \"/code/{}/hosts.yaml\" generate.yaml -e \"\${EXTRA_VARS}\" > ansible.log 2>&1; echo \$? > rc" < /work/scenarios.list'
fi
wait "${SHARED_PID}"
ANSIBLE_RC=$?
if [ "${ANSIBLE_RC}" -ne 0 ] || [ ! -f "${WORK_DIR}/results.json" ]; then
  echo "ERROR: ansible-playbook failed (exit ${ANSIBLE_RC}):"
  tail -20 "${WORK_DIR}/ansible.log"
  exit 1
fi
# The name a copy's App is reported by: the App, or the test inventory it was generated from
function display() {
  if [ "$1" = . ]; then echo "$2"; else echo "${1#scenarios/}"; fi
}
ROOTS=(.)
for LABEL in "${SCENARIOS[@]}"; do
  if [ "$(cat "${WORK_DIR}/scenarios/${LABEL}/rc" 2>/dev/null)" != 0 ] || [ ! -f "${WORK_DIR}/scenarios/${LABEL}/results.json" ]; then
    echo "FAIL ${LABEL}: ansible-playbook failed:"
    tail -10 "${WORK_DIR}/scenarios/${LABEL}/ansible.log"
    FAILED=1
  else
    ROOTS+=("scenarios/${LABEL}")
  fi
done

# Write each App's generated files into its copy, at the generate playbook's own target paths
GENERATED=0
for ROOT in "${ROOTS[@]}"; do
  while IFS=$'\t' read -r APP_DIR KIND VALUE; do
    if [ "${KIND}" = "error" ]; then
      echo "FAIL $(display "${ROOT}" "${APP_DIR}"): generating: ${VALUE:0:400}"
      FAILED=1
      continue
    fi
    mkdir -p "$(dirname "${WORK_DIR}/${ROOT}/repo/${APP_DIR}/${VALUE}")"
    jq -r --arg app "${APP_DIR}" --arg dest "${VALUE}" '.[$app].files[$dest]' "${WORK_DIR}/${ROOT}/results.json" \
      > "${WORK_DIR}/${ROOT}/repo/${APP_DIR}/${VALUE}"
    GENERATED=$((GENERATED + 1))
  done < <(jq -r 'to_entries[] | .key as $app | if .value.error then [$app, "error", (.value.error | gsub("[\t\n]"; " "))]
      else (.value.files | keys[] | [$app, "file", .]) end | @tsv' "${WORK_DIR}/${ROOT}/results.json")
done

[ "${FAILED}" -eq 0 ] && echo "INFO: Generated ${GENERATED} private file(s) for ${#SCENARIOS[@]} test inventory(ies)"

# Render each Helm or Kustomize App through its own deploy-k8s.sh in the copy, for the cluster's Kubernetes version.
# Plain-manifest Apps have nothing to render: their files are checked as they are.
KUBE_VERSION=$(sed -n 's/^KUBE_VERSION="\(.*\)"$/\1/p' "${REPO_ROOT}/kubernetes/k8s-install/kubespray/run-upgrade.sh")
if [ -z "${KUBE_VERSION}" ]; then
  echo "ERROR: No KUBE_VERSION found in kubernetes/k8s-install/kubespray/run-upgrade.sh"
  exit 1
fi
# Helm's repositories and chart downloads, and the local charts' dependencies, are kept between runs
CACHE_DIR="${HOME}/.cache/homelab-tests"
mkdir -p "${CACHE_DIR}/helm/cache" "${CACHE_DIR}/helm/config" "${CACHE_DIR}/helm/data" "${CACHE_DIR}/chart-dependencies"
mkdir -p "${WORK_DIR}/repo/.git" "${WORK_DIR}/bin" "${WORK_DIR}/out"
# The wrappers only ask git for the repository root, which the bats tests' git stub answers
cp "${REPO_ROOT}/_tests/bats/stubs/git" "${WORK_DIR}/bin/git"
for ROOT in "${ROOTS[@]}"; do
  if [ "${ROOT}" = . ]; then APPS=("${SHARED[@]}"); else APPS=("${ROOT#scenarios/}"); APPS=("${APPS[0]%%/tests/inventories/*}"); fi
  for APP_DIR in "${APPS[@]}"; do
    REPO="${WORK_DIR}/${ROOT}/repo"
    WRAPPER="${REPO}/${APP_DIR}/deploy-k8s.sh"
    if grep -q 'common-deploy-helm.sh' "${WRAPPER}"; then
      echo "${ROOT} ${APP_DIR} --template-output /work/${ROOT}/out/${APP_DIR//\//_}.yaml --kube-version ${KUBE_VERSION}"
    elif grep -q 'common-deploy-kustomize.sh' "${WRAPPER}"; then
      echo "${ROOT} ${APP_DIR} --template-output /work/${ROOT}/out/${APP_DIR//\//_}.yaml"
    fi
    # A local chart gets the dependencies of earlier runs, so it only downloads a new version
    if [ -f "${REPO}/${APP_DIR}/chart/Chart.yaml" ]; then
      mkdir -p "${REPO}/${APP_DIR}/chart/charts"
      while read -r DEPENDENCY; do
        [ -f "${CACHE_DIR}/chart-dependencies/${DEPENDENCY}" ] && cp "${CACHE_DIR}/chart-dependencies/${DEPENDENCY}" "${REPO}/${APP_DIR}/chart/charts/"
      done < <(yq '.dependencies[] | .name + "-" + .version + ".tgz"' "${REPO}/${APP_DIR}/chart/Chart.yaml")
    fi
  done
done > "${WORK_DIR}/render.list"
RENDERS=$(wc -l < "${WORK_DIR}/render.list")

# One container renders them all, a few at a time, with the host's own helm, kubectl, kustomize and yq. It uses the
# host's network, as the default bridge only has IPv4, whose connections out of the LAN fail at random (item 148).
docker run --rm --network host --user "$(id -u):$(id -g)" -e HOME=/tmp \
    -e HELM_CACHE_HOME=/cache/helm/cache -e HELM_CONFIG_HOME=/cache/helm/config -e HELM_DATA_HOME=/cache/helm/data \
    -v "${WORK_DIR}:/work" -v "${CACHE_DIR}:/cache" \
    -v "$(command -v helm):/usr/local/bin/helm:ro" -v "$(command -v kubectl):/usr/local/bin/kubectl:ro" \
    -v "$(command -v kustomize):/usr/local/bin/kustomize:ro" -v "$(command -v yq):/usr/local/bin/yq:ro" \
    -v "${WORK_DIR}/bin/git:/usr/local/bin/git:ro" \
    --entrypoint bash "${EE_IMAGE}" -c '
  xargs -r -P 4 -L 1 bash -c '"'"'
    root=$1 app=$2; shift 2
    log=/work/${root}/out/${app//\//_}.log
    (cd "/work/${root}/repo/${app}" && ./deploy-k8s.sh "$@") > "${log}" 2>&1
    echo $? > "${log%.log}.rc"'"'"' _ < /work/render.list'

while read -r ROOT APP_DIR _; do
  OUT="${WORK_DIR}/${ROOT}/out/${APP_DIR//\//_}"
  if [ "$(cat "${OUT}.rc" 2>/dev/null)" != "0" ]; then
    echo "FAIL $(display "${ROOT}" "${APP_DIR}"): rendering (exit $(cat "${OUT}.rc" 2>/dev/null || echo none)):"
    grep -E 'ERROR|Error|error' "${OUT}.log" | tail -3 | cut -c1-400
    FAILED=1
  elif ! grep -q '^kind:' "${OUT}.yaml" 2>/dev/null; then
    echo "FAIL $(display "${ROOT}" "${APP_DIR}"): rendering produced no Kubernetes object"
    FAILED=1
  fi
  # Keep the local chart's dependencies for the next run
  if [ -d "${WORK_DIR}/${ROOT}/repo/${APP_DIR}/chart/charts" ]; then
    find "${WORK_DIR}/${ROOT}/repo/${APP_DIR}/chart/charts" -maxdepth 1 -name '*.tgz' -exec cp -t "${CACHE_DIR}/chart-dependencies" {} +
  fi
done < "${WORK_DIR}/render.list"

[ "${FAILED}" -eq 0 ] && echo "INFO: Rendered ${RENDERS} Helm or Kustomize App(s) for Kubernetes ${KUBE_VERSION}"

# kubeconform -strict validates the renders and every App's extra manifests: the built-in objects against the
# schemas of the cluster's Kubernetes version (the non-standalone ones too, which hold CustomResourceDefinition), the
# custom resources against the pinned CRDs-catalog. A kind without a schema is an error. The schemas are cached.
for ROOT in "${ROOTS[@]}"; do
  find "${WORK_DIR}/${ROOT}/repo" -path '*/extra-manifests/*' -type f -name '*.yaml'
  find "${WORK_DIR}/${ROOT}/out" -name '*.yaml'
done | sed 's|/\./|/|' | sort > "${WORK_DIR}/manifests.list"
mkdir -p "${CACHE_DIR}/kubeconform"
sed 's|^'"${WORK_DIR}"'|/work|' "${WORK_DIR}/manifests.list" > "${WORK_DIR}/manifests-container.list"
docker run --rm --network host --user "$(id -u):$(id -g)" \
    -v "${WORK_DIR}:/work" -v "${CACHE_DIR}/kubeconform:/cache" \
    -v "$(command -v kubeconform):/usr/local/bin/kubeconform:ro" \
    --entrypoint bash "${EE_IMAGE}" -c 'xargs -a /work/manifests-container.list kubeconform -strict -summary -output json -n 4 \
      -kubernetes-version "$1" -cache /cache \
      -schema-location default \
      -schema-location "https://raw.githubusercontent.com/yannh/kubernetes-json-schema/master/{{.NormalizedKubernetesVersion}}/{{.ResourceKind}}{{.KindSuffix}}.json" \
      -schema-location "https://raw.githubusercontent.com/datreeio/CRDs-catalog/$2/{{.Group}}/{{.ResourceKind}}_{{.ResourceAPIVersion}}.json"' \
    _ "${KUBE_VERSION}" "${CRDS_CATALOG_COMMIT}" > "${WORK_DIR}/kubeconform.json" 2> "${WORK_DIR}/kubeconform.log"
if ! jq -e '.summary' "${WORK_DIR}/kubeconform.json" > /dev/null 2>&1; then
  echo "ERROR: kubeconform failed:"
  tail -5 "${WORK_DIR}/kubeconform.log"
  exit 1
fi
while IFS=$'\t' read -r FILE KIND NAME MSG; do
  echo "FAIL ${FILE}: ${KIND} ${NAME}: ${MSG}"
  FAILED=1
done < <(jq -r '.resources[] | select(.status != "statusValid" and .status != "statusEmpty")
    | [(.filename | sub("^/work/scenarios/(?<l>.*)/repo/"; "\\(.l): ") | sub("^/work/scenarios/(?<l>.*)/out/"; "\\(.l): render of ")
        | sub("^/work/repo/"; "") | sub("^/work/out/"; "render of ")), .kind, .name,
       (.msg | sub("^.*json#. - "; "") | .[0:300])] | @tsv' "${WORK_DIR}/kubeconform.json")
[ "${FAILED}" -eq 0 ] && echo "INFO: kubeconform: $(jq -r '.summary | "\(.valid) valid object(s), \(.invalid) invalid, \(.errors) error(s)"' "${WORK_DIR}/kubeconform.json") in $(wc -l < "${WORK_DIR}/manifests.list") file(s)"

# The Kubernetes App rules, minus the deviations accepted in allowlist-k8s.tsv
# Each copy is checked on its own (a test inventory's under its name); the allowlist names Apps
RULES_FAILED=0
for ROOT in "${ROOTS[@]}"; do
  if ! "${RENDER_DIR}/check-k8s-conventions.sh" "${WORK_DIR}/${ROOT}" "$(cat "${WORK_DIR}/${ROOT}/internal-domain")" \
      > "${WORK_DIR}/${ROOT}/rules.tsv"; then
    echo "ERROR: check-k8s-conventions.sh failed on $(display "${ROOT}" "the shared copy")"
    exit 1
  fi
  while IFS=$'\t' read -r APP REST; do
    printf '%s\t%s\t%s\n' "${APP}" "${REST}" "$(display "${ROOT}" "${APP}")"
  done < "${WORK_DIR}/${ROOT}/rules.tsv"
done > "${WORK_DIR}/violations.tsv"
grep -v '^#' "${RENDER_DIR}/allowlist-k8s.tsv" | cut -f1-3 | sort -u > "${WORK_DIR}/allowed.tsv"
while IFS=$'\t' read -r APP OBJECT RULE DETAIL SHOWN; do
  if ! grep -qxF "${APP}"$'\t'"${OBJECT}"$'\t'"${RULE}" "${WORK_DIR}/allowed.tsv"; then
    echo "FAIL ${SHOWN} / ${OBJECT}: ${RULE}: ${DETAIL}"
    RULES_FAILED=1
  fi
done < "${WORK_DIR}/violations.tsv"
# An entry that matches no violation any more (fixed, renamed or removed) only hides a future mistake
if [ "${FULL}" -eq 1 ]; then
  cut -f1-3 "${WORK_DIR}/violations.tsv" | sort -u > "${WORK_DIR}/found.tsv"
  while IFS=$'\t' read -r APP OBJECT RULE; do
    if [ -z "${SKIP[${APP}]+set}" ] && ! grep -qxF "${APP}"$'\t'"${OBJECT}"$'\t'"${RULE}" "${WORK_DIR}/found.tsv"; then
      echo "FAIL allowlist-k8s.tsv: ${APP} / ${OBJECT} / ${RULE} matches nothing any more, remove it"
      RULES_FAILED=1
    fi
  done < "${WORK_DIR}/allowed.tsv"
fi
[ "${RULES_FAILED}" -eq 0 ] && echo "INFO: All App(s) follow the Kubernetes App rules ($(wc -l < "${WORK_DIR}/allowed.tsv") accepted deviation(s))"
[ "${RULES_FAILED}" -eq 1 ] && FAILED=1
exit "${FAILED}"
