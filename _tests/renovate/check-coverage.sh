#!/bin/bash
# Checks that Renovate extracts every line of the repository that looks like a version pin: a rule, not a list, so
# that bumps change nothing here. Arguments: the folder of the files Renovate read, and its extract-only report.
# Lines that look like pins but aren't meant to be bumped are listed in _tests/renovate/not-pins.tsv with the reason.

FILES_DIR=$1
REPORT=$2
NOT_PINS="$(dirname "$(readlink -f "$0")")/not-pins.tsv"
if [ ! -d "${FILES_DIR}" ] || [ ! -f "${REPORT}" ]; then
  echo "ERROR: usage: $0 <folder> <report.json>"
  exit 1
fi
cd "${FILES_DIR}" || exit 1

# What Renovate extracted: file, then each current value and digest
EXTRACTED=$(jq -r '.repositories.local.packageFiles[][] | .packageFile as $f | .deps[]
    | (.currentValue, .currentDigest) | select(. != null) | "\($f)\t\(.)"' "${REPORT}" | sort -u)

# The pin-like lines: file, line, value, kind. Values that are templates or placeholders aren't pins, and neither are
# the images the tests and the execution environment build locally (homelab-*, ansible-execution-environment).
function candidates() {
  local FILE
  # Image references with a tag or a digest
  grep -r -n -I -E '^\s*-?\s*image:\s*"?[A-Za-z0-9./_-]+(:[A-Za-z0-9_.+-]+)?(@sha256:[0-9a-f]+)?"?\s*(#.*)?$' \
      --include='*.yaml' --include='*.yml' --include='*.j2' . \
    | sed -E 's|^\./||; s|^([^:]+):([0-9]+):\s*-?\s*image:\s*"?([^"# ]+)"?.*$|\1\t\2\t\3|' \
    | awk -F'\t' '{ref=$3; n=split(ref, p, "/"); last=p[n]
        if (ref ~ /@sha256:/) { sub(/^.*@/, "", ref); print $1"\t"$2"\t"ref"\timage" }
        else if (last ~ /:/) { sub(/^.*:/, "", last); print $1"\t"$2"\t"last"\timage" } }' \
  # The deploy scripts' chart versions
  grep -r -n -E '^VERSION="?[^"[:space:]#]+' --include=deploy-k8s.sh . \
    | sed -E 's|^\./||; s|^([^:]+):([0-9]+):VERSION="?([^"[:space:]#]+).*$|\1\t\2\t\3\tVERSION|'
  # The line after a "# renovate:" annotation
  grep -r -n -I -A1 -E '#\s*renovate:' --exclude=renovate.json . \
    | grep -E '^\./[^:]+-[0-9]+-' \
    | sed -E 's|^\./||; s|^(.+)-([0-9]+)-.*[:=]\s*"?([^"[:space:]#]+)"?\s*(#.*)?$|\1\t\2\t\3\tannotation|' \
    | grep -P '\tannotation$'
  # Binaries from GitHub releases
  grep -r -n -E 'requested_binary_repo_version:\s*"?[^:"]+:[^"[:space:]]+' --include='*.yaml' --include='*.yml' . \
    | sed -E 's|^\./||; s|^([^:]+):([0-9]+):.*requested_binary_repo_version:\s*"?[^:"]+:([^"[:space:]]+).*$|\1\t\2\t\3\tbinary|'
  # pre-commit hooks, remote Kustomize bases, the local charts' app versions
  grep -n -E '^\s*rev:\s*"?[^"[:space:]#]+' .pre-commit-config.yaml 2>/dev/null \
    | sed -E 's|^([0-9]+):\s*rev:\s*"?([^"[:space:]#]+).*$|.pre-commit-config.yaml\t\1\t\2\tpre-commit|'
  grep -r -n -o -E '\?ref=[A-Za-z0-9_.+-]+' --include='*.yaml' --include='*.yml' . \
    | sed -E 's|^\./||; s|^([^:]+):([0-9]+):\?ref=(.+)$|\1\t\2\t\3\tref|'
  grep -r -n -E '^appVersion:\s*"?[^"[:space:]#]+' --include=Chart.yaml . \
    | sed -E 's|^\./||; s|^([^:]+):([0-9]+):appVersion:\s*"?([^"[:space:]#]+).*$|\1\t\2\t\3\tappVersion|'
  # Terraform's own version constraint and the providers' versions
  grep -r -n -E '^\s*(required_)?version\s*=\s*"[^"]+"' --include='*.tf' . \
    | sed -E 's|^\./||; s|^([^:]+):([0-9]+):\s*(required_)?version\s*=\s*"([^"]+)".*$|\1\t\2\t\4\tterraform|'
  # The images of the Docker Apps, wherever a requested_image_version map is
  while IFS= read -r FILE; do
    yq -r '.. | select(tag == "!!map") | select(has("requested_image_version")) | .requested_image_version
        | to_entries | .[] | ((.value | line | tostring) + " " + .value)' "${FILE}" \
      | awk -v f="${FILE#./}" '{ref=$2; n=split(ref, p, "/"); last=p[n]
          if (ref ~ /@sha256:/) { sub(/^.*@/, "", ref); v=ref } else if (last ~ /:/) { sub(/^.*:/, "", last); v=last }
          else v="(no tag)"
          print f"\t"$1"\t"v"\trequested_image_version"}'
  done < <(grep -r -l -E '^\s+requested_image_version:\s*$' --include='*.yaml' --include='*.yml' .)
}

MISSING=0
declare -A USED
while IFS=$'\t' read -r FILE LINE VALUE KIND; do
  [[ "${VALUE}" == *'{{'* || "${VALUE}" == *'<'* ]] && continue
  [[ "${FILE}" == _tests/renovate/fixtures/* ]] && continue
  if [ "${KIND}" = image ]; then
    REF=$(sed -n "${LINE}p" "${FILE}")
    [[ "${REF}" =~ image:[[:space:]]*\"?(homelab-|ansible-execution-environment:) ]] && continue
  fi
  grep -q -x -F "${FILE}"$'\t'"${VALUE}" <<< "${EXTRACTED}" && continue
  if REASON=$(awk -F'\t' -v f="${FILE}" -v v="${VALUE}" '!/^#/ && $1 == f && $2 == v {print $3; exit}' "${NOT_PINS}") \
      && [ -n "${REASON}" ]; then
    USED[${FILE}$'\t'${VALUE}]=1
    continue
  fi
  echo "ERROR: Renovate doesn't extract ${FILE}:${LINE} (${KIND} ${VALUE})"
  MISSING=1
done < <(candidates | sort -u)
while IFS=$'\t' read -r FILE VALUE REASON; do
  [[ -z "${FILE}" || "${FILE}" == \#* ]] && continue
  if [ -z "${USED[${FILE}$'\t'${VALUE}]+set}" ]; then
    echo "ERROR: _tests/renovate/not-pins.tsv lists ${FILE} ${VALUE}, which no pin-like line has any more"
    MISSING=1
  fi
done < "${NOT_PINS}"
exit "${MISSING}"
