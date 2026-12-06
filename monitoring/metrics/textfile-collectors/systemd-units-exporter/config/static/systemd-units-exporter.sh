#!/bin/bash
# Writes the failed systemd services and the services' automatic restart counts into a node-exporter textfile,
# under the metric names of node-exporter's systemd collector, so the alert rules written for that collector work.

function usage() {
  echo "Usage: $(basename "$0") --output <file.prom> [--ignore <unit>,...]"
  echo "  --output  The textfile to write; it is written to <file>.tmp first, then renamed"
  echo "  --ignore  Comma-separated services never reported as failed (e.g. vendor units that fail on this hardware)"
}

OUTPUT=""
IGNORE=""

while [ $# -ge 1 ]; do
  case "$1" in
    --output)
      OUTPUT="$2"
      shift
      ;;
    --ignore)
      IGNORE="$2"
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

if ! FAILED=$(systemctl list-units --type=service --state=failed --no-legend --plain); then
  echo "ERROR: Listing the failed services failed"
  exit 1
fi
FAILED=$(awk -v ignore="${IGNORE}" '
  BEGIN { n = split(ignore, names, ","); for (i = 1; i <= n; i++) skip[names[i]] = 1 }
  NF && !($1 in skip)
' <<< "${FAILED}")
if ! UNITS=$(systemctl list-units --type=service --all --no-legend --plain); then
  echo "ERROR: Listing the services failed"
  exit 1
fi
mapfile -t UNIT_NAMES < <(awk 'NF {print $1}' <<< "${UNITS}")

# One block per unit, separated by empty lines; systemd before 235 has no NRestarts and leaves it out or empty
SHOWN=""
if [ "${#UNIT_NAMES[@]}" -gt 0 ]; then
  if ! SHOWN=$(systemctl show -p Id -p NRestarts "${UNIT_NAMES[@]}"); then
    echo "ERROR: Reading the services' restart counts failed"
    exit 1
  fi
fi

{
  echo "# HELP node_systemd_unit_state Systemd unit state, only the failed services, from the systemd-units-exporter textfile."
  echo "# TYPE node_systemd_unit_state gauge"
  awk '
    function esc(s,  out, c, i) {
      out = ""
      for (i = 1; i <= length(s); i++) {
        c = substr(s, i, 1)
        if (c == "\\" || c == "\"") out = out "\\"
        out = out c
      }
      return out
    }
    NF {
      printf "node_systemd_unit_state{name=\"%s\",state=\"failed\",type=\"service\"} 1\n", esc($1)
    }
  ' <<< "${FAILED}"
  echo "# HELP node_systemd_service_restart_total Service unit count of Restart triggers, only the services restarted at least once."
  echo "# TYPE node_systemd_service_restart_total counter"
  awk '
    function esc(s,  out, c, i) {
      out = ""
      for (i = 1; i <= length(s); i++) {
        c = substr(s, i, 1)
        if (c == "\\" || c == "\"") out = out "\\"
        out = out c
      }
      return out
    }
    BEGIN {
      RS = ""
      FS = "\n"
    }
    {
      id = ""
      restarts = ""
      for (i = 1; i <= NF; i++) {
        if ($i ~ /^Id=/) id = substr($i, 4)
        if ($i ~ /^NRestarts=/) restarts = substr($i, 11)
      }
      if (id != "" && restarts ~ /^[0-9]+$/ && restarts + 0 > 0) {
        printf "node_systemd_service_restart_total{name=\"%s\"} %d\n", esc(id), restarts
      }
    }
  ' <<< "${SHOWN}"
} > "${OUTPUT}.tmp"
if [ $? -ne 0 ] || [ ! -s "${OUTPUT}.tmp" ]; then
  echo "ERROR: Writing ${OUTPUT}.tmp failed"
  rm -f "${OUTPUT}.tmp"
  exit 1
fi
mv "${OUTPUT}.tmp" "${OUTPUT}"
