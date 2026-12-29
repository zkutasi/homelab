#!/bin/bash

# The test images' tool versions and their build
# shellcheck source=_tests/test-images.sh
source "$(dirname "$(readlink -f "$0")")/test-images.sh"

function usage() {
    echo "Usage: $0 <suite>... [--changed <file>... | --list] [<bats file or folder> | <role>...]"
    echo ""
    echo "Runs the named test suites in containers, in the order given (--all: every suite, fastest first). There is no"
    echo "default: name the suites. Every suite runs even when an earlier one failed; the run fails if any of them did."
    echo ""
    echo "Suites:"
    echo "  --all         All of the suites below: bats, pytest, renovate, rules, terraform, render, render-k8s, molecule,"
    echo "                lint"
    echo "  --bats        The bats tests of the given files or folders, or of all of _tests/bats; with --changed, only the"
    echo "                test files that cover the changed files (see the '# covers:' headers), all of them for a harness change"
    echo "  --lint        ansible-lint on the whole repository, inside the execution environment, the check that tasks"
    echo "                pass no secret to a module without no_log (_tests/lint/check-no-log.sh); with --changed, only"
    echo "                the changed YAML files, and the roles of changed role files with the playbooks that use them"
    echo "  --pytest      The pytest tests of the given files or folders, or of all of _tests/pytest, of the repository's"
    echo "                Python scripts; with --changed, only when a Python file or _tests/pytest/ changed"
    echo "  --molecule    The Molecule scenarios of the given roles and folders, or of all of them, in the execution"
    echo "                environment (_tests/molecule/molecule.sh); with --changed, only those the changed files affect"
    echo "  --render      Render the Docker Apps against their test inventories and check them (_tests/render/render.sh);"
    echo "                with --changed, only the Apps the changed files belong to"
    echo "  --render-k8s  Generate, render and validate the Kubernetes Apps against their test inventories"
    echo "                (_tests/render/render-k8s.sh); with --changed, only the Apps the changed files belong to"
    echo "  --renovate    Renovate's extract-only dry run on the fixtures, compared with _tests/renovate/expected.tsv, and"
    echo "                on the repository, where every line that looks like a version pin must be extracted"
    echo "                (_tests/renovate/check-coverage.sh); with --changed, the fixtures only when renovate.json or"
    echo "                _tests/renovate/ changed, the repository when a file that can hold a pin did"
    echo "  --rules       promtool's checks of the PrometheusRules (extra-manifests/prometheusrule*.yaml) and their unit"
    echo "                tests (<App>/tests/rules/*.test.yaml), with the pinned Prometheus image; with --changed,"
    echo "                only when a rule, a rule test or the pins (_tests/test-images.sh) changed"
    echo "  --terraform   terraform fmt -check, validate and test (the projects' tests/*.tftest.hcl, with mocked"
    echo "                providers), and tflint, on a copy of each Terraform project under automation/terraform without"
    echo "                its variables and state, with the pinned images; with --changed, only the projects whose files,"
    echo "                and all of them when the pins (_tests/test-images.sh) changed"
    echo ""
    echo "Options:"
    echo "  --changed     The arguments are changed files, relative to the repository root, as the commit hooks pass them,"
    echo "                for every named suite"
    echo "  --help        Display this help message"
    echo "  --keep        Keep what the tests leave for inspection: --molecule its targets (and it stops at the first failed"
    echo "                role), the renders their work folder"
    echo "  --list        Only print what would run (--bats and --molecule only)"
    echo ""
    echo "Test files or roles without --changed need a single suite, as they mean different things per suite."
}

ALL_SUITES=(bats pytest renovate rules terraform render render-k8s molecule lint)
SUITES=()
CHANGED=0
KEEP=0
LIST=0
TARGETS=()
while [ $# -ge 1 ]; do
  case "$1" in
    --help)
      usage
      exit 0
      ;;
    --all)
      SUITES+=("${ALL_SUITES[@]}")
      ;;
    --bats|--lint|--molecule|--pytest|--render|--render-k8s|--renovate|--rules|--terraform)
      SUITES+=("${1#--}")
      ;;
    --changed)
      CHANGED=1
      ;;
    --keep)
      KEEP=1
      ;;
    --list)
      LIST=1
      ;;
    --*)
      echo "ERROR: unknown parameter \"$1\""
      usage
      exit 1
      ;;
    *)
      TARGETS+=("$1")
      ;;
  esac
  shift
