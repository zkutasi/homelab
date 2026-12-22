#!/usr/bin/env bats
# The OMV host's hasher, writing sha1 files next to the .mkv files of a folder, a single file or all disks
# covers: basics/scripts/templates/omv/hasher.sh.j2

load helpers

HASHER=basics/scripts/templates/omv/hasher.sh.j2

# render_script <labels>: the template rendered with the given data disks' labels; a leftover expression fails the test
function render_script() {
  sed "s#{{ omv_data_disks | join(' ') }}#$1#" "${REPO_ROOT}/${HASHER}" > "${SCRIPT}"
  run grep -F -e '{{' -e '{%' "${SCRIPT}"
  assert_failure
  chmod +x "${SCRIPT}"
}

setup() {
  setup_fake_repo
  SCRIPT="${BATS_TEST_TMPDIR}/hasher.sh"
  render_script "hdd01 hdd02 hdd03 hdd04 hdd05 hdd06 hdd07"
  MEDIA="${BATS_TEST_TMPDIR}/media"
  mkdir -p "${MEDIA}/Movies/Some Movie (2024)" "${MEDIA}/Movies/Other Movie"
  echo movie > "${MEDIA}/Movies/Some Movie (2024)/Some Movie (2024).mkv"
  echo subtitle > "${MEDIA}/Movies/Some Movie (2024)/Some Movie (2024).srt"
  echo other > "${MEDIA}/Movies/Other Movie/Other Movie.mkv"
}

# assert_hashed <mkv file>: its .sha holds the sha1 of the file under its own name, as sha1sum -c checks it
function assert_hashed() {
  run sh -c 'cd "$(dirname "$1")" && sha1sum -c "$(basename "$1").sha"' _ "$1"
  assert_success
  assert_output "$(basename "$1"): OK"
}

@test "--help prints the usage" {
  run "${SCRIPT}" --help
  assert_success
  assert_output --partial "Usage:"
}

@test "more than one argument is refused" {
  run "${SCRIPT}" one two
  assert_failure 1
  assert_output "ERROR: Too many arguments!"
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

@test "it hashes every .mkv of the folder and nothing else" {
  run "${SCRIPT}" "${MEDIA}/Movies"
  assert_success
  assert_line --regexp '^\[[12]/2\] Creating SHA hash for .*/Some Movie \(2024\)\.mkv\.\.\.$'
  assert_line --regexp '^\[[12]/2\] Creating SHA hash for .*/Other Movie\.mkv\.\.\.$'
  assert_hashed "${MEDIA}/Movies/Some Movie (2024)/Some Movie (2024).mkv"
  assert_hashed "${MEDIA}/Movies/Other Movie/Other Movie.mkv"
  [ ! -e "${MEDIA}/Movies/Some Movie (2024)/Some Movie (2024).srt.sha" ]
}

@test "a single .mkv file, as a single-file torrent passes it, gets its hash" {
  run "${SCRIPT}" "${MEDIA}/Movies/Other Movie/Other Movie.mkv"
  assert_success
  assert_output "[1/1] Creating SHA hash for ${MEDIA}/Movies/Other Movie/Other Movie.mkv..."
  assert_hashed "${MEDIA}/Movies/Other Movie/Other Movie.mkv"
  [ ! -e "${MEDIA}/Movies/Some Movie (2024)/Some Movie (2024).mkv.sha" ]
}

@test "an existing hash is kept, an empty one is written again" {
  echo keep > "${MEDIA}/Movies/Other Movie/Other Movie.mkv.sha"
  : > "${MEDIA}/Movies/Some Movie (2024)/Some Movie (2024).mkv.sha"
  run "${SCRIPT}" "${MEDIA}/Movies"
  assert_success
  assert_line --regexp '^\[[12]/2\] .*/Other Movie\.mkv already has a SHA hash$'
  assert_line --regexp '^\[[12]/2\] Creating SHA hash for .*/Some Movie \(2024\)\.mkv\.\.\.$'
  run cat "${MEDIA}/Movies/Other Movie/Other Movie.mkv.sha"
  assert_output keep
  assert_hashed "${MEDIA}/Movies/Some Movie (2024)/Some Movie (2024).mkv"
}

@test "without a folder it walks the media folders of the seven data disks" {
  DRIVE_DIR="${BATS_TEST_TMPDIR}/hdd0"
  for DISK in 1 2 3 4 5 6 7; do
    for TYPE in Animation Anime Docu Movies AnimeSeries DocuSeries TVSeries; do
      mkdir -p "${DRIVE_DIR}${DISK}/${TYPE}"
    done
  done
  echo first > "${DRIVE_DIR}1/Movies/First.mkv"
  echo last > "${DRIVE_DIR}7/TVSeries/Last.mkv"
  # Outside the media folders and on the parity disk: left alone
  echo other > "${DRIVE_DIR}1/Other.mkv"
  mkdir -p "${DRIVE_DIR}8/Movies"
  echo parity > "${DRIVE_DIR}8/Movies/Parity.mkv"
  run "${SCRIPT}" --drive-dir "${BATS_TEST_TMPDIR}/"
  assert_success
  assert_line "Handling drive ${DRIVE_DIR}1..."
  assert_line "Handling drive ${DRIVE_DIR}7..."
  refute_line --partial "Handling drive ${DRIVE_DIR}8"
  assert_hashed "${DRIVE_DIR}1/Movies/First.mkv"
  assert_hashed "${DRIVE_DIR}7/TVSeries/Last.mkv"
  [ ! -e "${DRIVE_DIR}1/Other.mkv.sha" ]
  [ ! -e "${DRIVE_DIR}8/Movies/Parity.mkv.sha" ]
}

@test "all disks means the inventory's data disks, in its order" {
  render_script "hdd07 hdd03"
  mkdir -p "${BATS_TEST_TMPDIR}/hdd01/Movies" "${BATS_TEST_TMPDIR}/hdd03/Movies" "${BATS_TEST_TMPDIR}/hdd07/Movies"
  echo listed > "${BATS_TEST_TMPDIR}/hdd03/Movies/Listed.mkv"
  echo unlisted > "${BATS_TEST_TMPDIR}/hdd01/Movies/Unlisted.mkv"
  run "${SCRIPT}" --drive-dir "${BATS_TEST_TMPDIR}/"
  assert_success
  # The missing type folders aside, the disks in the inventory's order
  run grep '^Handling drive' <<< "${output}"
  assert_output "Handling drive ${BATS_TEST_TMPDIR}/hdd07...
Handling drive ${BATS_TEST_TMPDIR}/hdd03..."
  assert_hashed "${BATS_TEST_TMPDIR}/hdd03/Movies/Listed.mkv"
  [ ! -e "${BATS_TEST_TMPDIR}/hdd01/Movies/Unlisted.mkv.sha" ]
}
