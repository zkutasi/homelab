#!/bin/bash

function usage() {
    echo "Usage: $0 [--check] [<variables.yaml>...]"
    echo ""
    echo "Writes the inventory variable table of each README.md from the variables.yaml next to it: the one"
    echo "'|Name|Level|Mandatory/Optional|Details|' table of its \"Ansible inventory setup\" chapter. Without arguments:"
    echo "every variables.yaml of the repository. A README.md argument stands for the variables.yaml next to it, if there"
    echo "is one; other files are left out, so the commit hook can pass any changed file. A variable taken from another"
    echo "App ('from') gets the owner's row, with its own M/O and note (see variables-resolve.sh). Every run also fails on"
    echo "a variable declared in full in more than one variables file."
    echo ""
    echo "Options:"
    echo "  --check       Change nothing: fail if a table isn't current"
    echo "  --help        Display this help message"
}

CHECK=0
FILES=()
while [ $# -ge 1 ]; do
  case "$1" in
    --check)
      CHECK=1
      ;;
    --help)
      usage
      exit 0
      ;;
    --*)
      echo "ERROR: unknown parameter \"$1\""
      usage
      exit 1
      ;;
    *)
      FILES+=("$1")
      ;;
  esac
  shift
done

REPO_ROOT=$(git rev-parse --show-toplevel)
cd "${REPO_ROOT}" || exit 1
# Every variables file of the repository, committed or not
mapfile -t ALL_FILES < <(find . \( -path ./.git -o -path ./_templates -o -path ./_tests \) -prune -o -name variables.yaml -print \
  | sed 's|^\./||' | sort)
[ "${#FILES[@]}" -eq 0 ] && FILES=("${ALL_FILES[@]}")