done
# Each suite once, at its first mention
mapfile -t SUITES < <(printf '%s\n' "${SUITES[@]}" | awk 'NF && !seen[$0]++')

REPO_ROOT=$(git rev-parse --show-toplevel)
TTY=()
[ -t 1 ] && TTY=(-t)

if [ "${#SUITES[@]}" -eq 0 ]; then
  echo "ERROR: name the suites to run: --bats, --lint, --molecule, --pytest, --render, --render-k8s, --renovate, --rules,"
  echo "       --terraform, or --all"
  usage
  exit 1
fi
if [ "${CHANGED}" -eq 0 ] && [ "${#TARGETS[@]}" -gt 0 ]; then
  if [ "${#SUITES[@]}" -gt 1 ]; then
    echo "ERROR: test files or roles need a single suite"
    usage
    exit 1
  fi
  if [[ " lint renovate rules render render-k8s terraform " == *" ${SUITES[0]} "* ]]; then
    echo "ERROR: --${SUITES[0]} takes no arguments without --changed"
    usage
    exit 1
  fi
fi
if [ "${LIST}" -eq 1 ] && printf '%s\n' "${SUITES[@]}" | grep -q -v -x -E 'bats|molecule'; then
  echo "ERROR: --list works with --bats and --molecule only"
  usage
  exit 1
fi

# Each suite runs in a subshell, so its exit and its cleanup trap stay its own

function suite_molecule() (
  # Compact like the other suites: changed and failed tasks and the recaps only
  OPTIONS=(--quiet)
  [ "${CHANGED}" -eq 1 ] && OPTIONS+=(--changed)
  [ "${LIST}" -eq 1 ] && OPTIONS+=(--list)
  [ "${KEEP}" -eq 1 ] && OPTIONS+=(--keep)
  exec "${REPO_ROOT}/_tests/molecule/molecule.sh" "${OPTIONS[@]}" "${TARGETS[@]}"
)

function suite_render() (
  OPTIONS=()
  [ "${KEEP}" -eq 1 ] && OPTIONS+=(--keep)
  if [ "${CHANGED}" -eq 1 ]; then
    exec "${REPO_ROOT}/_tests/render/render.sh" "${OPTIONS[@]}" --changed "${TARGETS[@]}"
  fi
  exec "${REPO_ROOT}/_tests/render/render.sh" "${OPTIONS[@]}"
)

function suite_render-k8s() (
  OPTIONS=()
  [ "${KEEP}" -eq 1 ] && OPTIONS+=(--keep)
  if [ "${CHANGED}" -eq 1 ]; then
    exec "${REPO_ROOT}/_tests/render/render-k8s.sh" "${OPTIONS[@]}" --changed "${TARGETS[@]}"
  fi
  exec "${REPO_ROOT}/_tests/render/render-k8s.sh" "${OPTIONS[@]}"
)

