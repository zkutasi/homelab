#!/bin/bash

# This script tries to summarize the state of subtitles in every HDD, for Movies
# It expects Hungarian subtitles, with suffix of '.HUN.srt'
# If the Movie has embedded subtitles, mark it with '.HUN.srt.inside'
# Requirements:
#    - Setting up the DRIVE_DIR variable properly, so you end up with a list of your disks to scan.
# Arguments: see --help

function usage() {
    echo "Usage: $0 [-s|--summary] [-v|--verbose] [-d|--disk <disk>]"
    echo ""
    echo "Summarizes the Hungarian subtitles of the movies, per disk."
}

function require_value() {
  if [ -z "$2" ] || [[ "$2" == --* ]]; then
    echo "ERROR: $1 needs a value"
    usage
    exit 1
  fi
}

# The data disks' mount points without their number (hdd08 is the parity disk)
DRIVE_DIR="${SUBTITLES_DRIVE_DIR:-/srv/dev-disk-by-label-hdd0}"


function process_path()
{
  local count=0
  local subbed=0
  local nonsubbed=0
  local inside=0
  local path=$1
  local hdd=$2
  while read -r line; do
    local bn
    bn=$(basename "${line}")
    local srtbasename="${line%.*}"
    local substatus=""
    ((count++))
    tobehandled=0
    if [ -f "${srtbasename}.HUN.srt" ]; then
      substatus=SUBBED
      ((subbed++))
    elif [ -f "${srtbasename}.HUN.srt.inside" ]; then
      substatus=INSIDE
      ((inside++))
    else
      tobehandled=1
      substatus=SUBMISSING
      ((nonsubbed++))
    fi
    if [ ${tobehandled} -eq 1 ] && [ ${summary} -eq 0 ]; then
      printf "%10s %100s %12s\n" "${hdd}" "${bn}" "${substatus}"
    fi
  done < <(find ${path} -iname '*.mkv' | grep -vi "sample")
  if [ ${summary} -eq 1 ]; then
    printf "%10s %10d %10d %10d %10d\n" "${hdd}" "${count}" "${subbed}" "${inside}" "${nonsubbed}"
  fi
}


summary=1
disk=""
while [[ $# -gt 0 ]]; do
  case $1 in
    --help)
      usage
      exit 0
      ;;
    -s|--summary)
      summary=1
      shift
      ;;
    -v|--verbose)
      summary=0
      shift
      ;;
    -d|--disk)
      require_value "$1" "$2"
      shift
      disk=$1
      shift
      ;;
    *)
      echo "ERROR: unknown parameter \"$1\""
      usage
      exit 1
      ;;
  esac
done



if [ ${summary} -eq 1 ]; then
  printf "%10s %10s %10s %10s %10s\n" "HDDNAME" "COUNT" "SUBBED" "INSIDE" "NONSUBBED"
else
  printf "\n"
fi
for drive in $(seq 1 7 | sed "s,^,${DRIVE_DIR},"); do
  # The disk's label, as --disk matches it
  rowkey=$(echo "${drive}" | sed 's;.*dev-disk-by-label-;;')
  if [ -z "${disk}" ] || [[ "${rowkey}" == *"${disk}"* ]]; then
    process_path "${drive}/Movies/" "${rowkey}"
  fi
done
