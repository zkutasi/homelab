#!/bin/bash

# This script creates a sha1 hash next to all of the movie files, if there is none already
# Requirements:
#    - A sane and simple naming convention for the drives:
#      > Labelled for example hddXX, where XX goes 01,02,03,...
#      > Mounted by label with a sane naming convention
#    - Setting up the drive_dir, drives variables properly, so you end up with a list of your required drives
#      Of course if you have mounts and labels all around the place, give them manually
#    - A sane directory structure, same on every HDD (Movies, Animation, Anime, Docu, etc...)
# Arguments: If a specific subfolder needs to be traversed, that folder, otherwise we traverse the whole host

function hash_all_mkv_files()
{
  path="$1"
  i=1
  num=$(find "${path}" -type f -name '*.mkv' | wc -l)
  while IFS= read -r file; do
    if [ -n "${file}" ]; then
      if [ ! -s "${file}.sha" ]; then
        filename=$(basename "${file}")
        dirname=$(dirname "${file}")
        echo "[${i}/${num}] Creating SHA hash for ${file}..."
        pushd "${dirname}" > /dev/null 2>&1 || exit 1
        sha1sum "${filename}" > "${filename}.sha"
        popd > /dev/null 2>&1 || exit 1
      else
        echo "[${i}/${num}] ${file} already has a SHA hash"
      fi
    fi
    ((i++))
  done < <(find "${path}" -type f -name '*.mkv')
}

function usage() {
  echo "Usage: $0 [--drive-dir <prefix>] [<folder>]"
  echo ""
  echo "Writes a sha1 hash next to every .mkv without one, in <folder> or on all disks."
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

FOLDER=""
while [ $# -ge 1 ]; do
  case "$1" in
    --help)
      usage
      exit 0
      ;;
    --drive-dir)
      require_value "$1" "$2"
      DRIVE_DIR=$2
      shift
      ;;
    --*)
      echo "ERROR: unknown parameter \"$1\""
      usage
      exit 1
      ;;
    *)
      if [ -n "${FOLDER}" ]; then
        echo "ERROR: Too many arguments!"
        exit 1
      fi
      FOLDER=$1
      ;;
  esac
  shift
done

if [ -n "${FOLDER}" ]; then
  hash_all_mkv_files "${FOLDER}"
else
  echo "Traversing all the disks..."
  drives=$(seq -w 1 7 | sed "s,^,${DRIVE_DIR},")

  for drive in ${drives}; do
    echo "Handling drive ${drive}..."
    for type in Animation Anime Docu Movies AnimeSeries DocuSeries TVSeries; do
      hash_all_mkv_files "${drive}/${type}"
    done
  done
fi