function suite_pytest() (
  if [ "${CHANGED}" -eq 1 ] && ! printf '%s\n' "${TARGETS[@]}" | grep -q -E '(\.py$|^_tests/pytest/)'; then
    echo "INFO: No Python file and nothing in _tests/pytest/ changed, nothing to test"
    exit 0
  fi
  # Test files are given relative to the caller's folder; inside the container the repository is /code
  CONTAINER_TARGETS=()
  if [ "${CHANGED}" -eq 0 ]; then
    for TARGET in "${TARGETS[@]}"; do
      if [ ! -e "${TARGET}" ]; then
        echo "ERROR: ${TARGET} not found"
        exit 1
      fi
      TARGET=$(realpath "${TARGET}")
      CONTAINER_TARGETS+=("/code/${TARGET#"${REPO_ROOT}"/}")
    done
  fi
  [ "${#CONTAINER_TARGETS[@]}" -eq 0 ] && CONTAINER_TARGETS=(/code/_tests/pytest)
  # The image is built locally, and rebuilt only when its Dockerfile or requirements change (their hash is a label)
  PYTEST_DIR="${REPO_ROOT}/_tests/pytest"
  IMAGE=homelab-pytest:testing
  IMAGE_HASH=$(cat "${PYTEST_DIR}/Dockerfile" "${PYTEST_DIR}/requirements.txt" | sha256sum | cut -c1-16)
  if [ "$(docker image inspect -f '{{index .Config.Labels "homelab.dockerfile"}}' "${IMAGE}" 2>/dev/null)" != "${IMAGE_HASH}" ]; then
    OLD_IMAGE=$(docker image inspect -f '{{.Id}}' "${IMAGE}" 2>/dev/null)
    echo "INFO: Building ${IMAGE}..."
    if ! docker build -q --label "homelab.dockerfile=${IMAGE_HASH}" -t "${IMAGE}" "${PYTEST_DIR}" > /dev/null; then
      echo "ERROR: Could not build ${IMAGE}"
      exit 1
    fi
    if [ -n "${OLD_IMAGE}" ] && [ "${OLD_IMAGE}" != "$(docker image inspect -f '{{.Id}}' "${IMAGE}")" ]; then
      docker rmi "${OLD_IMAGE}" > /dev/null 2>&1
    fi
  fi
  exec docker run --rm "${TTY[@]}" --user "$(id -u):$(id -g)" -e HOME=/tmp -v "${REPO_ROOT}:/code:ro" -w /code \
    "${IMAGE}" python -m pytest -q -p no:cacheprovider "${CONTAINER_TARGETS[@]}"
)

