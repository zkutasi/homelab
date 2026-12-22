#!/usr/bin/env bats
# The hosts' Apprise notification script, rendered with test values, with a stub curl
# covers: basics/templates/all/send_notification.sh.j2

load helpers

TEMPLATE=basics/templates/all/send_notification.sh.j2

setup() {
  setup_fake_repo
  SCRIPT="${BATS_TEST_TMPDIR}/send_notification.sh"
  # The template's only Jinja is these three expressions; a leftover one fails the test
  sed -e 's|{{ hostvars\[inventory_hostname\]\.id }}|h1|' \
    -e 's|{{ apprise\.url }}|https://apprise.test|' \
    -e 's|{{ apprise\.target_key }}|homelab|' "${REPO_ROOT}/${TEMPLATE}" > "${SCRIPT}"
  run grep -F -e '{{' -e '{%' "${SCRIPT}"
  assert_failure
  chmod +x "${SCRIPT}"
}

@test "it posts the message as an info notification tagged with the host's id" {
  make_stub curl
  run "${SCRIPT}" "Backup done: 3 files"
  assert_success
  assert_output ""
  assert_stub_calls 'curl -fsS -k --max-time 10 --retry 2 -X POST --data-urlencode body=Backup\ done:\ 3\ files --data-urlencode type=info --data-urlencode tags=h1 https://apprise.test/notify/homelab'
}

@test "a failed post prints an error and fails" {
  make_stub curl 22
  run "${SCRIPT}" "Backup done"
  assert_failure 1
  assert_output "ERROR: Could not send the notification to Apprise"
}
