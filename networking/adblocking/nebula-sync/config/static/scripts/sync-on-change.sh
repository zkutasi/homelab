#!/bin/bash
# Starts the one-shot nebula-sync container only when what it copies changed on the primary Pi-hole since the last
# successful sync (local DNS records, domain lists, blocklists): every sync restarts the secondary's FTL, so it
# shouldn't run when nothing changed. --force syncs anyway.
set -o pipefail
DOCKER_CLI=${DOCKER_CLI:-docker}
cd "$(dirname "$(readlink -f "$0")")" || exit 1

FORCE=0
[ "${1:-}" = "--force" ] && FORCE=1

CURRENT=$( { "${DOCKER_CLI}" exec pihole pihole-FTL --config dns.hosts \
  && "${DOCKER_CLI}" exec pihole pihole-FTL --config dns.cnameRecords \
  && "${DOCKER_CLI}" exec pihole pihole-FTL sqlite3 -readonly /etc/pihole/gravity.db \
    "SELECT type, domain, enabled, comment FROM domainlist ORDER BY type, domain;
     SELECT address, type, enabled, comment FROM adlist ORDER BY address;
     SELECT d.domain, g.group_id FROM domainlist_by_group g JOIN domainlist d ON d.id = g.domainlist_id ORDER BY 1, 2;
     SELECT a.address, g.group_id FROM adlist_by_group g JOIN adlist a ON a.id = g.adlist_id ORDER BY 1, 2;"; } \
  | sha256sum | cut -d ' ' -f 1) || exit 1
[ "${FORCE}" -eq 0 ] && [ "${CURRENT}" = "$(cat last-synced.sha256 2>/dev/null)" ] && exit 0

"${DOCKER_CLI}" start --attach nebula-sync > /dev/null || exit 1
echo "${CURRENT}" > last-synced.sha256