# A variable is declared in full once, by its owner; every other App that uses it refers to it with `from`
FAILED=0
if [ "${#ALL_FILES[@]}" -gt 0 ]; then
  while read -r NAME OWNERS; do
    echo "ERROR: ${NAME} is declared in full in ${OWNERS}; keep it in its owner's file and refer to it with 'from' elsewhere"
    FAILED=1
  done < <(yq -N 'filename as $file | to_entries[] | select(.value.from == null) | .key + " " + $file' "${ALL_FILES[@]}" \
    | sort | awk '{ files[$1] = files[$1] ? files[$1] " and " $2 : $2; count[$1]++ }
                  END { for (name in count) if (count[name] > 1) print name, files[name] }' | sort)
fi

# The table's rows: the variables in the file's order, each followed by a dotted row per field (a dictionary's keys as an
# escaped placeholder), where the field's M/O applies within its parent and the Level is its parent's.
# yq has no functions or recursion: M/O and each row's dotted name are first written into the declarations, the names
# one field level per pass, as a pass can't see the fields it has just named. Fields deeper than the passes go fail.
FIELD_LEVELS=3
NAME_FIELDS='(.. | select(tag == "!!map" and has("fields") and has("row")))
  |= (.row as $row | ((.key_name | select(. != null) | "\\<" + . + "\\>.") // "") as $key
      | .fields[] |= (.row = $row + "." + $key + key | .field = true))'
# shellcheck disable=SC2016
ROWS='
  (.. | select(tag == "!!map" and has("required")))
    |= (.mo = ((select(.required) | "M" + ((.required_when | select(. != null) | " (" + . + ")") // "")) // "O"))
  | with_entries(.value.row = .key)'
for (( PASS = 0; PASS < FIELD_LEVELS; PASS++ )); do ROWS+=" | ${NAME_FIELDS}"; done
# shellcheck disable=SC2016
ROWS+='
  | .. | select(tag == "!!map" and has("description") and has("required"))
  | "|" + (.row // "TOO_DEEP") + "|" + ((select((.field // false) | not) | .level // "all") // "") + "|" + .mo
    + "|" + .description + "|"'
HEADER='|Name|Level|Mandatory/Optional|Details|'

# A README stands for its variables file, so a hand edit of a generated table is caught too; each file counts once
declare -A SEEN
for FILE in "${FILES[@]}"; do
  if [[ "${FILE}" == README.md || "${FILE}" == */README.md ]]; then
    FILE="$(dirname "${FILE}")/variables.yaml"
    [ -f "${FILE}" ] || continue
  fi
  # Only existing variables files (git also lists a deleted one until the deletion is staged)
  [[ "${FILE}" == variables.yaml || "${FILE}" == */variables.yaml ]] && [ -f "${FILE}" ] || continue
  FILE=${FILE#./}
  [ -n "${SEEN[${FILE}]+set}" ] && continue
  SEEN[${FILE}]=1
  README="$(dirname "${FILE}")/README.md"
  if [ ! -f "${README}" ]; then
    echo "ERROR: ${FILE} has no README.md next to it"
    FAILED=1
    continue
  fi
  # The file as JSON, with the variables it refers to filled in from their owners
  if ! RESOLVED=$("${REPO_ROOT}/_templates/variables-resolve.sh" "${FILE}" 2>&1); then
    echo "${RESOLVED}"
    FAILED=1
    continue
  fi

  # The table is the one variable table (a |Name| header) of the "Ansible inventory setup" chapter, down to the next
  # heading of the same or a higher level
  TABLES=$(awk '
      /^#+ / { level = length($1); if (inside && level <= chapter) inside = 0 }
      /^#+ Ansible inventory setup$/ { inside = 1; chapter = length($1) }
      inside && /^[[:space:]]*\|Name\|/ { print }' "${README}")
  if [ "$(grep -c . <<< "${TABLES}")" -ne 1 ] || [ "$(sed 's/^[[:space:]]*//' <<< "${TABLES}")" != "${HEADER}" ]; then
    echo "ERROR: ${README} needs exactly one '${HEADER}' table in its \"Ansible inventory setup\" chapter, for ${FILE}"
    FAILED=1
    continue
  fi

  TABLE_ROWS=$(yq -r "${ROWS}" <<< "${RESOLVED}")
  if grep -q '^|TOO_DEEP|' <<< "${TABLE_ROWS}"; then
    echo "ERROR: ${FILE} nests fields more than ${FIELD_LEVELS} levels deep, which the table can't show"
    FAILED=1
    continue
  fi

  NEW=$(mktemp)
  INSIDE=0
  CHAPTER=0
  while IFS= read -r LINE; do
    if [[ "${LINE}" =~ ^(#+)\  ]]; then
      [ "${INSIDE}" -eq 1 ] && [ "${#BASH_REMATCH[1]}" -le "${CHAPTER}" ] && INSIDE=0
      [[ "${LINE}" =~ ^(#+)\ Ansible\ inventory\ setup$ ]] && INSIDE=1 CHAPTER=${#BASH_REMATCH[1]}
    fi
    if [ "${INSIDE}" -eq 1 ] && [[ "${LINE}" =~ ^([[:space:]]*)\|Name\| ]]; then
      INDENT=${BASH_REMATCH[1]}
      printf '%s%s\n%s|----|-----|------------------|-------|\n' "${INDENT}" "${HEADER}" "${INDENT}"
      [ -n "${TABLE_ROWS}" ] && sed "s/^/${INDENT}/" <<< "${TABLE_ROWS}"
      # Skip the old table's rows; the first line after them is kept, unless the table ends the file
      while IFS= read -r LINE || { LINE="" && break 2; }; do
        [[ "${LINE}" =~ ^[[:space:]]*\| ]] || break
      done
    fi
    printf '%s\n' "${LINE}"
  done < "${README}" > "${NEW}"
  if cmp -s "${NEW}" "${README}"; then
    rm -f "${NEW}"
  elif [ "${CHECK}" -eq 1 ]; then
    echo "ERROR: The variable table of ${README} isn't current, run _templates/variables-tables.sh ${FILE}"
    diff -u "${README}" "${NEW}" | tail -n +3 | head -20
    rm -f "${NEW}"
    FAILED=1
  else
    cat "${NEW}" > "${README}"
    rm -f "${NEW}"
    echo "INFO: Updated ${README}"
  fi
done
exit "${FAILED}"
