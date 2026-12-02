#!/bin/bash
# Writes SnapRAID's state as Prometheus metrics for node-exporter's textfile collector: the scrub ages, unscrubbed
# share, running sync and errors from `snapraid status`, the last sync (the content files' modification time) and the
# end of the last omv-snapraid-diff job (from its log).
# Usage: snapraid-prom.sh <output .prom file> [<snapraid config>] [<job log>]
# When `snapraid status` fails (e.g. while the nightly job holds its lock), the previous values stay and only
# snapraid_status_success turns 0.
set -uo pipefail
export LC_ALL=C

OUT=${1:?Usage: $0 <output .prom file> [<snapraid config>] [<job log>]}
CONF=${2:-$(find /etc/snapraid -maxdepth 1 -name 'omv-snapraid-*.conf' | sort | head -n 1)}
LOG=${3:-/var/log/snapraid.log}
if [ -z "${CONF}" ] || [ ! -f "${CONF}" ]; then
  echo "ERROR: no SnapRAID config found" >&2
  exit 1
fi
TMP="${OUT}.tmp"

{
  echo "# HELP snapraid_status_success Whether the last snapraid status run succeeded"
  echo "# TYPE snapraid_status_success gauge"
  if STATUS=$(snapraid -c "${CONF}" status 2>&1); then
    echo "snapraid_status_success 1"
    echo "# HELP snapraid_scrub_oldest_age_seconds Time since the oldest block was scrubbed or synced (whole days)"
    echo "# TYPE snapraid_scrub_oldest_age_seconds gauge"
    echo "# HELP snapraid_scrub_median_age_seconds Median time since the blocks were scrubbed or synced (whole days)"
    echo "# TYPE snapraid_scrub_median_age_seconds gauge"
    echo "# HELP snapraid_scrub_newest_age_seconds Time since the newest block was scrubbed or synced (whole days)"
    echo "# TYPE snapraid_scrub_newest_age_seconds gauge"
    read -r OLDEST MEDIAN NEWEST < <(sed -n -E 's/^The oldest block was scrubbed ([0-9]+) days ago, the median ([0-9]+), the newest ([0-9]+)\.$/\1 \2 \3/p' <<< "${STATUS}")
    if [ -n "${OLDEST:-}" ]; then
      echo "snapraid_scrub_oldest_age_seconds $((OLDEST * 86400))"
      echo "snapraid_scrub_median_age_seconds $((MEDIAN * 86400))"
      echo "snapraid_scrub_newest_age_seconds $((NEWEST * 86400))"
    fi
    echo "# HELP snapraid_unscrubbed_percent Share of the array that was never scrubbed"
    echo "# TYPE snapraid_unscrubbed_percent gauge"
    UNSCRUBBED=$(sed -n -E 's/^([0-9]+)% of the array is not scrubbed\.$/\1/p' <<< "${STATUS}")
    echo "snapraid_unscrubbed_percent ${UNSCRUBBED:-0}"
    echo "# HELP snapraid_sync_in_progress Whether a sync is in progress"
    echo "# TYPE snapraid_sync_in_progress gauge"
    if grep -q '^No sync is in progress\.$' <<< "${STATUS}"; then
      echo "snapraid_sync_in_progress 0"
    else
      echo "snapraid_sync_in_progress 1"
    fi
    echo "# HELP snapraid_errors Errors SnapRAID found in the array"
    echo "# TYPE snapraid_errors gauge"
    ERRORS=$(sed -n -E 's/^DANGER! In the array there are ([0-9]+) errors!$/\1/p' <<< "${STATUS}")
    echo "snapraid_errors ${ERRORS:-0}"
  else
    echo "snapraid_status_success 0"
    # Keep the previous file's values, apart from the success flag and the parts written below
    [ -f "${OUT}" ] && grep -v -E '^(# (HELP|TYPE) )?snapraid_(status_success|last_sync_timestamp_seconds|job_last_end_timestamp_seconds)( |$)' "${OUT}"
  fi

  echo "# HELP snapraid_last_sync_timestamp_seconds When the content files were last written (the last sync)"
  echo "# TYPE snapraid_last_sync_timestamp_seconds gauge"
  LAST_SYNC=0
  while read -r _ CONTENT; do
    MTIME=$(stat -c %Y "${CONTENT}" 2>/dev/null || echo 0)
    [ "${MTIME}" -gt "${LAST_SYNC}" ] && LAST_SYNC=${MTIME}
  done < <(grep -E '^content ' "${CONF}")
  echo "snapraid_last_sync_timestamp_seconds ${LAST_SYNC}"

  echo "# HELP snapraid_job_last_end_timestamp_seconds When the last omv-snapraid-diff job ended, from its log"
  echo "# TYPE snapraid_job_last_end_timestamp_seconds gauge"
  LAST_END=$(grep "SnapRAID Job ended" "${LOG}" 2>/dev/null | tail -n 1 | sed -n -E 's/^\[([0-9-]+ [0-9:]+)\].*/\1/p')
  echo "snapraid_job_last_end_timestamp_seconds $( [ -n "${LAST_END}" ] && date -d "${LAST_END}" +%s || echo 0)"
} > "${TMP}" && mv "${TMP}" "${OUT}"
