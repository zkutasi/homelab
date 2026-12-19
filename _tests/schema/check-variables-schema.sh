#!/bin/bash

function usage() {
    echo "Usage: $0"
    echo ""
    echo "Checks that _templates/variables.schema.yaml accepts _tests/schema/valid.yaml and rejects every"
    echo "_tests/schema/invalid-*.yaml, a copy of the valid file with one rule broken, named after it. Needs"
    echo "check-jsonschema on the PATH, which the pre-commit hook that runs this script provides."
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
      echo "ERROR: unknown parameter \"$1\""
      usage
      exit 1
      ;;
  esac
  shift
done

REPO_ROOT=$(git rev-parse --show-toplevel)
SCHEMA="${REPO_ROOT}/_templates/variables.schema.yaml"
FIXTURES="${REPO_ROOT}/_tests/schema"
shopt -s nullglob
INVALID=("${FIXTURES}"/invalid-*.yaml)

FAILED=0
# The invalid files only prove their rule while the valid file, which they copy, passes
if ! check-jsonschema -q --schemafile "${SCHEMA}" "${FIXTURES}/valid.yaml"; then
  echo "ERROR: The schema rejects _tests/schema/valid.yaml"
  FAILED=1
fi
if [ "${#INVALID[@]}" -eq 0 ]; then
  echo "ERROR: No _tests/schema/invalid-*.yaml found"
  FAILED=1
fi
for FIXTURE in "${INVALID[@]}"; do
  if check-jsonschema -q --schemafile "${SCHEMA}" "${FIXTURE}" > /dev/null 2>&1; then
    echo "ERROR: The schema accepts ${FIXTURE#"${REPO_ROOT}"/}"
    FAILED=1
  fi
done
exit "${FAILED}"
