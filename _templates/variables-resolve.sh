#!/bin/bash

function usage() {
    echo "Usage: $0 <variables.yaml>"
    echo ""
    echo "Prints the variables file as JSON with its references resolved: a variable declared with 'from: <folder>' takes"
    echo "the declaration of the same name from <folder>/variables.yaml (its owner), with its own 'required' and"
    echo "'required_when', and its 'note' added to the owner's description. Fails when the owner's file or declaration is"
    echo "missing, or is a reference itself."
    echo ""
    echo "Options:"
    echo "  --help        Display this help message"
}

if [ "$1" = "--help" ]; then
  usage
  exit 0
fi
if [ $# -ne 1 ] || [[ "$1" == --* ]]; then
  echo "ERROR: give exactly one variables file"
  usage
  exit 1
fi
FILE=$1
REPO_ROOT=$(git rev-parse --show-toplevel)

if ! RESOLVED=$(yq -o=json '.' "${FILE}"); then
  echo "ERROR: ${FILE} is not valid YAML" >&2
  exit 1
fi
FAILED=0
while read -r NAME OWNER; do
  [ -z "${NAME}" ] && continue
  OWNER_FILE="${REPO_ROOT}/${OWNER}/variables.yaml"
  if [ ! -f "${OWNER_FILE}" ]; then
    echo "ERROR: ${FILE}: ${NAME} is taken from ${OWNER}, which has no variables.yaml" >&2
    FAILED=1
    continue
  fi
  DECLARATION=$(NAME="${NAME}" yq -o=json -I=0 '.[strenv(NAME)]' "${OWNER_FILE}")
  if [ "${DECLARATION}" = null ] || [ "$(yq '.from != null' <<< "${DECLARATION}")" = true ]; then
    echo "ERROR: ${FILE}: ${NAME} is taken from ${OWNER}, whose variables.yaml doesn't declare it in full" >&2
    FAILED=1
    continue
  fi
  # The owner's declaration, with the reference's own M/O, and its note as a sentence after the owner's description
  RESOLVED=$(NAME="${NAME}" DECLARATION="${DECLARATION}" yq -o=json '
    .[strenv(NAME)] |= (. as $ref | env(DECLARATION)
      | .required = $ref.required
      | del(.required_when) | . * ($ref | pick(["required_when"]))
      | .description = .description + ((($ref.note // "") | select(. != "") | ". " + .) // ""))' <<< "${RESOLVED}")
done < <(yq -r 'to_entries[] | select(.value.from != null) | .key + " " + .value.from' "${FILE}")
[ "${FAILED}" -eq 0 ] || exit 1
printf '%s\n' "${RESOLVED}"
