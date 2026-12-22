#!/bin/bash

function usage() {
    echo "Usage: $0 [--base <folder>]"
    echo ""
    echo "Counts the albums and EPs per release year under the music folder."
    echo ""
    echo "Options:"
    echo "  --base <folder>   The music folder holding Albums and EPs (default: /mnt/Music)"
    echo "  --help            Display this help message"
}

function require_value() {
  if [ -z "$2" ] || [[ "$2" == --* ]]; then
    echo "ERROR: $1 needs a value"
    usage
    exit 1
  fi
}

BASE=/mnt/Music

while [ $# -ge 1 ]; do
  case "$1" in
    --base)
      require_value "$1" "$2"
      BASE=$2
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

for d in Albums EPs; do
  dd="${BASE}/$d"
  echo "Directory ${dd}"
  find ${dd}  -maxdepth 1 | grep -E -o "\([[:digit:]]{4} - .*\)$|\([[:digit:]]{4}\)" | sed 's/(//' | cut -c1-4 | sort | uniq -c
done
