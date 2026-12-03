#!/bin/bash

CNPG_REPO_URL=https://cloudnative-pg.github.io/charts
# renovate: datasource=helm depName=cluster registryUrl=https://cloudnative-pg.github.io/charts
CNPG_CLUSTER_CHART_VERSION=0.8.1

APP=app
CHART_NAME=
DEBUG=0
DEPLOYMENT_TYPE=helm
EXTRA_MANIFESTS=1
EXTRA_VALUES_FILES=()
FAILED=0
KUBE_VERSION=
LATEST=0
NS=
POST_RENDERER=
QUIET=0
RELEASE_NAME=
REPO_NAME=
REPO_URL=
TEMPLATE=0
TEMPLATE_OUTPUT=
VERSION=

function usage() {
    cat <<EOF
Usage: $0 --chart-name <chart-name> --namespace <namespace> --release-name <release-name> [--app <app-name>] [--type <helm|truecharts|local>] [--repo-url <repo-url>] [--extra-values <file>] [--latest] [--no-extra-manifests] [--post-renderer <post-renderer>] [--template] [--template-output <file>] [--kube-version <version>] [--debug] [--quiet] [--version <version>]

Options:
  --app <app-name>            Name of the application (default: app)
  --chart-name <chart-name>   Name of the Helm chart (e.g., stable/mychart or oci://oci.trueforge.org/truecharts/<app-name>) (required)
  --debug                     Pass --debug to helm for verbose output
  --extra-values <file>       Additional values file to pass to helm (can be specified multiple times, must exist)
  --kube-version <version>    Kubernetes version the chart is templated for (only with --template; an install asks the cluster)
  --latest                   Use the latest chart version instead of the deployed one (ignored when --version is given)
  --namespace <namespace>     Kubernetes namespace to deploy to (required)
  --no-extra-manifests        Do not apply the ./extra-manifests folder (e.g. when deploying a helper chart for an App)
  --post-renderer <post-renderer> Helm post-renderer script to modify manifests before deployment
  --quiet                     Leave out the chart's notes from Helm's output
  --release-name <release-name> Helm release name (required)
  --repo-url <repo-url>       URL of the Helm chart repository (required for helm deployment type)
  --template                  Template out the results for testing, do not deploy
  --template-output <file>    Like --template, but write the rendered YAML into the file instead of stdout
  --type <type>               Type of deployment. Can be either of the following:
                                - helm         : for public Helm charts (default)
                                - truecharts   : for existing Truecharts helm chart
                                - local        : for local Truecharts helm chart
  --version <version>         Specific chart version to deploy (default: current or latest if not installed)
EOF
}

function require_value() {
  if [ -z "$2" ] || [[ "$2" == --* ]]; then
    echo "ERROR: $1 needs a value"
    usage
    exit 1
  fi
}

while [ $# -ge 1 ]; do
  case "$1" in
    --app)
      require_value "$1" "$2"
      shift
      APP=$1
      ;;
    --chart-name)
      require_value "$1" "$2"
      shift
      CHART_NAME=$1
      ;;
    --debug)
      DEBUG=1
      ;;
    --extra-values)
      require_value "$1" "$2"
      shift
      EXTRA_VALUES_FILES+=("$1")
      ;;
    --kube-version)
      require_value "$1" "$2"
      shift
      KUBE_VERSION=$1
      ;;
    --latest)
      LATEST=1
      ;;
    --namespace)
      require_value "$1" "$2"
      shift
      NS=$1
      ;;
    --no-extra-manifests)
      EXTRA_MANIFESTS=0
      ;;
    --quiet)
      QUIET=1
      ;;
    --post-renderer)
      require_value "$1" "$2"
      shift
      POST_RENDERER=$1
      ;;
    --release-name)
      require_value "$1" "$2"
      shift
      RELEASE_NAME=$1
      ;;
    --repo-url)
      require_value "$1" "$2"
      shift
      REPO_URL=$1
      ;;
    --template)
      TEMPLATE=1
      ;;
    --template-output)
      require_value "$1" "$2"
      shift
      TEMPLATE=1
      TEMPLATE_OUTPUT=$1
      ;;
    --type)
      require_value "$1" "$2"
      shift
      DEPLOYMENT_TYPE=$1
      ;;
    --version)
      require_value "$1" "$2"
      shift
      VERSION=$1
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

