#!/usr/bin/env bats
# The OMV host's ownership fixer for the media folders of the data disks, with a stub sudo
# covers: basics/scripts/templates/omv/fix_ownership.sh.j2

load helpers

FIXER=basics/scripts/templates/omv/fix_ownership.sh.j2

# render_script <labels>: the template rendered with the given data disks' labels; a leftover expression fails the test
function render_script() {
  sed "s#{{ omv_data_disks | join(' ') }}#$1#" "${REPO_ROOT}/${FIXER}" > "${SCRIPT}"
  run grep -F -e '{{' -e '{%' "${SCRIPT}"
  assert_failure
  chmod +x "${SCRIPT}"
}

setup() {
  setup_fake_repo
  SCRIPT="${BATS_TEST_TMPDIR}/fix_ownership.sh"
  render_script "hdd01 hdd02 hdd03 hdd04 hdd05 hdd06 hdd07"
  D="${BATS_TEST_TMPDIR}/hdd"
  make_stub sudo
}

@test "--help prints the usage" {
  run "${SCRIPT}" --help
  assert_success
  assert_output --partial "Usage:"
  assert_stub_not_called sudo
}

@test "an unknown option is refused" {
  run "${SCRIPT}" --bogus
  assert_failure 1
  assert_output --partial 'ERROR: unknown parameter "--bogus"'
  assert_stub_not_called sudo
}

@test "--drive-dir needs a value" {
  run "${SCRIPT}" --drive-dir
  assert_failure 1
  assert_output --partial "ERROR: --drive-dir needs a value"
  assert_stub_not_called sudo
}

@test "without any media folder it fails instead of fixing the current folder" {
  mkdir -p "${D}01/Other"
  run "${SCRIPT}" --drive-dir "${BATS_TEST_TMPDIR}/"
  assert_failure 1
  assert_output "ERROR: none of the media folders exist on the data disks"
  assert_stub_not_called sudo
}

@test "it lists, fixes and rechecks the media folders of the seven data disks only" {
  mkdir -p "${D}01/Movies" "${D}01/TVSeries" "${D}07/Shorts"
  # Not a media folder, and the parity disk: left alone
  mkdir -p "${D}01/Other" "${D}08/Movies"
  run "${SCRIPT}" --drive-dir "${BATS_TEST_TMPDIR}/"
  assert_success
  assert_output "Finding files not owned by qta...
Fixing the ownerships...
Rechecking...
DONE"
  FOLDERS="${D}01/Movies ${D}01/TVSeries ${D}07/Shorts"
  assert_stub_calls \
    "sudo find ${FOLDERS} \\! -user qta -print" \
    "sudo chown -R qta:users ${FOLDERS}" \
    "sudo find ${FOLDERS} -type d -exec chmod 0750 \\{\\} +" \
    "sudo find ${FOLDERS} -type f -exec chmod 0640 \\{\\} +" \
    "sudo find ${FOLDERS} \\! -user qta -print"
}

@test "the media folders are those of the inventory's data disks" {
  render_script "hdd07"
  mkdir -p "${D}01/Movies" "${D}07/Shorts"
  run "${SCRIPT}" --drive-dir "${BATS_TEST_TMPDIR}/"
  assert_success
  assert_stub_called "sudo chown -R qta:users ${D}07/Shorts"
}
