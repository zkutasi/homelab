#!/bin/bash

function usage() {
    echo "Usage: $0 [--quiet]"
    echo ""
    echo "Installs ansible-navigator and ansible-builder with pipx, then builds the Ansible execution environment image."
    echo ""
    echo "Options:"
    echo "  --help    Display this help message"
    echo "  --quiet   Show only errors and the build's steps, instead of apt's, pipx's and the full build output"
}

APT_QUIET=()
PIPX_QUIET=()
BUILD_VERBOSITY=-vvv

while [ $# -ge 1 ]; do
  case "$1" in
    --help)
      usage
      exit 0
      ;;
    --quiet)
      APT_QUIET=(-qq)
      PIPX_QUIET=(--quiet)
      BUILD_VERBOSITY=-v1
      ;;
    *)
      echo "ERROR: unknown parameter \"$1\""
      usage
      exit 1
      ;;
  esac
  shift
done

REPO_ROOT="."
if command -v git >/dev/null 2>&1; then
  REPO_ROOT=$(git rev-parse --show-toplevel)
fi
EE_DIR="${REPO_ROOT}/automation/ansible/ansible-execution-environment"
EE_CONFIG="${EE_DIR}/execution-environment.yaml"
# renovate: datasource=pypi depName=ansible-navigator
NAVIGATOR_VERSION="26.11.0"
# renovate: datasource=pypi depName=ansible-builder
BUILDER_VERSION="3.1.1"

echo "Installing Ansible navigator..."
sudo apt-get install -y "${APT_QUIET[@]}" pipx
pipx install --force "${PIPX_QUIET[@]}" "ansible-navigator==${NAVIGATOR_VERSION}"
pipx install --force "${PIPX_QUIET[@]}" "ansible-builder==${BUILDER_VERSION}"

echo "Build the execution environment..."
ansible-builder build "${BUILD_VERBOSITY}" -f "${EE_CONFIG}" --context "${EE_DIR}/context" -t ansible-execution-environment:latest
