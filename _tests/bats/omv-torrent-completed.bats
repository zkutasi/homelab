#!/usr/bin/env bats
# The OMV host's qBittorrent completion script, rendered with test values, with stub curl, send_notification.sh and
# hasher.sh
# covers: basics/scripts/templates/omv/torrent_completed.sh.j2

load helpers

TEMPLATE=basics/scripts/templates/omv/torrent_completed.sh.j2

setup() {
  setup_fake_repo
  HOME_DIR="${BATS_TEST_TMPDIR}/home"
  SCRIPT="${HOME_DIR}/torrent_completed.sh"
  mkdir -p "${HOME_DIR}"
  # The template's only Jinja is these expressions; a leftover one fails the test
  sed -e "s|{{ ansible_user_dir }}|${HOME_DIR}|g" \
    -e 's|{{ autopulse\.username }}|autopulse|' \
    -e 's|{{ autopulse\.password }}|Passw0rdOfLettersAndDigits|' \
    -e 's|{{ autopulse\.url }}|https://autopulse.test|' "${REPO_ROOT}/${TEMPLATE}" > "${SCRIPT}"
  run grep -F -e '{{' -e '{%' "${SCRIPT}"
  assert_failure
  chmod +x "${SCRIPT}"
  write_stub "${HOME_DIR}/send_notification.sh"
  write_stub "${HOME_DIR}/hasher.sh"
  make_stub curl
}

# run_completed: runs the script with the twelve parameters qBittorrent passes (configure-qbittorrent.yaml's
# autorun_program), in their order: a single-file torrent, whose root path is empty
function run_completed() {
  run "${SCRIPT}" "Some Movie (2024)" movies "tag1,tag2" "/srv/hdd01/Movies/Some Movie (2024).mkv" \
    "" /srv/hdd01/Movies 1 4096 https://tracker.test/announce \
    0123456789abcdef0123456789abcdef01234567 - abc123
}

@test "it notifies, hashes the content path and triggers Autopulse's manual scan of it" {
  run_completed
  assert_success
  assert_output ""
  assert_stub_calls \
    'send_notification.sh Some\ Movie\ \(2024\)\ Completed\!' \
    'hasher.sh /srv/hdd01/Movies/Some\ Movie\ \(2024\).mkv' \
    'curl -fsS -k --max-time 10 --retry 2 -u autopulse:Passw0rdOfLettersAndDigits -G --data-urlencode path=/srv/hdd01/Movies/Some\ Movie\ \(2024\).mkv https://autopulse.test/triggers/manual'
}

@test "a failed notification or hashing doesn't stop the Autopulse trigger" {
  write_stub "${HOME_DIR}/send_notification.sh" 1
  write_stub "${HOME_DIR}/hasher.sh" 1
  run_completed
  assert_success
  assert_stub_called 'curl -fsS -k --max-time 10 --retry 2 -u autopulse:Passw0rdOfLettersAndDigits -G --data-urlencode path=/srv/hdd01/Movies/Some\ Movie\ \(2024\).mkv https://autopulse.test/triggers/manual'
}

@test "a failed Autopulse trigger prints an error naming the path and fails" {
  make_stub curl 22
  run_completed
  assert_failure 1
  assert_output "ERROR: Could not trigger Autopulse for /srv/hdd01/Movies/Some Movie (2024).mkv"
}
