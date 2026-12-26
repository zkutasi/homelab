#!/usr/bin/env bats
# The WAN-flows textfile collector script, with a fake /proc and a stub conntrack command
# covers: monitoring/metrics/textfile-collectors/wan-flows-exporter/config/static/wan-flows-exporter.sh

load helpers

EXPORTER=monitoring/metrics/textfile-collectors/wan-flows-exporter/config/static/wan-flows-exporter.sh

setup() {
  setup_fake_repo
  copy_into_repo "${EXPORTER}"
  SCRIPT="${FAKE_REPO}/${EXPORTER}"
  # No real conntrack command: the tests decide with a stub whether there is one
  PATH="${STUB_DIR}:/usr/local/bin:/usr/bin:/bin"
  PROC="${BATS_TEST_TMPDIR}/proc"
  OUT="${BATS_TEST_TMPDIR}/textfiles/wan-flows.prom"
  mkdir -p "${PROC}/sys/net/netfilter" "${PROC}/net" "$(dirname "${OUT}")"
  echo 42 > "${PROC}/sys/net/netfilter/nf_conntrack_count"
  # Public destinations: 2 established TCP, 1 TIME_WAIT TCP, 2 UDP, 1 ICMP.
  # Not counted: private, loopback, shared and multicast destinations, and an inbound connection whose
  # public address is only in the reply direction, plus an IPv6 line.
  cat > "${BATS_TEST_TMPDIR}/table" <<'EOF'
ipv4     2 tcp      6 431999 ESTABLISHED src=192.168.31.54 dst=1.1.1.1 sport=40000 dport=443 src=1.1.1.1 dst=84.225.152.9 sport=443 dport=40000 [ASSURED] mark=0 use=1
ipv4     2 tcp      6 431999 ESTABLISHED src=172.29.0.2 dst=61.93.71.48 sport=51704 dport=51415 src=61.93.71.48 dst=192.168.31.138 sport=51415 dport=51704 [ASSURED] mark=0 use=1
ipv4     2 tcp      6 61 TIME_WAIT src=172.29.0.2 dst=172.101.18.226 sport=60513 dport=35713 src=172.101.18.226 dst=192.168.31.138 sport=35713 dport=60513 [ASSURED] mark=0 use=1
ipv4     2 udp      17 29 src=192.168.31.54 dst=8.8.8.8 sport=5353 dport=53 src=8.8.8.8 dst=192.168.31.54 sport=53 dport=5353 mark=0 use=1
ipv4     2 udp      17 120 src=10.233.75.28 dst=193.6.222.1 sport=123 dport=123 [UNREPLIED] src=193.6.222.1 dst=192.168.31.20 sport=123 dport=123 mark=0 use=1
ipv4     2 icmp     1 29 src=192.168.31.54 dst=9.9.9.9 type=8 code=0 id=7 src=9.9.9.9 dst=192.168.31.54 type=0 code=0 id=7 mark=0 use=1
ipv4     2 tcp      6 431999 ESTABLISHED src=192.168.31.19 dst=192.168.31.4 sport=41161 dport=443 src=192.168.31.4 dst=192.168.31.19 sport=443 dport=41161 [ASSURED] mark=0 use=1
ipv4     2 tcp      6 47 TIME_WAIT src=10.233.75.28 dst=10.233.98.163 sport=39160 dport=3100 src=10.233.98.163 dst=10.233.75.28 sport=3100 dport=39160 [ASSURED] mark=0 use=1
ipv4     2 udp      17 29 src=127.0.0.1 dst=127.0.0.1 sport=60156 dport=53 src=127.0.0.1 dst=127.0.0.1 sport=53 dport=60156 mark=0 use=1
ipv4     2 udp      17 29 src=192.168.31.54 dst=100.64.0.1 sport=41641 dport=41641 src=100.64.0.1 dst=192.168.31.54 sport=41641 dport=41641 mark=0 use=1
ipv4     2 udp      17 29 src=192.168.31.54 dst=224.0.0.251 sport=5353 dport=5353 [UNREPLIED] src=224.0.0.251 dst=192.168.31.54 sport=5353 dport=5353 mark=0 use=1
ipv4     2 tcp      6 431999 ESTABLISHED src=5.6.7.8 dst=192.168.31.54 sport=50000 dport=22 src=192.168.31.54 dst=5.6.7.8 sport=22 dport=50000 [ASSURED] mark=0 use=1
ipv6     10 tcp      6 431999 ESTABLISHED src=2001:db8::1 dst=2606:4700::1111 sport=40000 dport=443 src=2606:4700::1111 dst=2001:db8::1 sport=443 dport=40000 [ASSURED] mark=0 use=1
EOF
}

