#!/bin/bash

# This script tries to quickly parse the NAS's given HDDs, given directories
# and counts how many unique media-elements there are (movies, series, etc...)
# Requirements:
#    - A sane and simple naming convention for the drives:
#      > Labelled for example hddXX, where XX goes 01,02,03,...
#      > Mounted by label with a sane naming convention
#    - Setting up the DRIVE_DIR (or --drive-dir), DRIVES and LABELS variables properly, so you end up with a list of your drives and labels
#      Of course if you have mounts and labels all around the place, give them manually
#    - A sane directory structure, same on every HDD (Movies, Animation, Anime, Docu, etc...)
# Arguments: NONE

function usage() {
    echo "Usage: $0 [--drive-dir <prefix>]"
    echo ""
    echo "Counts the unique media items (movies, series, etc.) per directory on the NAS disks."
    echo ""
    echo "Options:"
    echo "  --drive-dir <prefix>   The data disks' mount points without their number (default: /srv/dev-disk-by-label-hdd0)"
    echo "  --help                 Display this help message"
}

function require_value() {
  if [ -z "$2" ] || [[ "$2" == --* ]]; then
    echo "ERROR: $1 needs a value"
    usage
    exit 1
  fi
}

# The data disks' mount points without their number (hdd08 is the parity disk)
DRIVE_DIR=/srv/dev-disk-by-label-hdd0

while [ $# -ge 1 ]; do
  case "$1" in
    --drive-dir)
      require_value "$1" "$2"
      DRIVE_DIR=$2
      shift
      ;;
    --help)
      usage
      exit 0
      ;;
    *)
      echo "ERROR: unknown parameter \"$1\""
      usage
      exit 1
      ;;
  esac
  shift
done

DRIVES=$(seq -w 1 7 | sed "s,^,${DRIVE_DIR},")



FILTER="sample"

echo "Singles:"
printf "%5s %10s %10s %10s %10s\n" "DRIVE" "ANIMATION" "ANIME" "DOCU" "MOVIE"

declare -A number
declare -A sum
for drive in ${DRIVES}; do
  for type in Animation Anime Docu Movies; do
    number[${type}]=$(find ${drive}/${type} -type f -name '*.mkv' | grep -vi "${FILTER}" | wc -l)
    sum[${type}]=$((sum[${type}] + number[${type}]))
  done

  label=$(echo ${drive} | sed 's/.*-by-label-//')
  printf "%5s %10d %10d %10d %10d\n" "${label}" ${number[Animation]} ${number[Anime]} ${number[Docu]} ${number[Movies]}
done

printf "%5s %10d %10d %10d %10d\n" "SUM" ${sum[Animation]} ${sum[Anime]} ${sum[Docu]} ${sum[Movies]}


echo


echo "Series:"
printf "%5s %10s %10s %10s\n" "DRIVE" "ANIME" "DOCU" "TV"

declare -A number_s
declare -A sum_s
for drive in ${DRIVES}; do
  for type in AnimeSeries DocuSeries TVSeries; do
    number_s[${type}]=$(find ${drive}/${type} -mindepth 1 -maxdepth 1 -type d | wc -l)
    sum_s[${type}]=$((sum_s[${type}] + number_s[${type}]))
  done

  label=$(echo ${drive} | sed 's/.*-by-label-//')
  printf "%5s %10d %10d %10d\n" "${label}" ${number_s[AnimeSeries]} ${number_s[DocuSeries]} ${number_s[TVSeries]}
done

printf "%5s %10d %10d %10d\n" "SUM" ${sum_s[AnimeSeries]} ${sum_s[DocuSeries]} ${sum_s[TVSeries]}
