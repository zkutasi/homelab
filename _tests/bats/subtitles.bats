#!/usr/bin/env bats
# The OMV host's subtitle summary of the movies, on fake data disks
# covers: basics/scripts/files/omv/subtitles.sh

load helpers

SUMMARY=basics/scripts/files/omv/subtitles.sh

setup() {
  setup_fake_repo
  copy_into_repo "${SUMMARY}"
  SCRIPT="${FAKE_REPO}/${SUMMARY}"
  # Named like the real mount points, as the disk's label is cut from them
  D="${BATS_TEST_TMPDIR}/dev-disk-by-label-hdd0"
  for DISK in 1 2 3 4 5 6 7; do
    mkdir -p "${D}${DISK}/Movies"
  done
  # hdd01: one movie of each subtitle state and a sample; hdd03: one without subtitles
  mkdir -p "${D}1/Movies/Subbed" "${D}1/Movies/Inside" "${D}1/Movies/Missing One"
  touch "${D}1/Movies/Subbed/Subbed.mkv" "${D}1/Movies/Subbed/Subbed.HUN.srt"
  touch "${D}1/Movies/Inside/Inside.mkv" "${D}1/Movies/Inside/Inside.HUN.srt.inside"
  touch "${D}1/Movies/Missing One/Missing One.mkv" "${D}1/Movies/Missing One/Missing One-sample.mkv"
  mkdir -p "${D}3/Movies/Missing Two"
  touch "${D}3/Movies/Missing Two/Missing Two.mkv"
  # The parity disk isn't summarized
  mkdir -p "${D}8/Movies"
  touch "${D}8/Movies/Parity.mkv"
}

@test "--help prints the usage" {
  run "${SCRIPT}" --help
  assert_success
  assert_output --partial "Usage:"
}

@test "an unknown option is refused" {
  run "${SCRIPT}" --bogus
  assert_failure 1
  assert_output --partial 'ERROR: unknown parameter "--bogus"'
}

@test "--disk needs a value" {
  run "${SCRIPT}" --disk
  assert_failure 1
  assert_output --partial "ERROR: --disk needs a value"
}

@test "--drive-dir needs a value" {
  run "${SCRIPT}" --drive-dir
  assert_failure 1
  assert_output --partial "ERROR: --drive-dir needs a value"
}

@test "by default it counts the movies per subtitle state on each of the seven data disks" {
  run "${SCRIPT}" --drive-dir "${D}"
  assert_success
  assert_output "   HDDNAME      COUNT     SUBBED     INSIDE  NONSUBBED
     hdd01          3          1          1          1
     hdd02          0          0          0          0
     hdd03          1          0          0          1
     hdd04          0          0          0          0
     hdd05          0          0          0          0
     hdd06          0          0          0          0
     hdd07          0          0          0          0"
}

@test "--disk limits the summary to the disks whose label holds it" {
  run "${SCRIPT}" --drive-dir "${D}" --disk hdd03
  assert_success
  assert_output "   HDDNAME      COUNT     SUBBED     INSIDE  NONSUBBED
     hdd03          1          0          0          1"
}

@test "--verbose lists the movies without Hungarian subtitles" {
  run "${SCRIPT}" --drive-dir "${D}" --verbose
  assert_success
  # After a blank line, which bats leaves out of its lines
  assert_line --index 0 --regexp '^     hdd01 +Missing One\.mkv   SUBMISSING$'
  assert_line --index 1 --regexp '^     hdd03 +Missing Two\.mkv   SUBMISSING$'
  assert_equal "${#lines[@]}" 2
}
