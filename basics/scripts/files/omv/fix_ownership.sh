#!/bin/bash

function usage() {
    echo "Usage: $0 [--drive-dir <prefix>]"
    echo ""
    echo "Gives the media folders on the data disks (hdd01-hdd07) and everything in them to qta:users, folders 0750 and files 0640, using sudo."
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

USER=qta
GROUP=users

DISKS=$(seq 1 7 | sed "s,^,${DRIVE_DIR},")
MEDIA="Animation Anime AnimeSeries Docu DocuSeries Movies TVSeries Shorts Excercise OtherMedia"

FOLDERS=$(for DISK in ${DISKS}; do
  for M in ${MEDIA}; do
    [ -d "${DISK}/${M}" ] && echo "${DISK}/${M}"
  done
done)

# Without folders, find would fall back to the current folder
if [ -z "${FOLDERS}" ]; then
  echo "ERROR: none of the media folders exist on the data disks"
  exit 1
fi

echo "Finding files not owned by ${USER}..."
sudo find ${FOLDERS} \! -user ${USER} -print

echo "Fixing the ownerships..."
sudo chown -R ${USER}:${GROUP} ${FOLDERS}
sudo find ${FOLDERS} -type d -exec chmod 0750 {} +
sudo find ${FOLDERS} -type f -exec chmod 0640 {} +

echo "Rechecking..."
sudo find ${FOLDERS} \! -user ${USER} -print

echo "DONE"