[ -z "${APP}" ] && echo "ERROR: APP must be set" && exit 1
VALUE_FILES=()
for valuefile in "${APP}-values.yaml" "${APP}-values-private.yaml" "${APP}-values-dimensioning.yaml"; do
  if [ -f "${valuefile}" ]; then
    VALUE_FILES+=(--values "${valuefile}")
  else
    echo "INFO: No values file ${valuefile} found, skipping"
  fi
done
for valuefile in "${EXTRA_VALUES_FILES[@]}"; do
  [ ! -f "${valuefile}" ] && echo "ERROR: Extra values file ${valuefile} not found" && exit 1
  VALUE_FILES+=(--values "${valuefile}")
done

[ -z "${DEPLOYMENT_TYPE}" ] && echo "ERROR: Deployment type must be set" && exit 1
if [ "${DEPLOYMENT_TYPE}" == "truecharts" ]; then
  [ -z "${CHART_NAME}" ] && echo "ERROR: Chart name must be specified for truecharts deployment" && exit 1
  [ -z "${NS}" ] && echo "ERROR: Namespace must be specified for truecharts deployment" && exit 1
  [ -z "${RELEASE_NAME}" ] && echo "ERROR: Release name must be specified for truecharts deployment" && exit 1
elif [ "${DEPLOYMENT_TYPE}" == "helm" ]; then
  [ -z "${CHART_NAME}" ] && echo "ERROR: Chart name must be specified for helm deployment" && exit 1
  if [[ "${CHART_NAME}" != "oci://"* ]]; then
    [ -z "${REPO_URL}" ] && echo "ERROR: Repo URL must be specified for helm deployment if not OCI chart is used" && exit 1
  fi
  [ -z "${NS}" ] && echo "ERROR: Namespace must be specified for helm deployment" && exit 1
  [ -z "${RELEASE_NAME}" ] && echo "ERROR: Release name must be specified for helm deployment" && exit 1
  REPO_NAME=$(echo "${CHART_NAME}" | cut -d'/' -f1)
elif [ "${DEPLOYMENT_TYPE}" == "local" ]; then
  [ -z "${CHART_NAME}" ] && echo "ERROR: Chart name must be specified for helm deployment" && exit 1
  [ -z "${NS}" ] && echo "ERROR: Namespace must be specified for helm deployment" && exit 1
  [ -z "${RELEASE_NAME}" ] && echo "ERROR: Release name must be specified for helm deployment" && exit 1
  LATEST=1
else
  echo "ERROR: Invalid deployment type. Must be 'helm' or 'truecharts' or 'local'" && exit 1
fi

if [ "${DEPLOYMENT_TYPE}" == "helm" ] && [[ "${CHART_NAME}" != "oci://"* ]]; then
  echo "Add the helm repo if not already added..."
  if helm repo list | grep -q "^${REPO_NAME}[[:space:]]"; then
    echo "Helm repo ${REPO_NAME} already added."
  else
    helm repo add "${REPO_NAME}" "${REPO_URL}"
  fi
  echo "Update the added helm repo..."
  helm repo update "${REPO_NAME}"
fi

# Only a real install keeps the deployed version; templating never needs the cluster
if [ -z "${VERSION}" ] && [ ${LATEST} -eq 0 ] && [ "${TEMPLATE}" -eq 0 ]; then
  echo "Trying to figure out the current version..."
  current=$(helm -n "$NS" get metadata "${RELEASE_NAME}" | grep ^VERSION | awk '{print $NF}')
  if [ -n "${current}" ]; then
    echo "Current version is ${current}"
    VERSION=${current}
  else
    echo "No current version found."
  fi
fi

if [ -z "${VERSION}" ]; then
  echo "Trying to figure out the latest version..."
  if [ "${DEPLOYMENT_TYPE}" == "truecharts" ] || [ "${DEPLOYMENT_TYPE}" == "helm" ]; then
    latest=$(helm show chart "${CHART_NAME}" | yq '.version // ""')
  elif [ "${DEPLOYMENT_TYPE}" == "local" ]; then
    latest=local
  fi
  echo "Latest version is ${latest}"
  VERSION=${latest}
