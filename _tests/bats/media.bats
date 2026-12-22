#!/usr/bin/env bats
# The OMV host's media counter, on fake data disks
# covers: basics/scripts/files/omv/media.sh

load helpers

COUNTER=basics/scripts/files/omv/media.sh

setup() {
  setup_fake_repo
  copy_into_repo "${COUNTER}"
  SCRIPT="${FAKE_REPO}/${COUNTER}"
  # Named like the real mount points, as the table's first column is cut from them
  D="${BATS_TEST_TMPDIR}/dev-disk-by-label-hdd0"
  for DISK in 1 2 3 4 5 6 7; do
    for TYPE in Animation Anime Docu Movies AnimeSeries DocuSeries TVSeries; do
      mkdir -p "${D}${DISK}/${TYPE}"
    done
  done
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

@test "--drive-dir needs a value" {
  run "${SCRIPT}" --drive-dir
  assert_failure 1
  assert_output --partial "ERROR: --drive-dir needs a value"
}

@test "it counts the movies without samples and the series folders per data disk, with the sums" {
  mkdir -p "${D}1/Movies/One" "${D}1/Movies/Two"
  touch "${D}1/Movies/One/One.mkv" "${D}1/Movies/One/One-Sample.mkv" "${D}1/Movies/One/One.srt" "${D}1/Movies/Two/Two.mkv"
  touch "${D}3/Anime/Three.mkv" "${D}7/Docu/Seven.mkv"
  mkdir -p "${D}2/TVSeries/Show A/Season 1" "${D}2/TVSeries/Show B" "${D}7/AnimeSeries/Show C"
  touch "${D}2/TVSeries/Show A/Season 1/S01E01.mkv" "${D}2/TVSeries/Show A/Season 1/S01E02.mkv"
  # The parity disk isn't counted
  mkdir -p "${BATS_TEST_TMPDIR}/dev-disk-by-label-hdd08/Movies"
  touch "${BATS_TEST_TMPDIR}/dev-disk-by-label-hdd08/Movies/Parity.mkv"
  run "${SCRIPT}" --drive-dir "${D}"
  assert_success
  assert_output "Singles:
DRIVE  ANIMATION      ANIME       DOCU      MOVIE
hdd01          0          0          0          2
hdd02          0          0          0          0
hdd03          0          1          0          0
hdd04          0          0          0          0
hdd05          0          0          0          0
hdd06          0          0          0          0
hdd07          0          0          1          0
  SUM          0          1          1          2

Series:
DRIVE      ANIME       DOCU         TV
hdd01          0          0          0
hdd02          0          0          2
hdd03          0          0          0
hdd04          0          0          0
hdd05          0          0          0
hdd06          0          0          0
hdd07          1          0          0
  SUM          1          0          2"
}
