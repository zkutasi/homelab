#!/bin/bash
# Counts the IPv4 connections this host tracks towards public addresses, by protocol and state,
# into a node-exporter textfile. Each of them takes a session at the carrier's NAT.

function usage() {
  echo "Usage: $(basename "$0") --output <file.prom> [--proc-dir <dir>]"
  echo "  --output    The textfile to write; it is written to <file>.tmp first, then renamed"
  echo "  --proc-dir  Where /proc is (default: /proc)"
}

OUTPUT=""
PROC_DIR=/proc

while [ $# -ge 1 ]; do
  case "$1" in
    --output)
      OUTPUT="$2"
      shift
      ;;
    --proc-dir)
      PROC_DIR="$2"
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

# Without the conntrack module nothing is tracked, and listing the table would load it
if [ ! -r "${PROC_DIR}/sys/net/netfilter/nf_conntrack_count" ]; then
  rm -f "${OUTPUT}"
  exit 0
fi

# The conntrack tool reads the table on every kernel; the /proc file exists only on some
if command -v conntrack >/dev/null; then
  LIST=(conntrack -L -f ipv4 -o extended)
elif [ -r "${PROC_DIR}/net/nf_conntrack" ]; then
  LIST=(cat "${PROC_DIR}/net/nf_conntrack")
else
  echo "ERROR: Neither the conntrack command nor ${PROC_DIR}/net/nf_conntrack is available"
  exit 1
fi

# Fields: ipv4 2 <protocol> <number> <timeout> [<state>] src=… dst=…; the first dst= is the original destination
"${LIST[@]}" 2>/dev/null | awk '
  function private(ip,  o) {
    split(ip, o, ".")
    return o[1] == 0 || o[1] == 10 || o[1] == 127 || o[1] >= 224 ||
      (o[1] == 100 && o[2] >= 64 && o[2] <= 127) ||
      (o[1] == 169 && o[2] == 254) ||
      (o[1] == 172 && o[2] >= 16 && o[2] <= 31) ||
      (o[1] == 192 && o[2] == 168)
  }
  $1 == "ipv4" {
    state = ($6 ~ /=/) ? "none" : $6
    dst = ""
    for (i = 6; i <= NF; i++) {
      if ($i ~ /^dst=/) {
        dst = substr($i, 5)
        break
      }
    }
    if (dst != "" && !private(dst)) {
      flows[$3 "\t" state]++
    }
  }
  END {
    print "# HELP node_conntrack_wan_ipv4_flows IPv4 connections tracked towards public addresses."
    print "# TYPE node_conntrack_wan_ipv4_flows gauge"
    for (key in flows) {
      split(key, part, "\t")
      printf "node_conntrack_wan_ipv4_flows{protocol=\"%s\",state=\"%s\"} %d\n", part[1], part[2], flows[key]
    }
  }
' > "${OUTPUT}.tmp"
STATUS=("${PIPESTATUS[@]}")
if [ "${STATUS[0]}" -ne 0 ] || [ "${STATUS[1]}" -ne 0 ]; then
  echo "ERROR: Reading the connection table failed (${LIST[*]}: ${STATUS[0]}, awk: ${STATUS[1]})"
  rm -f "${OUTPUT}.tmp"
  exit 1
fi
mv "${OUTPUT}.tmp" "${OUTPUT}"