fi

[ -z "${VERSION}" ] && echo "ERROR: No version specified" && exit 1

if [ "${DEPLOYMENT_TYPE}" == "local" ]; then
  DEPENDENCIES=$(helm dependency list "${CHART_NAME}" 2>&1)
  if [ $? -ne 0 ] || awk 'NR > 1 && NF && $0 !~ /[[:space:]]ok[[:space:]]*$/ { found = 1 } END { exit !found }' <<< "${DEPENDENCIES}"; then
    echo "INFO: Running helm dependency update for the local chart..."
    helm dependency update "${CHART_NAME}"
  else
    echo "INFO: The local chart's dependencies are in place"
  fi
fi

CMD=("${RELEASE_NAME}" "${CHART_NAME}"
    --version "${VERSION}"
    --namespace "$NS"
    --create-namespace
    "${VALUE_FILES[@]}")

if [ "${DEBUG}" -eq 1 ]; then
  CMD+=(--debug)
fi

if [ -n "${POST_RENDERER}" ]; then
  CMD+=(--post-renderer "${POST_RENDERER}")
fi

if [ "${TEMPLATE}" -eq 0 ]; then
  echo "Install helm chart..."
  CMD=(helm upgrade --install "${CMD[@]}")
  [ "${QUIET}" -eq 1 ] && CMD+=(--hide-notes)
else
  echo "Template out the result..."
  CMD=(helm template "${CMD[@]}")
  [ -n "${KUBE_VERSION}" ] && CMD+=(--kube-version "${KUBE_VERSION}")
fi
echo "Executing command: ${CMD[*]}"
if [ -n "${TEMPLATE_OUTPUT}" ]; then
  if ! "${CMD[@]}" > "${TEMPLATE_OUTPUT}"; then
    echo "ERROR: helm failed"
    exit 1
  fi
elif ! "${CMD[@]}"; then
  echo "ERROR: helm failed, not applying anything else"
  exit 1
fi

if [ "${TEMPLATE}" -eq 0 ] && { [ "${DEPLOYMENT_TYPE}" == "truecharts" ] || [ "${DEPLOYMENT_TYPE}" == "local" ]; }; then
  cnpg_clusters=$(helm -n "${NS}" get values -a "${RELEASE_NAME}" \
    | yq '.cnpg // {} | to_entries | .[] | select(.value.enabled == true) | .key')
  for cnpg_clustername in ${cnpg_clusters}; do
    echo "Deploying Prometheus rules for CNPG cluster ${cnpg_clustername}..."
    CMD=(helm template
      --release-name "${RELEASE_NAME}-cnpg"
      --namespace "$NS"
      --set "nameOverride=${cnpg_clustername}"
      --set cluster.monitoring.enabled=true
      --set "cluster.monitoring.prometheusRule.excludeRules[0]=CNPGClusterHAWarning"
      --set "cluster.monitoring.prometheusRule.excludeRules[1]=CNPGClusterHACritical"
      --show-only templates/prometheus-rule.yaml
      --repo "${CNPG_REPO_URL}"
      --version "${CNPG_CLUSTER_CHART_VERSION}"
      cluster)
    echo "Executing command: ${CMD[*]}"
    "${CMD[@]}" | kubectl apply -f -
    # Either side of the pipe failing counts; PIPESTATUS is saved first, as the next command resets it
    PIPE_RESULTS=("${PIPESTATUS[@]}")
    [ "${PIPE_RESULTS[0]}" -eq 0 ] && [ "${PIPE_RESULTS[1]}" -eq 0 ] || FAILED=1
  done
fi

if [ "${TEMPLATE}" -eq 0 ] && [ "${EXTRA_MANIFESTS}" -eq 1 ]; then
  echo "Apply additional manifests, if any..."
  if [ -d "./extra-manifests" ]; then
    while read -r line; do
      kubectl apply -f "$line" -n "$NS" || FAILED=1
    done < <(find ./extra-manifests -type f -name "*.yaml" | sort)
  fi
fi

exit "${FAILED}"
