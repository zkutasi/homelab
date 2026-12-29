# shellcheck shell=bash
# shellcheck disable=SC2034 # the scripts that source this file use the versions
# Sourced by _tests/run.sh and the Kubernetes render: the versions of the tools in the bats image, pinned on their
# own (not with the control host's or the cluster's versions), and the image's build.

# renovate: datasource=docker depName=bats/bats
BATS_VERSION="1.14.0"
# promtool's, for the PrometheusRules and the textfile collectors' outputs
# renovate: datasource=docker depName=quay.io/prometheus/prometheus
PROMETHEUS_VERSION="v3.17.0-distroless"
# The Terraform projects' checks and tests, and their linter
# renovate: datasource=docker depName=hashicorp/terraform
TERRAFORM_VERSION="1.17.3"
# renovate: datasource=docker depName=ghcr.io/terraform-linters/tflint
TFLINT_VERSION="v0.66.0"
# renovate: datasource=github-releases depName=getsops/sops extractVersion=^v(?<version>.+)$
SOPS_VERSION="3.10.2"
# renovate: datasource=github-releases depName=FiloSottile/age extractVersion=^v(?<version>.+)$
AGE_VERSION="1.2.1"
# renovate: datasource=github-releases depName=mikefarah/yq extractVersion=^v(?<version>.+)$
YQ_VERSION="4.47.2"
# renovate: datasource=github-releases depName=kubernetes-sigs/kustomize extractVersion=^kustomize/v(?<version>.+)$
KUSTOMIZE_VERSION="5.7.1"
# renovate: datasource=github-releases depName=helm/helm extractVersion=^v(?<version>.+)$
HELM_VERSION="3.17.3"
# renovate: datasource=github-releases depName=kubernetes/kubernetes extractVersion=^v(?<version>.+)$
KUBECTL_VERSION="1.34.13"
# renovate: datasource=github-releases depName=yannh/kubeconform extractVersion=^v(?<version>.+)$
KUBECONFORM_VERSION="0.7.0"

# build_image <image> <Dockerfile> <hash input> [<docker build option>...]: builds the image from the Dockerfile
# alone (no context), unless it was built from the same Dockerfile, options and hash input (their hash is a label),
# and removes the image it replaces
function build_image() {
  local IMAGE=$1 DOCKERFILE=$2 HASH_INPUT=$3 HASH OLD_IMAGE
  shift 3
  HASH=$({ cat "${DOCKERFILE}"; echo "${HASH_INPUT} $*"; } | sha256sum | cut -c1-16)
  [ "$(docker image inspect -f '{{index .Config.Labels "homelab.dockerfile"}}' "${IMAGE}" 2>/dev/null)" = "${HASH}" ] \
    && return 0
  OLD_IMAGE=$(docker image inspect -f '{{.Id}}' "${IMAGE}" 2>/dev/null)
  echo "INFO: Building ${IMAGE}..."
  if ! docker build -q "$@" --label "homelab.dockerfile=${HASH}" -t "${IMAGE}" - < "${DOCKERFILE}" > /dev/null; then
    echo "ERROR: Could not build ${IMAGE}"
    return 1
  fi
  if [ -n "${OLD_IMAGE}" ] && [ "${OLD_IMAGE}" != "$(docker image inspect -f '{{.Id}}' "${IMAGE}")" ]; then
    docker rmi "${OLD_IMAGE}" > /dev/null 2>&1
  fi
  return 0
}

# build_bats_image: builds the bats image, which the bats tests and the Kubernetes render run in, and sets BATS_IMAGE
function build_bats_image() {
  BATS_IMAGE=homelab-bats:testing
  build_image "${BATS_IMAGE}" "$(dirname "${BASH_SOURCE[0]}")/bats/Dockerfile" "" \
    --build-arg "BATS_VERSION=${BATS_VERSION}" --build-arg "PROMETHEUS_VERSION=${PROMETHEUS_VERSION}" \
    --build-arg "SOPS_VERSION=${SOPS_VERSION}" --build-arg "AGE_VERSION=${AGE_VERSION}" \
    --build-arg "YQ_VERSION=${YQ_VERSION}" --build-arg "KUSTOMIZE_VERSION=${KUSTOMIZE_VERSION}" \
    --build-arg "HELM_VERSION=${HELM_VERSION}" --build-arg "KUBECTL_VERSION=${KUBECTL_VERSION}" \
    --build-arg "KUBECONFORM_VERSION=${KUBECONFORM_VERSION}"
}