function suite_renovate() (
  # With changed files: the fixtures when the rules or their fixtures changed, like its commit hook, and the repository
  # when a file that can hold a pin did
  FIXTURES=1
  COVERAGE=1
  if [ "${CHANGED}" -eq 1 ]; then
    printf '%s\n' "${TARGETS[@]}" | grep -q -E '^(renovate\.json|_tests/renovate/)' || FIXTURES=0
    printf '%s\n' "${TARGETS[@]}" | grep -q -E '(^renovate\.json|^_tests/renovate/|\.(ya?ml|j2|sh|tf)$)' || COVERAGE=0
  fi
  if [ "${FIXTURES}" -eq 0 ] && [ "${COVERAGE}" -eq 0 ]; then
    echo "INFO: Neither renovate.json, _tests/renovate/ nor a file that can hold a pin changed, nothing to check"
    exit 0
  fi
  # The same image the deployed Renovate chart runs, like automation/gitops/renovate/dry-run.sh
  RENOVATE_DIR="${REPO_ROOT}/automation/gitops/renovate"
  CHART_NAME=$(sed -n 's/^CHART_NAME=//p' "${RENOVATE_DIR}/renovate-oss/deploy-k8s.sh")
  CHART_VERSION=$(sed -n 's/^VERSION=//p' "${RENOVATE_DIR}/renovate-oss/deploy-k8s.sh")
  RENOVATE_IMAGE=$(helm show values "${CHART_NAME}" --version "${CHART_VERSION}" 2>/dev/null \
      | yq '.image.registry + "/" + .image.repository + ":" + .image.tag')
  if [[ ! "${RENOVATE_IMAGE}" =~ ^[^/]+/[^:]+:[^/:]+$ ]] || [[ "${RENOVATE_IMAGE}" == *null* ]]; then
    echo "ERROR: Could not read the Renovate image from chart ${CHART_NAME} ${CHART_VERSION}"
    exit 1
  fi
  WORK_DIR=$(mktemp -d)
  trap 'rm -rf "${WORK_DIR}"' EXIT
  # Renovate reads a throwaway git repository of the given folder, and writes its report there. Errors only: its
  # warnings are about lookups an extraction doesn't make (a GitHub token), and what it fails to read fails the checks
  function extract() {
    docker run --rm --user "$(id -u):$(id -g)" -e HOME=/tmp -e LOG_LEVEL=error \
        -v "$1:/repo" -w /repo --entrypoint sh "${RENOVATE_IMAGE}" -c \
        'git init -q && git add -A && git -c user.name=test -c user.email=test@localhost commit -qm test \
         && renovate --platform=local --dry-run=extract --report-type=file --report-path=/repo/report.json'
  }
  FAILED=0
  if [ "${FIXTURES}" -eq 1 ]; then
    # The fixtures, with the real renovate.json
    mkdir "${WORK_DIR}/fixtures"
    cp -r "${REPO_ROOT}/_tests/renovate/fixtures/." "${WORK_DIR}/fixtures/"
    cp "${REPO_ROOT}/renovate.json" "${WORK_DIR}/fixtures/"
    echo "INFO: Extracting the fixtures' dependencies with ${RENOVATE_IMAGE}..."
    if ! extract "${WORK_DIR}/fixtures"; then
      echo "ERROR: Renovate failed on the fixtures"
      FAILED=1
    else
      jq -r '.repositories.local.packageFiles | to_entries[] | .key as $m | .value[] | .packageFile as $f | .deps[]
          | [$m, $f, .depName, (.currentValue // "-"), (.datasource // "-"), (if .currentDigest then "digest" else "-" end)]
          | @tsv' "${WORK_DIR}/fixtures/report.json" | LC_ALL=C sort > "${WORK_DIR}/actual.tsv"
      if diff -u <(grep -v '^#' "${REPO_ROOT}/_tests/renovate/expected.tsv") "${WORK_DIR}/actual.tsv"; then
        echo "INFO: Renovate extracts exactly the expected $(wc -l < "${WORK_DIR}/actual.tsv") dependencies"
      else
        echo "ERROR: Renovate's extraction differs from _tests/renovate/expected.tsv (- expected, + extracted)"
        FAILED=1
      fi
    fi
  fi
  if [ "${COVERAGE}" -eq 1 ]; then
    # The repository as it is before a commit: tracked and new files, not ignored ones
    mkdir "${WORK_DIR}/repository"
    git -C "${REPO_ROOT}" ls-files -z --cached --others --exclude-standard \
      | rsync -a --from0 --files-from=- "${REPO_ROOT}/" "${WORK_DIR}/repository/"
    echo "INFO: Extracting the repository's dependencies..."
    if ! extract "${WORK_DIR}/repository"; then
      echo "ERROR: Renovate failed on the repository"
      FAILED=1
    elif "${REPO_ROOT}/_tests/renovate/check-coverage.sh" "${WORK_DIR}/repository" "${WORK_DIR}/repository/report.json"; then
      echo "INFO: Renovate extracts every pin-like line of the repository"
    else
      FAILED=1
    fi
  fi
  exit "${FAILED}"
)

function suite_rules() (
  if [ "${CHANGED}" -eq 1 ] && ! printf '%s\n' "${TARGETS[@]}" | grep -q -E '(^_tests/test-images\.sh|/extra-manifests/prometheusrule[^/]*\.yaml|/tests/rules/[^/]+\.yaml)$'; then
    echo "INFO: No PrometheusRule, no rule test and not the promtool pin changed, nothing to check"
    exit 0
  fi
  PROMETHEUS_IMAGE="quay.io/prometheus/prometheus:${PROMETHEUS_VERSION}"
  # promtool reads plain rule files: each PrometheusRule becomes its spec, at its own path in a copy of the tests,
  # so that the tests name the manifests by their paths
  WORK_DIR=$(mktemp -d)
  trap 'rm -rf "${WORK_DIR}"' EXIT
  mapfile -t RULE_FILES < <(cd "${REPO_ROOT}" && git ls-files --cached --others --exclude-standard \
      | grep -E '/extra-manifests/prometheusrule[^/]*\.yaml$')
  mapfile -t TEST_FILES < <(cd "${REPO_ROOT}" && git ls-files --cached --others --exclude-standard \
      | grep -E '/tests/rules/[^/]+\.test\.yaml$')
  for FILE in "${RULE_FILES[@]}"; do
    mkdir -p "${WORK_DIR}/$(dirname "${FILE}")"
    if ! yq -e '.spec.groups' "${REPO_ROOT}/${FILE}" > /dev/null 2>&1; then
      echo "ERROR: ${FILE} has no spec.groups"
      exit 1
    fi
    yq '.spec' "${REPO_ROOT}/${FILE}" > "${WORK_DIR}/${FILE}"
  done
  for FILE in "${TEST_FILES[@]}"; do
    mkdir -p "${WORK_DIR}/$(dirname "${FILE}")"
    cp "${REPO_ROOT}/${FILE}" "${WORK_DIR}/${FILE}"
  done
  PROMTOOL=(docker run --rm --user "$(id -u):$(id -g)" -v "${WORK_DIR}:/rules:ro" -w /rules --entrypoint promtool
      "${PROMETHEUS_IMAGE}")
  # Only the findings and failures are shown, not a line per file and test
  FAILED=0
  echo "INFO: Checking ${#RULE_FILES[@]} rule files with ${PROMETHEUS_IMAGE}..."
  "${PROMTOOL[@]}" check rules --lint=all --lint-fatal "${RULE_FILES[@]}" > "${WORK_DIR}/check.log" 2>&1 || FAILED=1
  grep -v -E '^(Checking |  SUCCESS: |$)' "${WORK_DIR}/check.log"
  echo "INFO: Running ${#TEST_FILES[@]} rule test files..."
  "${PROMTOOL[@]}" test rules "${TEST_FILES[@]}" > "${WORK_DIR}/test.log" 2>&1 || FAILED=1
  grep -v -E '^(Unit Testing: |  SUCCESS$|$)' "${WORK_DIR}/test.log"
  exit "${FAILED}"
)

function suite_terraform() (
  TERRAFORM_ROOT=automation/terraform
  # The projects: the folders with a main.tf; with changed files, only those holding one of them, or all of them when
  # the pins changed
  mapfile -t PROJECTS < <(cd "${REPO_ROOT}" && git ls-files --cached --others --exclude-standard "${TERRAFORM_ROOT}" \
      | grep -E '/main\.tf$' | xargs -r -n1 dirname | sort -u)
  if [ "${CHANGED}" -eq 1 ] && ! printf '%s\n' "${TARGETS[@]}" | grep -q -x '_tests/test-images.sh'; then
    SELECTED=()
    for PROJECT in "${PROJECTS[@]}"; do
      printf '%s\n' "${TARGETS[@]}" | grep -q -E "^${PROJECT}/.*(\.tf|\.tftest\.hcl|\.terraform\.lock\.hcl)$" \
        && SELECTED+=("${PROJECT}")
    done
    PROJECTS=("${SELECTED[@]}")
  fi
  if [ "${#PROJECTS[@]}" -eq 0 ]; then
    echo "INFO: No Terraform project changed, nothing to check"
    exit 0
  fi
  WORK_DIR=$(mktemp -d)
  trap 'rm -rf "${WORK_DIR}"' EXIT
  TERRAFORM=(docker run --rm --user "$(id -u):$(id -g)" -e HOME=/tmp -e TF_IN_AUTOMATION=1 -v "${WORK_DIR}:/work"
      "hashicorp/terraform:${TERRAFORM_VERSION}")
  FAILED=0
  for PROJECT in "${PROJECTS[@]}"; do
    # Only the code, its lock file and its tests: never the variables file, the state or a saved plan, which hold
    # secrets
    COPY="${WORK_DIR}/$(basename "${PROJECT}")"
    mkdir -p "${COPY}"
    # Tracked files deleted in the working tree are listed too, so only the files that exist are copied
    (cd "${REPO_ROOT}/${PROJECT}" && git ls-files --cached --others --exclude-standard \
        | grep -E '(\.tf|\.tftest\.hcl|^\.terraform\.lock\.hcl)$' \
        | while read -r FILE; do [ -f "${FILE}" ] && printf '%s\0' "${FILE}"; done | xargs -0 -r cp --parents -t "${COPY}")
    CHDIR="-chdir=/work/$(basename "${PROJECT}")"
    echo "INFO: Checking ${PROJECT} with Terraform ${TERRAFORM_VERSION} and tflint ${TFLINT_VERSION}..."
    # Compact: the findings and failures only
    "${TERRAFORM[@]}" "${CHDIR}" fmt -check -diff -recursive -no-color || FAILED=1
    if ! "${TERRAFORM[@]}" "${CHDIR}" init -backend=false -input=false -no-color > "${WORK_DIR}/init.log" 2>&1; then
      cat "${WORK_DIR}/init.log"
      FAILED=1
      continue
    fi
    "${TERRAFORM[@]}" "${CHDIR}" validate -no-color > "${WORK_DIR}/validate.log" 2>&1 || { cat "${WORK_DIR}/validate.log"; FAILED=1; }
    "${TERRAFORM[@]}" "${CHDIR}" test -no-color > "${WORK_DIR}/test.log" 2>&1 || { cat "${WORK_DIR}/test.log"; FAILED=1; }
    grep -E '^(Success|Failure)!' "${WORK_DIR}/test.log"
    docker run --rm --user "$(id -u):$(id -g)" -v "${COPY}:/data:ro" -w /data \
        "ghcr.io/terraform-linters/tflint:${TFLINT_VERSION}" --format compact --no-color \
        --enable-rule=terraform_documented_variables || FAILED=1
  done
  exit "${FAILED}"
)

function suite_lint() (
  PATHS=()
  # With changed files: a changed YAML file is linted itself, a changed role file its role and every playbook that
  # uses the role; a change to the lint or Ansible configuration, the execution environment, the no_log check or the
  # masking callback (its secret name pattern) lints everything
  if [ "${CHANGED}" -eq 1 ]; then
    declare -A PICKED
    FULL=0
    for FILE in "${TARGETS[@]}"; do
      case "${FILE}" in
        .ansible-lint|ansible.cfg|automation/ansible/ansible-execution-environment/*|_tests/lint/*|automation/ansible/callback_plugins/*)
          FULL=1
          ;;
        automation/ansible/roles/*/*)
          ROLE=${FILE#automation/ansible/roles/}
          ROLE=${ROLE%%/*}
          PICKED[automation/ansible/roles/${ROLE}]=1
          while read -r PLAYBOOK; do
            PICKED[${PLAYBOOK}]=1
          done < <(cd "${REPO_ROOT}" && git grep -l -E "^\s+(- |- role: |name: )${ROLE}\s*$" -- '*.yaml' '*.yml' ':!automation/ansible/roles/**')
          ;;
        *.yaml|*.yml)
          [ -e "${REPO_ROOT}/${FILE}" ] && PICKED[${FILE}]=1
          ;;
      esac
    done
    if [ "${FULL}" -eq 0 ]; then
      # Paths that .ansible-lint excludes stay excluded
      mapfile -t EXCLUDED < <(yq -r '.exclude_paths[]' "${REPO_ROOT}/.ansible-lint")
      for PICK in "${!PICKED[@]}"; do
        for EXCLUDE in "${EXCLUDED[@]}"; do
          [[ "${PICK}" == "${EXCLUDE}" || "${PICK}" == "${EXCLUDE}"/* ]] && continue 2
        done
        PATHS+=("${PICK}")
      done
      if [ "${#PATHS[@]}" -eq 0 ]; then
        echo "INFO: No changed file for ansible-lint"
        exit 0
      fi
      mapfile -t PATHS < <(printf '%s\n' "${PATHS[@]}" | sort)
      echo "INFO: Linting ${#PATHS[@]} changed or affected path(s)"
    fi
  fi
  FAILED=0
  "${REPO_ROOT}/_tests/lint/check-no-log.sh" "${PATHS[@]}" || FAILED=1
  EE_IMAGE=$(yq '.ansible-navigator.execution-environment.image' "${REPO_ROOT}/.ansible-navigator.yaml")
  docker run --rm "${TTY[@]}" --user "$(id -u):$(id -g)" -e HOME=/tmp \
    -v "${REPO_ROOT}:/code" -w /code --entrypoint ansible-lint "${EE_IMAGE}" "${PATHS[@]}" || FAILED=1
  exit "${FAILED}"
)

function suite_bats() (
  # Every test file declares what it covers in "# covers: <pattern>..." header lines: paths relative to the
  # repository root, where "*" also matches "/"
  declare -A COVERS
  for TEST_FILE in "${REPO_ROOT}"/_tests/bats/*.bats "${REPO_ROOT}"/_tests/pytest/test_*.py; do
    COVERS[${TEST_FILE}]=$(sed -n 's/^# covers: //p' "${TEST_FILE}" | tr '\n' ' ')
    # A literal path that no longer exists means its test silently lost what it covers (a rename, a deletion)
    # read -a splits the patterns without expanding them as file globs
    read -r -a PATTERNS <<< "${COVERS[${TEST_FILE}]}"
    for PATTERN in "${PATTERNS[@]}"; do
      [[ "${PATTERN}" == *[*?[]* ]] && continue
      [ -e "${REPO_ROOT}/${PATTERN}" ] || echo "WARNING: ${TEST_FILE#"${REPO_ROOT}"/} covers ${PATTERN}, which doesn't exist"
    done
  done

  # Every script outside the test code (the harness, and the Molecule scenarios' stand-ins) (a *.sh or *.sh.j2 file,
  # or any other file whose first line is a shebang) needs a test file that covers it, or an entry in
  # _tests/bats/no-tests.tsv saying why it has none yet. An entry that has a test now, or isn't a script any more,
  # fails too, so the list only shrinks.
  ALL_PATTERNS=()
  for TEST_FILE in "${!COVERS[@]}"; do
    read -r -a PATTERNS <<< "${COVERS[${TEST_FILE}]}"
    ALL_PATTERNS+=("${PATTERNS[@]}")
  done
  declare -A NO_TESTS
  while IFS=$'\t' read -r SCRIPT REASON; do
    [[ -z "${SCRIPT}" || "${SCRIPT}" == \#* ]] && continue
    NO_TESTS[${SCRIPT}]=${REASON}
  done < "${REPO_ROOT}/_tests/bats/no-tests.tsv"
  # The working tree's files as they are before a commit: tracked and new ones, not ignored or deleted ones. Symlinks are
  # left out: they would lead outside the repository (the CA key), or nowhere.
  FILES=()
  while IFS= read -r FILE; do
    [ -f "${REPO_ROOT}/${FILE}" ] && [ ! -L "${REPO_ROOT}/${FILE}" ] && FILES+=("${FILE}")
  done < <(git -C "${REPO_ROOT}" ls-files --cached --others --exclude-standard | sort -u)
  COVERAGE_FAILED=0
  while IFS= read -r SCRIPT; do
    COVERED=0
    for PATTERN in "${ALL_PATTERNS[@]}"; do
      # shellcheck disable=SC2053 # the pattern is a glob on purpose
      [[ "${SCRIPT}" == ${PATTERN} ]] && { COVERED=1; break; }
    done
    if [ "${COVERED}" -eq 1 ] && [ -n "${NO_TESTS[${SCRIPT}]+set}" ]; then
      echo "ERROR: ${SCRIPT} has a test now: remove it from _tests/bats/no-tests.tsv"
      COVERAGE_FAILED=1
    elif [ "${COVERED}" -eq 0 ] && [ -z "${NO_TESTS[${SCRIPT}]+set}" ]; then
      echo "ERROR: No test covers ${SCRIPT}: add one, or list it in _tests/bats/no-tests.tsv with the reason"
      COVERAGE_FAILED=1
    fi
    unset "NO_TESTS[${SCRIPT}]"
  done < <({
      printf '%s\n' "${FILES[@]}" | grep -E '\.(sh|sh\.j2)$'
      printf "${REPO_ROOT}/%s\0" "${FILES[@]}" \
        | xargs -0 awk -v root="${REPO_ROOT}/" 'FNR == 1 { if (/^#!/) print substr(FILENAME, length(root) + 1); nextfile }'
    } | grep -v -E '^_tests/|/molecule/' | sort -u)
  for SCRIPT in "${!NO_TESTS[@]}"; do
    echo "ERROR: _tests/bats/no-tests.tsv lists ${SCRIPT}, which isn't a script of the repository"
    COVERAGE_FAILED=1
  done

  # --changed: pick the test files to run. A harness change runs all of them, a changed test file itself, and a
  # changed file (outside the Renovate fixtures) every test file that covers it. When only wrappers changed, wrappers.bats checks
  # just those (WRAPPERS_ONLY) instead of all of them.
  WRAPPERS_ONLY=()
  if [ "${CHANGED}" -eq 1 ]; then
    CHANGED_FILES=("${TARGETS[@]}")
    TARGETS=()
    HARNESS_CHANGED=0
    for FILE in "${CHANGED_FILES[@]}"; do
      case "${FILE}" in
        _tests/run.sh|_tests/test-images.sh|_tests/bats/helpers.bash|_tests/bats/Dockerfile|_tests/bats/stubs/*)
          HARNESS_CHANGED=1
          ;;
      esac
    done
    for TEST_FILE in "${REPO_ROOT}"/_tests/bats/*.bats; do
      TEST_REL=${TEST_FILE#"${REPO_ROOT}"/}
      read -r -a PATTERNS <<< "${COVERS[${TEST_FILE}]}"
      SELF_CHANGED=0
      MATCHED=()
      for FILE in "${CHANGED_FILES[@]}"; do
        [ "${FILE}" = "${TEST_REL}" ] && SELF_CHANGED=1
        # The Renovate fixtures look like the repository's files but are none of them
        [[ "${FILE}" == _tests/renovate/fixtures/* ]] && continue
        for PATTERN in "${PATTERNS[@]}"; do
          # shellcheck disable=SC2053 # matched as a pattern on purpose
          if [[ "${FILE}" == ${PATTERN} ]]; then
            MATCHED+=("${FILE}")
            break
          fi
        done
      done
      if [ $((HARNESS_CHANGED + SELF_CHANGED)) -gt 0 ] || [ "${#MATCHED[@]}" -gt 0 ]; then
        TARGETS+=("${TEST_FILE}")
        if [ "${TEST_REL}" = _tests/bats/wrappers.bats ] && [ $((HARNESS_CHANGED + SELF_CHANGED)) -eq 0 ]; then
          WRAPPERS_ONLY=("${MATCHED[@]}")
        fi
      fi
    done
    if [ "${#TARGETS[@]}" -eq 0 ]; then
      echo "INFO: No test covers the changed files"
      exit "${COVERAGE_FAILED}"
    fi
  fi

  if [ "${LIST}" -eq 1 ]; then
    if [ "${#TARGETS[@]}" -eq 0 ]; then
      TARGETS=("${REPO_ROOT}"/_tests/bats/*.bats)
    fi
    for TARGET in "${TARGETS[@]}"; do
      TARGET=$(realpath "${TARGET}")
      echo "${TARGET#"${REPO_ROOT}"/}"
    done
    [ "${#WRAPPERS_ONLY[@]}" -gt 0 ] && echo "INFO: wrappers.bats checks only: ${WRAPPERS_ONLY[*]}"
    exit 0
  fi

  # Test files are given relative to the caller's folder; inside the container the repository is /code
  CONTAINER_TARGETS=()
  for TARGET in "${TARGETS[@]}"; do
    if [ ! -e "${TARGET}" ]; then
      echo "ERROR: ${TARGET} not found"
      exit 1
    fi
    # Plain realpath and a prefix strip, as --relative-to is GNU-only
    TARGET=$(realpath "${TARGET}")
    CONTAINER_TARGETS+=("/code/${TARGET#"${REPO_ROOT}"/}")
  done
  [ "${#CONTAINER_TARGETS[@]}" -eq 0 ] && CONTAINER_TARGETS=(--recursive /code/_tests/bats)

  # The bats image with the static tools the tested scripts call, built locally, and rebuilt only when its Dockerfile
  # or versions change
  build_bats_image || exit 1

  docker run --rm "${TTY[@]}" --user "$(id -u):$(id -g)" -e HOME=/tmp -e WRAPPERS_ONLY="${WRAPPERS_ONLY[*]}" \
    -v "${REPO_ROOT}:/code:ro" \
    "${BATS_IMAGE}" "${CONTAINER_TARGETS[@]}"
  RC=$?
  [ "${RC}" -eq 0 ] && RC=${COVERAGE_FAILED}
  exit "${RC}"
)

if [ "${#SUITES[@]}" -eq 1 ]; then
  "suite_${SUITES[0]}"
  exit $?
fi
FAILED=()
for SUITE in "${SUITES[@]}"; do
  echo "INFO: Running the ${SUITE} suite..."
  "suite_${SUITE}" || FAILED+=("${SUITE}")
done
for SUITE in "${SUITES[@]}"; do
  if [[ " ${FAILED[*]} " == *" ${SUITE} "* ]]; then
    echo "ERROR: ${SUITE} failed"
  else
    echo "INFO: ${SUITE} passed"
  fi
done
[ "${#FAILED[@]}" -eq 0 ]
