#!/usr/bin/env bats
# The synology216 host's qBittorrent completion script, rendered with test values, with a stub send_notification.sh
# covers: basics/scripts/templates/synology216/torrent_completed.sh.j2

load helpers

TEMPLATE=basics/scripts/templates/synology216/torrent_completed.sh.j2

setup() {
  setup_fake_repo
  HOME_DIR="${BATS_TEST_TMPDIR}/home"
  SCRIPT="${HOME_DIR}/torrent_completed.sh"
  mkdir -p "${HOME_DIR}"
  # The template's only Jinja is this expression; a leftover one fails the test
  sed -e "s|{{ ansible_user_dir }}|${HOME_DIR}|g" "${REPO_ROOT}/${TEMPLATE}" > "${SCRIPT}"
  run grep -F -e '{{' -e '{%' "${SCRIPT}"
  assert_failure
  chmod +x "${SCRIPT}"
  write_stub "${HOME_DIR}/send_notification.sh"
}

@test "it takes the twelve parameters qBittorrent passes and notifies its completion" {
  run "${SCRIPT}" "Some Movie (2024)" movies "tag1,tag2" "/volume1/Movies/Some Movie (2024).mkv" \
    "" /volume1/Movies 1 4096 https://tracker.test/announce \
    0123456789abcdef0123456789abcdef01234567 - abc123
  assert_success
  assert_output ""
  assert_stub_calls 'send_notification.sh Some\ Movie\ \(2024\)\ Completed\!'
}