# The metric lines of the output, sorted, once promtool's checks pass
function metrics() {
  assert_valid_metrics "${OUT}" || return 1
  grep -v '^#' "${OUT}" | sort
}

EXPECTED='node_conntrack_wan_ipv4_flows{protocol="icmp",state="none"} 1
node_conntrack_wan_ipv4_flows{protocol="tcp",state="ESTABLISHED"} 2
node_conntrack_wan_ipv4_flows{protocol="tcp",state="TIME_WAIT"} 1
node_conntrack_wan_ipv4_flows{protocol="udp",state="none"} 2'

# --- usage ---

@test "without --output it prints the usage and fails" {
  run "${SCRIPT}" --proc-dir "${PROC}"
  assert_failure 1
  assert_output --partial "Usage:"
}

@test "an unknown option is refused" {
  run "${SCRIPT}" --bogus
  assert_failure 1
  assert_output --partial "ERROR: Unknown parameter: --bogus"
}

# --- counting ---

@test "with the conntrack command it counts the public destinations by protocol and state" {
  make_stub_script conntrack "cat '${BATS_TEST_TMPDIR}/table'"
  run "${SCRIPT}" --output "${OUT}" --proc-dir "${PROC}"
  assert_success
  assert_output ""
  assert_stub_calls "conntrack -L -f ipv4 -o extended"
  run metrics
  assert_output "${EXPECTED}"
  run grep -c '^# \(HELP\|TYPE\) node_conntrack_wan_ipv4_flows' "${OUT}"
  assert_output 2
  [ ! -e "${OUT}.tmp" ]
}

@test "without the conntrack command it reads the /proc file" {
  cp "${BATS_TEST_TMPDIR}/table" "${PROC}/net/nf_conntrack"
  run "${SCRIPT}" --output "${OUT}" --proc-dir "${PROC}"
  assert_success
  run metrics
  assert_output "${EXPECTED}"
}

@test "an empty table gives only the metric's description" {
  : > "${PROC}/net/nf_conntrack"
  run "${SCRIPT}" --output "${OUT}" --proc-dir "${PROC}"
  assert_success
  run metrics
  assert_output ""
  run grep -c '^#' "${OUT}"
  assert_output 2
}

# --- failures and hosts without tracking ---

@test "without the conntrack module it writes no file and lists nothing" {
  rm "${PROC}/sys/net/netfilter/nf_conntrack_count"
  make_stub conntrack
  echo old > "${OUT}"
  run "${SCRIPT}" --output "${OUT}" --proc-dir "${PROC}"
  assert_success
  assert_stub_not_called conntrack
  [ ! -e "${OUT}" ]
}

@test "without the command and the /proc file it fails and keeps the last file" {
  echo old > "${OUT}"
  run "${SCRIPT}" --output "${OUT}" --proc-dir "${PROC}"
  assert_failure 1
  assert_output --partial "ERROR: Neither the conntrack command nor"
  run cat "${OUT}"
  assert_output old
}

@test "a failing conntrack command fails the run and keeps the last file" {
  make_stub conntrack 1
  echo old > "${OUT}"
  run "${SCRIPT}" --output "${OUT}" --proc-dir "${PROC}"
  assert_failure 1
  assert_output --partial "ERROR: Reading the connection table failed"
  run cat "${OUT}"
  assert_output old
  [ ! -e "${OUT}.tmp" ]
}
