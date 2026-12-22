#!/usr/bin/env bats
# The htpc host's count of albums and EPs per release year, on a fake music folder
# covers: basics/scripts/files/htpc/music_stats.sh

load helpers

STATS=basics/scripts/files/htpc/music_stats.sh

setup() {
  setup_fake_repo
  copy_into_repo "${STATS}"
  SCRIPT="${FAKE_REPO}/${STATS}"
  export MUSIC_STATS_BASE="${BATS_TEST_TMPDIR}/Music"
  mkdir -p "${MUSIC_STATS_BASE}/Albums" "${MUSIC_STATS_BASE}/EPs"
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

@test "it counts the releases per year from the folder names, edition notes included, without a year skipped" {
  mkdir -p "${MUSIC_STATS_BASE}/Albums/Artist - First (1999)" "${MUSIC_STATS_BASE}/Albums/Artist - Second (1999 - Remaster)" \
    "${MUSIC_STATS_BASE}/Albums/Other - Third (2001)" "${MUSIC_STATS_BASE}/Albums/Other - No Year" \
    "${MUSIC_STATS_BASE}/EPs/Artist - Short (2010)"
  # Only the release folders count, not what they hold
  mkdir -p "${MUSIC_STATS_BASE}/Albums/Artist - First (1999)/CD 1 (1998)"
  run "${SCRIPT}"
  assert_success
  assert_output "Directory ${MUSIC_STATS_BASE}/Albums
      2 1999
      1 2001
Directory ${MUSIC_STATS_BASE}/EPs
      1 2010"
}
