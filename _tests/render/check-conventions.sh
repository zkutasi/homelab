#!/bin/bash

function usage() {
    echo "Usage: $0 <render output folder>"
    echo ""
    echo "Checks the README's Docker App rules on rendered compose files: for every <App>/normalized.json (docker compose"
    echo "config --format json) with its <App>/expected.json, prints one tab-separated line per violation:"
    echo "App, service, rule, detail. Prints nothing when everything follows the rules."
    echo ""
    echo "Options:"
    echo "  --help    Display this help message"
}

OUT_DIR=
while [ $# -ge 1 ]; do
  case "$1" in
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
      OUT_DIR=$1
      ;;
  esac
  shift
done
if [ -z "${OUT_DIR}" ] || [ ! -d "${OUT_DIR}" ]; then
  echo "ERROR: The render output folder is required"
  usage
  exit 1
fi

# The rules, one per check (see "Docker Apps" in the README). Each is a jq filter that runs on one service, with $e the
# App's expected values, and outputs one detail per violation; RULE_NAMES sets the order of the output.
declare -A RULES

# container_name: set
RULES[container_name]='if (.container_name // "") == "" then "missing" else empty end'

# hostname: <id>-<container_name>
RULES[hostname]='if .hostname != $e.id + "-" + (.container_name // "")
  then "\(.hostname // "missing"), expected \($e.id)-\(.container_name // "<container_name>")" else empty end'

# restart: unless-stopped
RULES[restart]='if .restart != "unless-stopped" then .restart // "missing" else empty end'

# TZ: in the environment
RULES[TZ]='if .environment // {} | has("TZ") then empty else "missing" end'

# image: one of the App's requested_image_version entries
RULES[image]='.image as $i | if ($e.images | to_entries | map(.value) | index($i)) == null
  then "\($i // "none") is not pinned in requested_image_version" else empty end'

# mount: no bind mount into another App's folder below docker_compose_rootdir. normpath folds "." and "x/.."
# segments, so a path through another App's folder can't hide behind ".."
RULES[mount]='def normpath: split("/")
    | reduce .[] as $p ([]; if $p == ".." then .[:-1] elif $p == "." or $p == "" then . else . + [$p] end)
    | "/" + join("/");
  (.volumes // [])[] | select(.type == "bind") | .source | normpath
  | select(startswith($e.rootdir + "/")
      and (. == $e.rootdir + "/" + $e.project or startswith($e.rootdir + "/" + $e.project + "/") | not))
  | "\(.) is in another App\u0027s folder"'

# pull_policy: an image without a tag or digest is always pulled
RULES[pull_policy]='if (.image // "" | test(":[^/:]+$|@sha256:") | not) and (.pull_policy // "") != "always"
  then "untagged image \(.image // "none") without pull_policy: always" else empty end'

# depends_on: every dependency waits for service_healthy or service_completed_successfully
RULES[depends_on]='.depends_on // {} | to_entries[]
  | select(.value.condition | IN("service_healthy", "service_completed_successfully") | not)
  | "\(.key): \(.value.condition)"'

RULE_NAMES=(container_name hostname restart TZ image mount pull_policy depends_on)

CHECKS=
for NAME in "${RULE_NAMES[@]}"; do
  CHECKS+="${CHECKS:+,
}(${RULES[${NAME}]} | [\"${NAME}\", .])"
done
PROGRAM=".expected as \$e | .compose.services | to_entries[] | .key as \$s | .value | (${CHECKS}) | [\$app, \$s] + . | @tsv"

find "${OUT_DIR}" -name normalized.json | sort | while read -r NORMALIZED; do
  APP_DIR=$(dirname "${NORMALIZED}")
  jq -n -r --arg app "${APP_DIR#"${OUT_DIR}"/}" \
      --slurpfile compose "${NORMALIZED}" --slurpfile expected "${APP_DIR}/expected.json" \
      "{compose: \$compose[0], expected: \$expected[0]} | ${PROGRAM}"
done
