#!/usr/bin/env bats
# The controller nodes' etcd backup script, rendered with test values, with stub etcdctl (through --etcdctl), chown and date
# covers: kubernetes/backups/templates/etcd-backup.sh.j2

load helpers

TEMPLATE=kubernetes/backups/templates/etcd-backup.sh.j2
CERTS=/etc/ssl/etcd/ssl

setup() {
  setup_fake_repo
  BACKUPS="${BATS_TEST_TMPDIR}/etcd-backups"
  SCRIPT="${BATS_TEST_TMPDIR}/etcd-backup.sh"
  # The template's only Jinja is these expressions; a leftover one fails the test
  sed -e "s|{{ backup_dir }}|${BACKUPS}|g" \
    -e 's|{{ inventory_hostname }}|k8s-controller-1|g' \
    -e 's|{{ ansible_user }}|admin|' "${REPO_ROOT}/${TEMPLATE}" > "${SCRIPT}"
  run grep -F -e '{{' -e '{%' "${SCRIPT}"
  assert_failure
  chmod +x "${SCRIPT}"
  # Outside PATH, so only --etcdctl reaches it
  ETCDCTL="${BATS_TEST_TMPDIR}/bin/etcdctl"
  STUB_ENV_VARS=ETCDCTL_API write_stub "${ETCDCTL}"
  make_stub chown
  # Snapshots from before: one past the 7 days kept, one within them, and another file (before date is stubbed)
  NOW=$(date +%s)
  mkdir -p "${BACKUPS}"
  touch -d "@$((NOW - 10 * 86400))" "${BACKUPS}/etcd-old.db" "${BACKUPS}/notes.txt"
  touch -d "@$((NOW - 3 * 86400))" "${BACKUPS}/etcd-recent.db"
  make_stub date 0 2026-12-22-021500
}

@test "--help prints the usage" {
  run "${SCRIPT}" --help
  assert_success
  assert_output --partial "Usage:"
  assert_stub_not_called etcdctl
}

@test "an unknown option is refused" {
  run "${SCRIPT}" --bogus
  assert_failure 1
  assert_output --partial 'ERROR: unknown parameter "--bogus"'
  assert_stub_not_called etcdctl
}

@test "--etcdctl needs a value" {
  run "${SCRIPT}" --etcdctl
  assert_failure 1
  assert_output --partial "ERROR: --etcdctl needs a value"
  assert_stub_not_called etcdctl
}

@test "it saves, hands over and verifies a snapshot, then removes the ones older than 7 days" {
  run "${SCRIPT}" --etcdctl "${ETCDCTL}"
  assert_success
  assert_stub_calls \
    "date +%F-%H%M%S" \
    "etcdctl --endpoints=https://127.0.0.1:2379 --cacert=${CERTS}/ca.pem --cert=${CERTS}/admin-k8s-controller-1.pem --key=${CERTS}/admin-k8s-controller-1-key.pem snapshot save ${BACKUPS}/etcd-2026-12-22-021500.db" \
    "ETCDCTL_API=3" \
    "chown admin:root ${BACKUPS}/etcd-2026-12-22-021500.db" \
    "etcdctl --cacert=${CERTS}/ca.pem --cert=${CERTS}/admin-k8s-controller-1.pem --key=${CERTS}/admin-k8s-controller-1-key.pem snapshot status ${BACKUPS}/etcd-2026-12-22-021500.db" \
    "ETCDCTL_API=3"
  [ ! -e "${BACKUPS}/etcd-old.db" ]
  [ -e "${BACKUPS}/etcd-recent.db" ]
  [ -e "${BACKUPS}/notes.txt" ]
}

@test "a failed snapshot stops it before the old ones are removed" {
  write_stub "${ETCDCTL}" 1
  run "${SCRIPT}" --etcdctl "${ETCDCTL}"
  assert_failure 1
  assert_stub_not_called chown
  [ -e "${BACKUPS}/etcd-old.db" ]
}

@test "a snapshot that fails its check keeps the old ones" {
  write_stub "${ETCDCTL}"
  # Its last line, the exit, replaced: the check fails
  sed -i '$d' "${ETCDCTL}"
  echo 'case "$*" in *"snapshot status"*) exit 2 ;; esac' >> "${ETCDCTL}"
  run "${SCRIPT}" --etcdctl "${ETCDCTL}"
  assert_failure 2
  assert_stub_called "chown admin:root ${BACKUPS}/etcd-2026-12-22-021500.db"
  [ -e "${BACKUPS}/etcd-old.db" ]
}
