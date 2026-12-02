#!/bin/bash
# Writes one series per Docker container that isn't running, with its state, restart policy and exit code,
# into a node-exporter textfile, so an alert can tell a stopped service from a run-once container that finished.

function usage() {
  echo "Usage: $(basename "$0") --output <file.prom>"
  echo "  --output  The textfile to write; it is written to <file>.tmp first, then renamed"
}

OUTPUT=""

while [ $# -ge 1 ]; do
  case "$1" in
    --output)
      OUTPUT="$2"
      shift
      ;;
    --help)
      usage
      exit 0
      ;;
    *)
      echo "ERROR: Unknown parameter: $1"
      usage
      exit 1
      ;;
  esac
  shift
done

if [ -z "${OUTPUT}" ]; then
  echo "ERROR: --output is missing"
  usage
  exit 1
fi

if ! IDS=$(docker ps --all --quiet --no-trunc \
    --filter status=created --filter status=restarting --filter status=paused \
    --filter status=exited --filter status=dead); then
  echo "ERROR: Listing the containers failed"
  exit 1
fi
mapfile -t ID_LIST < <(awk 'NF' <<< "${IDS}")

# A container removed between the two calls fails the run; the next one starts over
DETAILS=""
if [ "${#ID_LIST[@]}" -gt 0 ]; then
  if ! DETAILS=$(docker inspect --format \
      '{{.Name}}|{{.State.Status}}|{{.HostConfig.RestartPolicy.Name}}|{{.State.ExitCode}}' "${ID_LIST[@]}"); then
    echo "ERROR: Inspecting the containers failed"
    exit 1
  fi
fi

{
  echo "# HELP homelab_docker_container_not_running A Docker container that isn't running, with its state, restart policy and exit code."
  echo "# TYPE homelab_docker_container_not_running gauge"
  awk -F '|' '
    function esc(s,  out, c, i) {
      out = ""
      for (i = 1; i <= length(s); i++) {
        c = substr(s, i, 1)
        if (c == "\\" || c == "\"") out = out "\\"
        out = out c
      }
      return out
    }
    NF >= 4 {
      name = $1
      sub(/^\//, "", name)
      # Docker leaves the policy empty when none was given, which means "no"
      policy = ($3 == "") ? "no" : $3
      printf "homelab_docker_container_not_running{name=\"%s\",state=\"%s\",restart_policy=\"%s\",exit_code=\"%s\"} 1\n", esc(name), esc($2), esc(policy), esc($4)
    }
  ' <<< "${DETAILS}"
} > "${OUTPUT}.tmp"
if [ $? -ne 0 ] || [ ! -s "${OUTPUT}.tmp" ]; then
  echo "ERROR: Writing ${OUTPUT}.tmp failed"
  rm -f "${OUTPUT}.tmp"
  exit 1
fi
mv "${OUTPUT}.tmp" "${OUTPUT}"
