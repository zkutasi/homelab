#!/bin/bash

APP_ABOUT=
APP_DOCKER_COMPOSE_URL=
APP_ENV_SECRET_PLACEHOLDERS=()
APP_FOLDERNAME=
APP_HOMEPAGE=
APP_IMAGE_REPO=
APP_IMAGE_TAG=
APP_NAME=
APP_NAME_LOWERCASE=
APP_VAR_NAME=
APP_PORT=
APP_SOURCE_URL=
APP_TARGET_DIR=
APP_VERSION=

TYPE=docker
MAINTYPE=docker
SUBTYPE=

ANSIBLE_HOST=
INVENTORY=
INVENTORY_ADDED=()
REPO_ROOT=

# renovate: datasource=docker depName=oci.trueforge.org/truecharts/mariadb
MARIADB_CHART_VERSION="18.10.0"

function usage() {
  cat << EOF
Usage: $0 --foldername <foldername> --appname <appname> [--host <ansible_host>] [--type <type>] [--docker-compose-url <url>] [--inventory <inventory>]

Options:
  --foldername <foldername>   Specify the folder to create (required)
  --appname <appname>         Specify the application name to use as a replacement (required)
  --host <ansible_host>       Specify the Ansible host for deployment
  --type <type>               Specify the template type. Default: docker
                              can be either of the following:
                              - binary               : for binary and service based deployments
                              - docker               : for Docker Compose based deployments
                              - k8s.helm             : for Kubernetes based deployments with Helm charts
                              - k8s.kompose          : for Kubernetes based deployments with Kompose files
                              - k8s.kustomize        : for Kubernetes based deployments with Kustomize files
                              - k8s.truecharts       : for Kubernetes based deployments with existing Truecharts helm chart
                              - k8s.truecharts-local : for Kubernetes based deployments with non-existing Truecharts helm chart
  --docker-compose-url <url>  Download docker-compose.yaml from the given URL into the foldername
                              instead of requiring one to already be present there
  --inventory <inventory>     Path to an Ansible inventory. When given, sensitive environment
                              variables discovered during kickstart are appended to its
                              group_vars/all file as empty entries: move each one to the
                              right place in the inventory and fill in its value by hand

Requires curl, jq and the Go-based yq (mikefarah/yq v4); the Python yq wrapper doesn't work.
EOF
}

function require_value() {
  if [ -z "$2" ] || [[ "$2" == --* ]]; then
    echo "ERROR: $1 needs a value"
    usage
    exit 1
  fi
}

# Retries only on connectivity-related curl exit codes (DNS failure, connection
# refused/no route to host, timeout, SSL connect error, empty/dropped reply).
# HTTP-level failures (e.g. -f getting a 404) are returned immediately, since
# retrying those would just waste time on a deterministic outcome.
function curl_with_retry() {
  local max_attempts=3
  local delay=2
  local attempt=1
  local exit_code=0

  while [ "${attempt}" -le "${max_attempts}" ]; do
    curl "$@"
    exit_code=$?

    case "${exit_code}" in
      6 | 7 | 28 | 35 | 52 | 56)
        if [ "${attempt}" -lt "${max_attempts}" ]; then
          echo "WARNING: curl connectivity issue (exit code ${exit_code}), retrying in ${delay}s (attempt ${attempt}/${max_attempts}) ..." >&2
          sleep "${delay}"
          delay=$((delay * 2))
        fi
        ;;
      *)
        return "${exit_code}"
        ;;
    esac

    attempt=$((attempt + 1))
  done

  return "${exit_code}"
}

function fetch_docker_compose_and_repo_info() {
  [ -z "${APP_DOCKER_COMPOSE_URL}" ] && return

  if [[ "${APP_DOCKER_COMPOSE_URL}" == https://github.com/*/blob/* ]]; then
    APP_DOCKER_COMPOSE_URL=$(echo "${APP_DOCKER_COMPOSE_URL}" | sed -E 's#^https://github\.com/([^/]+)/([^/]+)/blob/(.+)$#https://raw.githubusercontent.com/\1/\2/\3#')
    echo "Converted GitHub blob URL to raw URL: '${APP_DOCKER_COMPOSE_URL}'"
  elif [[ "${APP_DOCKER_COMPOSE_URL}" == https://codeberg.org/*/src/* ]]; then
    APP_DOCKER_COMPOSE_URL=$(echo "${APP_DOCKER_COMPOSE_URL}" | sed -E 's#^https://codeberg\.org/([^/]+)/([^/]+)/src/(.+)$#https://codeberg.org/\1/\2/raw/\3#')
    echo "Converted Codeberg src URL to raw URL: '${APP_DOCKER_COMPOSE_URL}'"
  fi
  echo "Downloading docker-compose.yaml from '${APP_DOCKER_COMPOSE_URL}' ..."
  if ! curl_with_retry -sfL "${APP_DOCKER_COMPOSE_URL}" -o "${APP_TARGET_DIR}/docker-compose.yaml"; then
    echo "ERROR: Failed to download docker-compose.yaml from '${APP_DOCKER_COMPOSE_URL}'"
    exit 1
  fi

  if [[ "${APP_DOCKER_COMPOSE_URL}" == https://github.com/* || "${APP_DOCKER_COMPOSE_URL}" == https://raw.githubusercontent.com/* ]]; then
    local github_owner
    local github_repo
    local github_repo_info
    github_owner=$(echo "${APP_DOCKER_COMPOSE_URL}" | sed -nE 's#^https://(raw\.githubusercontent\.com|github\.com)/([^/]+)/([^/]+)/.*#\2#p')
    github_repo=$(echo "${APP_DOCKER_COMPOSE_URL}" | sed -nE 's#^https://(raw\.githubusercontent\.com|github\.com)/([^/]+)/([^/]+)/.*#\3#p')
    echo "Fetching repository information for '${github_owner}/${github_repo}' from GitHub ..."
    if github_repo_info=$(curl_with_retry -sf "https://api.github.com/repos/${github_owner}/${github_repo}"); then
      APP_ABOUT=$(echo "${github_repo_info}" | jq -r '
                (.description // "")
                | gsub("https?://\\S+"; "")
                | gsub("^\\s+|\\s+$"; "")
                | gsub("\\s+"; " ")
            ')
      APP_HOMEPAGE=$(echo "${github_repo_info}" | jq -r '.homepage // empty')
      APP_SOURCE_URL="https://github.com/${github_owner}/${github_repo}"
    else
      echo "WARNING: Could not fetch repository information for '${github_owner}/${github_repo}' from GitHub."
    fi

    local github_release_info
    echo "Fetching latest release information for '${github_owner}/${github_repo}' from GitHub ..."
    if github_release_info=$(curl_with_retry -sf "https://api.github.com/repos/${github_owner}/${github_repo}/releases/latest"); then
      APP_VERSION=$(echo "${github_release_info}" | jq -r '.tag_name // empty')
    else
      echo "WARNING: Could not fetch latest release information for '${github_owner}/${github_repo}' from GitHub."
    fi
  elif [[ "${APP_DOCKER_COMPOSE_URL}" == https://codeberg.org/* ]]; then
    local codeberg_owner
    local codeberg_repo
    local codeberg_repo_info
    codeberg_owner=$(echo "${APP_DOCKER_COMPOSE_URL}" | sed -nE 's#^https://codeberg\.org/([^/]+)/([^/]+)/.*#\1#p')
    codeberg_repo=$(echo "${APP_DOCKER_COMPOSE_URL}" | sed -nE 's#^https://codeberg\.org/([^/]+)/([^/]+)/.*#\2#p')
    echo "Fetching repository information for '${codeberg_owner}/${codeberg_repo}' from Codeberg ..."
    if codeberg_repo_info=$(curl_with_retry -sf "https://codeberg.org/api/v1/repos/${codeberg_owner}/${codeberg_repo}"); then
      APP_ABOUT=$(echo "${codeberg_repo_info}" | jq -r '
                (.description // "")
                | gsub("https?://\\S+"; "")
                | gsub("^\\s+|\\s+$"; "")
                | gsub("\\s+"; " ")
            ')
      APP_HOMEPAGE=$(echo "${codeberg_repo_info}" | jq -r '.website // empty')
      APP_SOURCE_URL="https://codeberg.org/${codeberg_owner}/${codeberg_repo}"
    else
      echo "WARNING: Could not fetch repository information for '${codeberg_owner}/${codeberg_repo}' from Codeberg."
    fi

    local codeberg_release_info
    echo "Fetching latest release information for '${codeberg_owner}/${codeberg_repo}' from Codeberg ..."
    if codeberg_release_info=$(curl_with_retry -sf "https://codeberg.org/api/v1/repos/${codeberg_owner}/${codeberg_repo}/releases/latest"); then
      APP_VERSION=$(echo "${codeberg_release_info}" | jq -r '.tag_name // empty')
    else
      echo "WARNING: Could not fetch latest release information for '${codeberg_owner}/${codeberg_repo}' from Codeberg."
    fi
  else
    echo "NOTE: Populating README.md from the repository's About section is not implemented for this URL's host; only GitHub and Codeberg URLs are supported."
  fi
}

# The compose service that is the app itself: the one named after the app, else the first
# one that isn't a known database image (upstream compose files can name it anything)
function main_service() {
  local -a app_services
  local service
  mapfile -t app_services < <(compose_app_services)
  [ "${#app_services[@]}" -eq 0 ] && return
  for service in "${app_services[@]}"; do
    if [ "${service}" == "${APP_NAME_LOWERCASE}" ]; then
      echo "${service}"
      return
    fi
  done
  echo "${app_services[0]}"
}

function preprocess_docker_compose() {
  [ -f "${APP_TARGET_DIR}/docker-compose.yaml" ] || return

  if ! yq -e '(.services | type) == "!!map" and (.services | length) > 0' "${APP_TARGET_DIR}/docker-compose.yaml" > /dev/null 2>&1; then
    echo "ERROR: docker-compose.yaml has no services, is it really a compose file?"
    exit 1
  fi

  echo "Resolving env variable defaults in docker-compose.yaml ..."
  sed -i -E 's/\$\{[A-Za-z_][A-Za-z0-9_]*:?-([^}]*)\}/\1/g' "${APP_TARGET_DIR}/docker-compose.yaml"

  echo "Turning unresolved variable references into placeholders ..."
  # ${VAR}, ${VAR:?msg} and $VAR (not $$VAR, compose's escape) -> <VAR>, repeated until none is
  # left so that adjacent references ($A$B) are all caught
  sed -i -E ':a; s/(^|[^$])\$\{([A-Za-z_][A-Za-z0-9_]*)(:?\?[^}]*)?\}/\1<\2>/; ta; :b; s/(^|[^$])\$([A-Za-z_][A-Za-z0-9_]*)/\1<\2>/; tb' "${APP_TARGET_DIR}/docker-compose.yaml"

  local service
  local env_file
  for service in $(yq '.services | keys | .[]' "${APP_TARGET_DIR}/docker-compose.yaml"); do
    for env_file in $(yq -r "(.services.${service}.env_file // []) | ([] + .)[] | (.path // .)" "${APP_TARGET_DIR}/docker-compose.yaml"); do
      echo "WARNING: '${service}' reads '${env_file}', which isn't deployed: add its variables to the environment by hand"
    done
    yq -i "del(.services.${service}.env_file)" "${APP_TARGET_DIR}/docker-compose.yaml"
  done

  if [ -n "${APP_VERSION}" ]; then
    # Only the main service follows the app's release; sidecars keep their own tags
    local main_service
    local current_image
    local new_tag
    main_service=$(main_service)
    if [ -n "${main_service}" ]; then
      current_image=$(yq -r ".services.${main_service}.image" "${APP_TARGET_DIR}/docker-compose.yaml")
      new_tag=$(release_tag_like "${APP_VERSION}" "$(image_tag "${current_image}")")
      echo "Updating '${main_service}' image tag to the latest released version '${new_tag}' ..."
      yq -i ".services.${main_service}.image = \"$(image_repo "${current_image}"):${new_tag}\"" "${APP_TARGET_DIR}/docker-compose.yaml"
    fi
  fi
}

# Escapes a value for the replacement side of a sed s|…|…| command ('\', '|' and '&')
function sed_escape() {
  printf '%s' "$1" | sed -e 's/[\\|&]/\\&/g'
}

# Prints each port of a compose service, keeping their order: the short form as written
# ("8080:80/udp"), the long form ({target: 80, protocol: udp}) as <target>/<protocol>
function compose_ports() {
  yq -r "(.services.${1}.ports // [])[] | with(select(tag == \"!!map\"); . = (.target | tostring) + \"/\" + (.protocol // \"tcp\"))" "${APP_TARGET_DIR}/docker-compose.yaml"
}

# Prints each volume of a compose service as <source>:<target>[:<mode>], keeping their
# order; the long form ({source: ./x, target: /x}) is turned into the short one
function compose_volumes() {
  yq -r "(.services.${1}.volumes // [])[] | with(select(tag == \"!!map\"); . = (.source // \"\") + \":\" + .target)" "${APP_TARGET_DIR}/docker-compose.yaml"
}

# What a compose image is, judged by the image's own name only (no registry, path, tag or
# digest), so helpers like postgres-exporter or redis-commander still count as App services
function image_kind() {
  local name="${1##*/}"
  name="${name%%[:@]*}"
  case "${name}" in
    postgres|postgresql|postgis|pgvecto-rs|pgvector|timescaledb|timescaledb-ha) echo "postgres" ;;
    mysql|mariadb|percona-server) echo "mysql" ;;
    redis|valkey|keydb|dragonfly|memcached) echo "cache" ;;
    mongo|mongodb) echo "other-db" ;;
    *) echo "app" ;;
  esac
}

# The compose services that are the App itself, in file order
function compose_app_services() {
  local service
  for service in $(yq '.services | keys | .[]' "${APP_TARGET_DIR}/docker-compose.yaml"); do
    if [ "$(image_kind "$(yq -r ".services.${service}.image" "${APP_TARGET_DIR}/docker-compose.yaml")")" == "app" ]; then
      echo "${service}"
    fi
  done
}

function image_repo() {
  local image="${1%%@*}"
  if [[ "${image##*/}" == *:* ]]; then
    echo "${image%:*}"
  else
    echo "${image}"
  fi
}

function image_tag() {
  local image="${1%%@*}"
  if [[ "${image##*/}" == *:* ]]; then
    echo "${image##*:}"
  else
    echo "latest"
  fi
}

# Writes the release name in the style of the image's current tag: with a
# leading 'v' only if the current tag has one
function release_tag_like() {
  if [[ "$2" == v[0-9]* ]]; then
    echo "v${1#v}"
  else
    echo "${1#v}"
  fi
}

function image_repo_link() {
  local image_path
  image_path=$(image_repo "$1")

  case "${image_path}" in
    ghcr.io/*)
      local ghcr_rest="${image_path#ghcr.io/}"
      local owner="${ghcr_rest%%/*}"
      local package="${ghcr_rest#*/}"
      local repo="${package%%/*}"
      echo "https://github.com/${owner}/${repo}/pkgs/container/${package//\//%2F}"
      ;;
    docker.io/*/*)
      echo "https://hub.docker.com/r/${image_path#docker.io/}"
      ;;
    docker.io/*)
      echo "https://hub.docker.com/_/${image_path#docker.io/}"
      ;;
    */*/*)
      # Third-party registry (host-prefixed path) - not Docker Hub or GHCR, skip.
      ;;
    */*)
      echo "https://hub.docker.com/r/${image_path}"
      ;;
    *)
      echo "https://hub.docker.com/_/${image_path}"
      ;;
  esac
}

function populate_readme() {
  [ -f "${APP_TARGET_DIR}/README.md" ] || return

  if [ -n "${APP_SOURCE_URL}" ]; then
    echo "Populating README.md with information from '${APP_SOURCE_URL}' ..."
    [ -n "${APP_ABOUT}" ] && sed -i "s|^A short introduction of the app\$|$(sed_escape "${APP_ABOUT}")|" "${APP_TARGET_DIR}/README.md"
    [ -n "${APP_HOMEPAGE}" ] && sed -i "s|^- ~~Official site~~\$|- [Official site]($(sed_escape "${APP_HOMEPAGE}"))|" "${APP_TARGET_DIR}/README.md"
    sed -i "s|^- ~~Source repository~~\$|- [Source repository]($(sed_escape "${APP_SOURCE_URL}"))|" "${APP_TARGET_DIR}/README.md"
  fi

  if [ -f "${APP_TARGET_DIR}/docker-compose.yaml" ]; then
    local service
    local image
    local link
    local -a services=()
    local -a links=()
    while IFS=$'\t' read -r service image; do
      [ "$(image_kind "${image}")" != "app" ] && continue
      link=$(image_repo_link "${image}")
      if [ -n "${link}" ]; then
        services+=("${service}")
        links+=("${link}")
      fi
    done < <(yq -o=json '.services' "${APP_TARGET_DIR}/docker-compose.yaml" | jq -r 'to_entries[] | .key + "\t" + .value.image')

    if [ "${#links[@]}" -eq 1 ]; then
      sed -i "s|^- ~~Image repo~~\$|- [Image repo]($(sed_escape "${links[0]}"))|" "${APP_TARGET_DIR}/README.md"
    elif [ "${#links[@]}" -gt 1 ]; then
      sed -i "s|^- ~~Image repo~~\$|- Image repo:|" "${APP_TARGET_DIR}/README.md"
      local i
      for ((i = ${#links[@]} - 1; i >= 0; i--)); do
        sed -i "/^- Image repo:\$/a\\  - [${services[${i}]}](${links[${i}]})" "${APP_TARGET_DIR}/README.md"
      done
    fi
  fi

  if [ "${#APP_ENV_SECRET_PLACEHOLDERS[@]}" -gt 0 ] && [ -f "${APP_TARGET_DIR}/variables.yaml" ]; then
    echo "Declaring sensitive environment variables in variables.yaml ..."
    local entry
    for entry in "${APP_ENV_SECRET_PLACEHOLDERS[@]}"; do
      # Mandatory, set in group_vars/all (see populate_inventory); the description is left to fill in by hand
      NAME="${entry#*=}" yq -i '.[strenv(NAME)] = {"required": true, "type": "string", "description": "<DESCRIPTION>"}' \
        "${APP_TARGET_DIR}/variables.yaml"
    done
  fi
  # The README's variable table, written from variables.yaml; a variable another App declares as well is reported,
  # to be turned into a reference ('from') by hand
  if [ -f "${APP_TARGET_DIR}/variables.yaml" ]; then
    local output
    if ! output=$("${REPO_ROOT}/_templates/variables-tables.sh" "${APP_TARGET_DIR#"${REPO_ROOT}"/}/variables.yaml"); then
      printf '%s\n' "${output}" | grep -v '^INFO: Updated'
      echo "WARNING: The variable table needs attention, see above"
    fi
  fi
}

function populate_inventory() {
  [ -z "${INVENTORY}" ] && return
  [ "${#APP_ENV_SECRET_PLACEHOLDERS[@]}" -eq 0 ] && return

  local inventory_vars_file="${INVENTORY}/group_vars/all"
  if [ ! -f "${inventory_vars_file}" ]; then
    echo "WARNING: Inventory group_vars/all file not found at '${inventory_vars_file}'. Skipping."
    return
  fi

  echo "Appending sensitive environment variables into '${inventory_vars_file}' ..."
  # A file without a final newline would glue the first new entry onto its last line
  [ -n "$(tail -c1 "${inventory_vars_file}")" ] && echo >> "${inventory_vars_file}"
  local entry
  local var_name
  local group
  local key
  for entry in "${APP_ENV_SECRET_PLACEHOLDERS[@]}"; do
    # An App's variables are one dictionary (app.key is app: {key: ...}), so a key goes at the end of its App's block
    var_name="${entry#*=}"
    group=${var_name%%.*}
    key=${var_name#*.}
    if awk -v group="${group}" -v key="${key}" '$0 == group ":" { inside = 1; next } inside && /^[^ ]/ { inside = 0 }
        inside && index($0, "  " key ":") == 1 { found = 1 } END { exit !found }' "${inventory_vars_file}"; then
      echo "Variable '${var_name}' already present in '${inventory_vars_file}', skipping."
      continue
    fi
    grep -qx "${group}:" "${inventory_vars_file}" || echo "${group}:" >> "${inventory_vars_file}"
    awk -v group="${group}" -v key="${key}" 'inside && /^[^ ]/ { print "  " key ":"; inside = 0 } { print }
        $0 == group ":" { inside = 1 } END { if (inside) print "  " key ":" }' "${inventory_vars_file}" \
      > "${inventory_vars_file}.new" && mv "${inventory_vars_file}.new" "${inventory_vars_file}"
    INVENTORY_ADDED+=("${var_name}")
  done
}

function note_test_inventory() {
  # A Docker App renders against its own test inventories, written by hand from its templates
  [ "${MAINTYPE}" == "docker" ] && [ -f "${APP_TARGET_DIR}/variables.yaml" ] || return
  echo "NOTE: Write the App's test inventories by hand, from what its templates use: a typical case first, in"
  echo "      ${APP_TARGET_DIR#"${REPO_ROOT}"/}/tests/inventories/typical/hosts.yaml, then edge cases (see the README)"
}

function swap_out_templates() {
  echo "Swap out templates ..."
  # This must stay the last step that touches file content: everything it substitutes in (Jinja
  # "{{ x }}" among them) is valid-but-different YAML flow-mapping syntax, and any yq -i call after
  # this point would silently reparse and corrupt it, as would happen if it ran before all the yq
  # manipulation in the kickstart_* functions was done. Keep all such substitutions here so this
  # guarantee only needs to be reasoned about in one place.
  local line
  local entry
  while read -r line; do
    sed -i "s|<APP_NAME_LOWERCASE>|$(sed_escape "${APP_NAME_LOWERCASE}")|g" "${line}"
    sed -i "s|<APP_VAR_NAME>|$(sed_escape "${APP_VAR_NAME}")|g" "${line}"
    sed -i "s|<APP_IMAGE_REPO>|$(sed_escape "${APP_IMAGE_REPO}")|g" "${line}"
    sed -i "s|<APP_IMAGE_TAG>|$(sed_escape "${APP_IMAGE_TAG}")|g" "${line}"
    sed -i "s|<APP_NAME>|$(sed_escape "${APP_NAME}")|g" "${line}"
    sed -i "s|<APP_FOLDERNAME>|$(sed_escape "${APP_FOLDERNAME}")|g" "${line}"
    if [ -n "${ANSIBLE_HOST}" ]; then
      sed -i "s|<ANSIBLE_HOST>|$(sed_escape "${ANSIBLE_HOST}")|g" "${line}"
    fi
    if [ -n "${APP_PORT}" ]; then
      sed -i "s|<APP_PORT>|$(sed_escape "${APP_PORT}")|g" "${line}"
    fi

    sed -i 's|PLACEHOLDER_ID|{{ id }}|g' "${line}"
    sed -i -E "s/PLACEHOLDER_SERVICE_IMAGE\[([^]]+)\]/{{ requested_image_version['\1'] }}/g" "${line}"
    sed -i "s|PLACEHOLDER_IMAGE_VERSION|$(sed_escape "{{ requested_image_version['${APP_NAME_LOWERCASE}'] }}")|g" "${line}"
    sed -i 's|PLACEHOLDER_PUID|{{ ansible_user_uid }}|g' "${line}"
    sed -i 's|PLACEHOLDER_GUID|{{ ansible_user_gid }}|g' "${line}"
    sed -i 's|PLACEHOLDER_TZ|{{ timezone }}|g' "${line}"
    sed -i 's|PLACEHOLDER_KUBERNETES_DOMAIN|{{ kubernetes.internal_domain }}|g' "${line}"
    sed -i 's|PLACEHOLDER_DOCKER_SOCK|{{ docker_socket_path }}|g' "${line}"
    sed -i 's|PLACEHOLDER_VOLUME_PATH|{{ docker_compose_rootdir }}/{{ docker_compose_projectname }}|g' "${line}"

    for entry in "${APP_ENV_SECRET_PLACEHOLDERS[@]}"; do
      # Whole words only: one placeholder can be the start of another (DB_PASSWORD, DB_PASSWORD_FILE)
      sed -i "s|\b${entry%%=*}\b|$(sed_escape "{{ ${entry#*=} }}")|" "${line}"
    done
  done < <(find "${APP_TARGET_DIR}" -type f)
}

function rename_files() {
  echo "Renaming files ..."
  if [[ "${TYPE}" == "binary" || "${TYPE}" == "docker" ]]; then
    mv "${APP_TARGET_DIR}/deploy.yaml" "${APP_TARGET_DIR}/deploy-${APP_NAME_LOWERCASE}.yaml"
    mv "${APP_TARGET_DIR}/undeploy.yaml" "${APP_TARGET_DIR}/undeploy-${APP_NAME_LOWERCASE}.yaml"
  fi
  if [ -f "${APP_TARGET_DIR}/config/templates/scrapeconfig-private.yaml.j2" ]; then
    mv "${APP_TARGET_DIR}/config/templates/scrapeconfig-private.yaml.j2" "${APP_TARGET_DIR}/config/templates/scrapeconfig-${APP_NAME_LOWERCASE}-private.yaml.j2"
  fi
}

# Whether an environment variable holds a secret, judged by its name.
# *_FILE variables only hold a path to a secret file, not the secret itself.
function is_secret_env() {
  local key=$1
  [[ "${key}" == *_FILE ]] && return 1
  [[ "${key}" =~ SECRET|PASSWORD|PASSWD|TOKEN|CREDENTIAL|PRIVATE|SALT|KEYS?($|_)|(^|_)(PASS|PW|PWD)(_|$) ]]
}

function kickstart_binary() {
  echo
}

function kickstart_docker() {
  if [ -f "${APP_TARGET_DIR}/docker-compose.yaml" ]; then
    echo "Processing existing docker-compose.yaml for templating ..."
    cp "${APP_TARGET_DIR}/docker-compose.yaml" "${APP_TARGET_DIR}/docker-compose.yaml.j2"

    local main
    main=$(main_service)
    if [ -z "${main}" ]; then
      echo "ERROR: No app service in docker-compose.yaml, only database images"
      exit 1
    fi

    local app_image
    app_image=$(yq -r ".services.${main}.image" "${APP_TARGET_DIR}/docker-compose.yaml.j2")
    APP_IMAGE_REPO=$(image_repo "${app_image}")
    APP_IMAGE_TAG=$(image_tag "${app_image}")
    yq -i ".services.${main}.container_name = \"${APP_NAME_LOWERCASE}\"" "${APP_TARGET_DIR}/docker-compose.yaml.j2"
    yq -i ".services.${main}.hostname = \"PLACEHOLDER_ID-${APP_NAME_LOWERCASE}\"" "${APP_TARGET_DIR}/docker-compose.yaml.j2"
    yq -i ".services.${main}.image = \"PLACEHOLDER_IMAGE_VERSION\"" "${APP_TARGET_DIR}/docker-compose.yaml.j2"
    yq -i ".services.${main}.restart = \"unless-stopped\"" "${APP_TARGET_DIR}/docker-compose.yaml.j2"

    echo "Processing environment variables ..."
    local env_path
    local env_type
    local env_items
    local line
    local key
    local value
    local service
    local placeholder
    # Sensitive variables of every service (the database stays in this compose file too)
    # go to the inventory instead of into git
    for service in $(yq '.services | keys | .[]' "${APP_TARGET_DIR}/docker-compose.yaml"); do
      env_path=".services.${service}.environment"
      yq -e "${env_path}" "${APP_TARGET_DIR}/docker-compose.yaml" > /dev/null 2>&1 || continue
      env_type=$(yq "${env_path} | type" "${APP_TARGET_DIR}/docker-compose.yaml")
      if [ "${env_type}" == "!!seq" ]; then
        env_items=$(yq -r "${env_path}[]" "${APP_TARGET_DIR}/docker-compose.yaml")
      else
        # A null value (compose's pass-through, 'NAME:') prints just the name
        env_items=$(yq -r "${env_path} | to_entries | .[] | .key + ((.value | select(. != null) | \"=\" + tostring) // \"\")" "${APP_TARGET_DIR}/docker-compose.yaml")
      fi

      yq -i "${env_path} = {}" "${APP_TARGET_DIR}/docker-compose.yaml.j2"
      while IFS= read -r line; do
        [ -z "${line}" ] && continue
        key=${line%%=*}
        value=${line#*=}
        # A pass-through ('- NAME') takes its value from the host: fill it in by hand
        [[ "${line}" == *=* ]] || value="<${key}>"
        if is_secret_env "${key}"; then
          echo "Routing sensitive environment variable '${key}' of '${service}' into the inventory ..."
          placeholder="PLACEHOLDER_ENV_SECRET_${key}"
          KEY="${key}" PLACEHOLDER="${placeholder}" yq -i "${env_path}[env(KEY)] = strenv(PLACEHOLDER)" "${APP_TARGET_DIR}/docker-compose.yaml.j2"
          APP_ENV_SECRET_PLACEHOLDERS+=("${placeholder}=${APP_VAR_NAME}.$(echo "${key}" | tr '[:upper:]' '[:lower:]')")
        else
          KEY="${key}" VALUE="${value}" yq -i "${env_path}[env(KEY)] = strenv(VALUE)" "${APP_TARGET_DIR}/docker-compose.yaml.j2"
        fi
      done <<< "${env_items}"
    done
    yq -i ".services.${main}.environment.PUID = \"PLACEHOLDER_PUID\"" "${APP_TARGET_DIR}/docker-compose.yaml.j2"
    yq -i ".services.${main}.environment.PGID = \"PLACEHOLDER_GUID\"" "${APP_TARGET_DIR}/docker-compose.yaml.j2"
    yq -i ".services.${main}.environment.TZ = \"PLACEHOLDER_TZ\"" "${APP_TARGET_DIR}/docker-compose.yaml.j2"

    # Every other service follows the same rules as the main one (see the root README)
    local container_name
    local service_image
    for service in $(yq '.services | keys | .[]' "${APP_TARGET_DIR}/docker-compose.yaml"); do
      [ "${service}" == "${main}" ] && continue
      if [[ "${service}" == *"${APP_NAME_LOWERCASE}"* ]]; then
        container_name=${service}
      else
        container_name="${APP_NAME_LOWERCASE}-${service}"
      fi
      service_image=$(yq -r ".services.${service}.image" "${APP_TARGET_DIR}/docker-compose.yaml")
      yq -i ".services.${service}.container_name = \"${container_name}\"" "${APP_TARGET_DIR}/docker-compose.yaml.j2"
      yq -i ".services.${service}.hostname = \"PLACEHOLDER_ID-${container_name}\"" "${APP_TARGET_DIR}/docker-compose.yaml.j2"
      yq -i ".services.${service}.image = \"PLACEHOLDER_SERVICE_IMAGE[${service}]\"" "${APP_TARGET_DIR}/docker-compose.yaml.j2"
      yq -i ".services.${service}.restart = \"unless-stopped\"" "${APP_TARGET_DIR}/docker-compose.yaml.j2"
      yq -i ".services.${service}.environment.TZ = \"PLACEHOLDER_TZ\"" "${APP_TARGET_DIR}/docker-compose.yaml.j2"
      SERVICE="${service}" IMAGE="${service_image}" yq -i '.[0].vars.requested_image_version[strenv(SERVICE)] = strenv(IMAGE) | .[0].vars.requested_image_version[strenv(SERVICE)] style="double"' "${APP_TARGET_DIR}/deploy.yaml"
    done

    echo "Processing volumes ..."
    local volume_path
    local volume_items
    local index
    local from
    local to
    local bind_dir
    local -a bind_dirs=()
    # Every service that isn't a known database image gets the same paths as the main one
    for service in $(compose_app_services); do
      volume_path=".services.${service}.volumes"
      yq -e "${volume_path}" "${APP_TARGET_DIR}/docker-compose.yaml" > /dev/null 2>&1 || continue
      volume_items=$(compose_volumes "${service}")

      yq -i "${volume_path} = []" "${APP_TARGET_DIR}/docker-compose.yaml.j2"
      index=0
      while IFS= read -r line; do
        [ -z "${line}" ] && continue
        # Anonymous volumes ('- /data') and absolute host paths stay as they are
        if [[ "${line}" != *:* || ( "${line}" == /* && "${line}" != "/var/run/docker.sock"* ) ]]; then
          INDEX="${index}" LINE="${line}" yq -i "${volume_path}[env(INDEX)] = strenv(LINE)" "${APP_TARGET_DIR}/docker-compose.yaml.j2"
          index=$((index + 1))
          continue
        fi
        from=${line%%:*}
        if [[ "${from}" == "/var/run/docker.sock"* ]]; then
          from="PLACEHOLDER_DOCKER_SOCK"
        else
          from="PLACEHOLDER_VOLUME_PATH/${from#./}"
          bind_dir=${line%%:*}
          bind_dir=${bind_dir#./}
          bind_dir=${bind_dir%/}
          if [[ "${bind_dir}" == ../* || "${bind_dir}" == ".." || "${bind_dir##*/}" == *.* ]]; then
            echo "WARNING: Not creating '${line%%:*}' of '${service}' (outside the project or a single file), handle it by hand"
          elif [[ " ${bind_dirs[*]} " != *" ${bind_dir} "* ]]; then
            bind_dirs+=("${bind_dir}")
          fi
        fi
        to=${line#*:}
        INDEX="${index}" FROM="${from}" TO="${to}" yq -i "${volume_path}[env(INDEX)] = strenv(FROM) + \":\" + strenv(TO)" "${APP_TARGET_DIR}/docker-compose.yaml.j2"
        index=$((index + 1))
      done <<< "${volume_items}"
    done
    # The folders to create are the ones the volumes mount from the project folder
    DIRS="${bind_dirs[*]}" yq -i '.[0].vars.docker_compose_create_dirs = (strenv(DIRS) | split(" ") | map(select(. != "")) | map({"name": .})) | (.[0].vars.docker_compose_create_dirs | ..) style=""' "${APP_TARGET_DIR}/deploy.yaml"

    yq -i 'sort_keys(..)' "${APP_TARGET_DIR}/docker-compose.yaml.j2"
  fi
}

function kickstart_k8s_truecharts() {
  local truecharts_values
  # The same registry the generated deploy-k8s.sh installs from
  if truecharts_values=$(helm show values "oci://oci.trueforge.org/truecharts/${APP_NAME_LOWERCASE}" 2> /dev/null); then
    APP_PORT=$(echo "${truecharts_values}" | yq ".service.main.ports.main.port")
    [[ "${APP_PORT}" =~ ^[0-9]+$ ]] || APP_PORT=
    [ -z "${APP_PORT}" ] && echo "WARNING: The Truecharts chart for '${APP_NAME_LOWERCASE}' has no main service port. The <APP_PORT> placeholder will remain unresolved."
  else
    echo "WARNING: Could not read the Truecharts chart for '${APP_NAME_LOWERCASE}' (network error or chart not found). The <APP_PORT> placeholder will remain unresolved."
  fi
}

function kickstart_k8s_truecharts_local() {
  local tags_response
  local tags
  # Check if there is an original truecharts available or not
  if tags_response=$(curl_with_retry -s "https://oci.trueforge.org/v2/truecharts/${APP_NAME_LOWERCASE}/tags/list"); then
    tags=$(echo "${tags_response}" | jq .tags)
    if [ "${tags}" != "null" ]; then
      echo "WARNING: Official Truecharts chart found for ${APP_NAME_LOWERCASE}. Consider using 'k8s.truecharts' type instead."
    fi
  else
    echo "WARNING: Could not reach oci.trueforge.org to check for an official Truecharts chart (network error). Skipping this check."
  fi
  if [ -f "${APP_TARGET_DIR}/docker-compose.yaml" ]; then
    echo "Gathering information from docker-compose.yaml for Truecharts values.yaml ..."
    local postgresql=
    local mariadb=
    local service
    local image
    local kind
    for service in $(yq '.services | keys | .[]' "${APP_TARGET_DIR}/docker-compose.yaml"); do
      image=$(yq -r ".services.${service}.image" "${APP_TARGET_DIR}/docker-compose.yaml")
      kind=$(image_kind "${image}")
      case "${kind}" in
        postgres) postgresql=${image} ;;
        mysql) mariadb=${image} ;;
        cache|other-db) echo "WARNING: '${service}' (${image}) is a ${kind} service that isn't set up automatically, add it by hand" ;;
      esac
    done
    echo "Converting docker-compose.yaml for Truecharts values.yaml ..."
    : > "${APP_TARGET_DIR}/app-values.yaml"
    : > "${APP_TARGET_DIR}/app-values-dimensioning.yaml"
    if [ -n "${postgresql}" ]; then
      echo "Setting up a CNPG instance ..."
      yq -i ".cnpg.main.enabled = true" "${APP_TARGET_DIR}/app-values.yaml"
      yq -i ".cnpg.main.cluster.instances = 1" "${APP_TARGET_DIR}/app-values-dimensioning.yaml"
      yq -i ".cnpg.main.cluster.singleNode = true" "${APP_TARGET_DIR}/app-values-dimensioning.yaml"
      yq -i ".cnpg.main.cluster.storage.size = \"2Gi\"" "${APP_TARGET_DIR}/app-values-dimensioning.yaml"
      yq -i ".cnpg.main.cluster.walStorage.size = \"2Gi\"" "${APP_TARGET_DIR}/app-values-dimensioning.yaml"
      yq -i ".cnpg.main.database = \"${APP_NAME_LOWERCASE}\"" "${APP_TARGET_DIR}/app-values.yaml"
      yq -i ".cnpg.main.monitoring.enablePodMonitor = true" "${APP_TARGET_DIR}/app-values.yaml"
      yq -i ".cnpg.main.user = \"${APP_NAME_LOWERCASE}\"" "${APP_TARGET_DIR}/app-values.yaml"
    fi
    if [ -n "${mariadb}" ]; then
      echo "Setting up a MariaDB instance ..."
      yq -i ".mariadb.enabled = true" "${APP_TARGET_DIR}/app-values.yaml"
      yq -i ".mariadb.mariadbUsername = \"${APP_NAME_LOWERCASE}\"" "${APP_TARGET_DIR}/app-values.yaml"
      yq -i ".mariadb.mariadbDatabase = \"${APP_NAME_LOWERCASE}\"" "${APP_TARGET_DIR}/app-values.yaml"
      yq -i ".mariadb.persistence.data.size = \"1Gi\"" "${APP_TARGET_DIR}/app-values-dimensioning.yaml"
      if [ -f "${APP_TARGET_DIR}/chart/Chart.yaml" ]; then
        yq -i ".dependencies += [{\"name\": \"mariadb\", \"version\": \"${MARIADB_CHART_VERSION}\", \"repository\": \"oci://oci.trueforge.org/truecharts\", \"condition\": \"mariadb.enabled\", \"alias\": \"\", \"tags\": [], \"import-values\": []}]" "${APP_TARGET_DIR}/chart/Chart.yaml"
      fi
    fi

    if [ -n "${postgresql}" ] || [ -n "${mariadb}" ]; then
      echo "Generating secrets configuration scaffolding ..."
      if [ -n "${postgresql}" ]; then
        yq -i ".cnpg.main.password = \"PLACEHOLDER_DB_PASSWORD\"" "${APP_TARGET_DIR}/config/templates/app-values-private.yaml.j2"
      fi
      if [ -n "${mariadb}" ]; then
        yq -i ".mariadb.password = \"PLACEHOLDER_DB_PASSWORD\"" "${APP_TARGET_DIR}/config/templates/app-values-private.yaml.j2"
        yq -i ".mariadb.rootPassword = \"PLACEHOLDER_DB_ROOTPASSWORD\"" "${APP_TARGET_DIR}/config/templates/app-values-private.yaml.j2"
      fi

      APP_ENV_SECRET_PLACEHOLDERS+=("PLACEHOLDER_DB_PASSWORD=${APP_VAR_NAME}.database_password")
      [ -n "${mariadb}" ] && APP_ENV_SECRET_PLACEHOLDERS+=("PLACEHOLDER_DB_ROOTPASSWORD=${APP_VAR_NAME}.database_rootpassword")
    fi

    local -a app_services
    # The main container is the App's own service (main_service), the others follow in file order
    local main
    main=$(main_service)
    mapfile -t app_services < <(compose_app_services | grep -vx "${main}")
    [ -n "${main}" ] && app_services=("${main}" "${app_services[@]}")
    if (( ${#app_services[@]} >= 1 )); then
      local multi_container=false
      (( ${#app_services[@]} > 1 )) && multi_container=true

      local -a container_keys=()
      local -a image_selectors=()
      local service_index
      local service
      for service_index in "${!app_services[@]}"; do
        service=${app_services[$service_index]}
        if [ "${service_index}" -eq 0 ]; then
          container_keys+=("main")
          if [ "${multi_container}" = true ]; then
            image_selectors+=("${APP_NAME_LOWERCASE}Image")
          else
            image_selectors+=("image")
          fi
        else
          container_keys+=("${service}")
          image_selectors+=("${service}Image")
        fi
      done

      echo "Processing images ..."
      local image_selector
      local service_image
      local service_image_repo
      local service_image_tag
      for service_index in "${!app_services[@]}"; do
        service=${app_services[$service_index]}
        image_selector=${image_selectors[$service_index]}
        service_image=$(yq ".services.${service}.image" "${APP_TARGET_DIR}/docker-compose.yaml")
        service_image_repo=$(image_repo "${service_image}")
        service_image_tag=$(image_tag "${service_image}")
        yq -i ".${image_selector}.repository = \"${service_image_repo}\"" "${APP_TARGET_DIR}/app-values.yaml"
        yq -i ".${image_selector}.tag = \"${service_image_tag}\"" "${APP_TARGET_DIR}/app-values.yaml"
        yq -i ".${image_selector}.pullPolicy = \"IfNotPresent\"" "${APP_TARGET_DIR}/app-values.yaml"
        if [ "${service_index}" -eq 0 ]; then
          APP_IMAGE_REPO=${service_image_repo}
          APP_IMAGE_TAG=${service_image_tag}
        fi
      done

      echo "Processing volume mounts ..."
      local container_key
      local volume_path
      local volume_items
      local persistence_base_key
      local volume_index
      local persistence_key
      local container_path
      local line
      for service_index in "${!app_services[@]}"; do
        service=${app_services[$service_index]}
        container_key=${container_keys[$service_index]}
        volume_path=".services.${service}.volumes"
        if yq -e "${volume_path}" "${APP_TARGET_DIR}/docker-compose.yaml" > /dev/null 2>&1; then
          volume_items=$(compose_volumes "${service}")
          if [ "${service_index}" -eq 0 ]; then
            persistence_base_key="data"
          else
            persistence_base_key="${container_key}-data"
          fi

          volume_index=0
          while IFS= read -r line; do
            [ -z "${line}" ] && continue
            # An anonymous volume ('- /data') has only the container path
            [[ "${line}" == *:* ]] || line=":${line}"
            if [[ "${line}" == /* ]]; then
              echo "WARNING: Skipping host path volume '${line}' of '${service}', map it by hand"
              continue
            fi
            volume_index=$((volume_index + 1))
            if [ "${volume_index}" -eq 1 ]; then
              persistence_key="${persistence_base_key}"
            else
              persistence_key="${persistence_base_key}-${volume_index}"
            fi
            container_path=$(echo "${line}" | cut -d':' -f2)
            yq -i ".persistence.${persistence_key}.enabled = true" "${APP_TARGET_DIR}/app-values.yaml"
            yq -i ".persistence.${persistence_key}.accessModes = \"ReadWriteOnce\"" "${APP_TARGET_DIR}/app-values.yaml"
            CONTAINER_PATH="${container_path}" yq -i ".persistence.${persistence_key}.mountPath = strenv(CONTAINER_PATH)" "${APP_TARGET_DIR}/app-values.yaml"
            yq -i ".persistence.${persistence_key}.type = \"pvc\"" "${APP_TARGET_DIR}/app-values.yaml"
            # Without a targetSelector TrueCharts mounts it into the main container
            if [ "${service_index}" -ne 0 ]; then
              yq -i ".persistence.${persistence_key}.targetSelector.main.${container_key} = {}" "${APP_TARGET_DIR}/app-values.yaml"
            fi
            yq -i ".persistence.${persistence_key}.size = \"1Gi\"" "${APP_TARGET_DIR}/app-values-dimensioning.yaml"
          done <<< "${volume_items}"
        fi
      done

      echo "Processing ports ..."
      local port_items
      local port_index
      local port_key
      local service_key
      local port_raw
      local port_number
      local port_protocol
      local line
      yq -i ".service.main.enabled = true" "${APP_TARGET_DIR}/app-values.yaml"
      # The main container's ports go to the main service, each sidecar's to its own service
      for service_index in "${!app_services[@]}"; do
        service=${app_services[$service_index]}
        container_key=${container_keys[$service_index]}
        if [ "${service_index}" -eq 0 ]; then
          service_key="main"
        else
          service_key="${container_key}"
        fi
        port_items=$(compose_ports "${service}")
        port_index=0
        while IFS= read -r line; do
          [ -z "${line}" ] && continue
          port_raw=${line%%/*}
          port_number=${port_raw##*:}
          if [[ ! "${port_number}" =~ ^[0-9]+$ ]]; then
            echo "WARNING: Skipping port '${line}' of '${service}', port ranges have to be mapped by hand"
            continue
          fi
          port_protocol="http"
          [[ "${line}" == */udp ]] && port_protocol="udp"
          port_index=$((port_index + 1))
          if [ "${port_index}" -eq 1 ]; then
            port_key="${service_key}"
          else
            port_key="${service_key}-${port_index}"
          fi
          [ "${service_index}" -eq 0 ] && [ "${port_index}" -eq 1 ] && APP_PORT=${port_number}
          yq -i ".service.${service_key}.enabled = true" "${APP_TARGET_DIR}/app-values.yaml"
          if [ "${service_index}" -ne 0 ]; then
            yq -i ".service.${service_key}.ports.${port_key}.enabled = true" "${APP_TARGET_DIR}/app-values.yaml"
          fi
          yq -i ".service.${service_key}.ports.${port_key}.port = ${port_number}" "${APP_TARGET_DIR}/app-values.yaml"
          yq -i ".service.${service_key}.ports.${port_key}.protocol = \"${port_protocol}\"" "${APP_TARGET_DIR}/app-values.yaml"
          yq -i ".service.${service_key}.ports.${port_key}.targetPort = ${port_number}" "${APP_TARGET_DIR}/app-values.yaml"
          if [ "${service_index}" -ne 0 ]; then
            yq -i ".service.${service_key}.ports.${port_key}.targetSelector = \"${container_key}\"" "${APP_TARGET_DIR}/app-values.yaml"
          fi
        done <<< "${port_items}"
      done

      echo "Processing timezone ..."
      yq -i ".TZ = \"PLACEHOLDER_TZ\"" "${APP_TARGET_DIR}/config/templates/app-values-private.yaml.j2"

      echo "Processing workload ..."
      yq -i ".workload.main.enabled = true" "${APP_TARGET_DIR}/app-values.yaml"
      yq -i ".workload.main.type = \"Deployment\"" "${APP_TARGET_DIR}/app-values.yaml"
      local is_primary
      local env_path
      local env_type
      local env_items
      local key
      local value
      local env_var_name
      local placeholder
      for service_index in "${!app_services[@]}"; do
        service=${app_services[$service_index]}
        container_key=${container_keys[$service_index]}
        image_selector=${image_selectors[$service_index]}
        is_primary=false
        [ "${service_index}" -eq 0 ] && is_primary=true
        echo "Configuring workload container '${container_key}' (service '${service}') ..."

        yq -i ".workload.main.podSpec.containers.${container_key}.enabled = true" "${APP_TARGET_DIR}/app-values.yaml"
        if [ "${multi_container}" = true ]; then
          yq -i ".workload.main.podSpec.containers.${container_key}.imageSelector = \"${image_selector}\"" "${APP_TARGET_DIR}/app-values.yaml"
        fi

        env_path=".services.${service}.environment"
        if yq -e "${env_path}" "${APP_TARGET_DIR}/docker-compose.yaml" > /dev/null 2>&1; then
          echo "Processing environment variables for container '${container_key}' ..."
          env_type=$(yq "${env_path} | type" "${APP_TARGET_DIR}/docker-compose.yaml")
          if [ "${env_type}" == "!!seq" ]; then
            env_items=$(yq -r "${env_path}[]" "${APP_TARGET_DIR}/docker-compose.yaml")
          else
            # A null value (compose's pass-through, 'NAME:') prints just the name
            env_items=$(yq -r "${env_path} | to_entries | .[] | .key + ((.value | select(. != null) | \"=\" + tostring) // \"\")" "${APP_TARGET_DIR}/docker-compose.yaml")
          fi

          while IFS= read -r line; do
            [ -z "${line}" ] && continue
            key=${line%%=*}
            value=${line#*=}
            # A pass-through ('- NAME') takes its value from the host: fill it in by hand
            [[ "${line}" == *=* ]] || value="<${key}>"
            # $$ is compose's escape for a literal $
            value=${value//\$\$/\$}
            echo "Found environment variable '${key}' ..."
            if is_secret_env "${key}"; then
              echo "Routing sensitive environment variable '${key}' into app-values-private.yaml.j2 instead of app-values.yaml ..."
              env_var_name="${APP_VAR_NAME}.$(echo "${key}" | tr '[:upper:]' '[:lower:]')"
              placeholder="PLACEHOLDER_ENV_SECRET_${key}"
              KEY="${key}" PLACEHOLDER="${placeholder}" yq -i ".workload.main.podSpec.containers.${container_key}.env[env(KEY)] = strenv(PLACEHOLDER)" "${APP_TARGET_DIR}/config/templates/app-values-private.yaml.j2"
              APP_ENV_SECRET_PLACEHOLDERS+=("${placeholder}=${env_var_name}")
            else
              KEY="${key}" VALUE="${value}" yq -i ".workload.main.podSpec.containers.${container_key}.env[env(KEY)] = strenv(VALUE)" "${APP_TARGET_DIR}/app-values.yaml"
            fi
          done <<< "${env_items}"
        fi
        if [ "${is_primary}" = true ] && [ -n "${postgresql}" ]; then
          yq -i ".workload.main.podSpec.containers.${container_key}.env.DATABASE_URL.secretKeyRef.name = \"cnpg-main-urls\"" "${APP_TARGET_DIR}/app-values.yaml"
          yq -i ".workload.main.podSpec.containers.${container_key}.env.DATABASE_URL.secretKeyRef.key = \"std\"" "${APP_TARGET_DIR}/app-values.yaml"
          yq -i ".workload.main.podSpec.containers.${container_key}.env.POSTGRES_HOST.secretKeyRef.name = \"cnpg-main-urls\"" "${APP_TARGET_DIR}/app-values.yaml"
          yq -i ".workload.main.podSpec.containers.${container_key}.env.POSTGRES_HOST.secretKeyRef.key = \"host\"" "${APP_TARGET_DIR}/app-values.yaml"
          yq -i ".workload.main.podSpec.containers.${container_key}.env.POSTGRES_USER.secretKeyRef.name = \"cnpg-main-user\"" "${APP_TARGET_DIR}/app-values.yaml"
          yq -i ".workload.main.podSpec.containers.${container_key}.env.POSTGRES_USER.secretKeyRef.key = \"username\"" "${APP_TARGET_DIR}/app-values.yaml"
          yq -i ".workload.main.podSpec.containers.${container_key}.env.POSTGRES_PASSWORD.secretKeyRef.name = \"cnpg-main-user\"" "${APP_TARGET_DIR}/app-values.yaml"
          yq -i ".workload.main.podSpec.containers.${container_key}.env.POSTGRES_PASSWORD.secretKeyRef.key = \"password\"" "${APP_TARGET_DIR}/app-values.yaml"
        fi
        if [ "${is_primary}" = true ] && [ -n "${mariadb}" ]; then
          yq -i ".workload.main.podSpec.containers.${container_key}.env.MYSQL_HOST.secretKeyRef.expandObjectName = false" "${APP_TARGET_DIR}/app-values.yaml"
          yq -i ".workload.main.podSpec.containers.${container_key}.env.MYSQL_HOST.secretKeyRef.name = \"${APP_NAME_LOWERCASE}-mariadbcreds\"" "${APP_TARGET_DIR}/app-values.yaml"
          yq -i ".workload.main.podSpec.containers.${container_key}.env.MYSQL_HOST.secretKeyRef.key = \"plainhost\"" "${APP_TARGET_DIR}/app-values.yaml"
          yq -i ".workload.main.podSpec.containers.${container_key}.env.MYSQL_PASSWORD.secretKeyRef.expandObjectName = false" "${APP_TARGET_DIR}/app-values.yaml"
          yq -i ".workload.main.podSpec.containers.${container_key}.env.MYSQL_PASSWORD.secretKeyRef.name = \"${APP_NAME_LOWERCASE}-mariadbcreds\"" "${APP_TARGET_DIR}/app-values.yaml"
          yq -i ".workload.main.podSpec.containers.${container_key}.env.MYSQL_PASSWORD.secretKeyRef.key = \"mariadb-password\"" "${APP_TARGET_DIR}/app-values.yaml"
        fi

        yq -i ".workload.main.podSpec.containers.${container_key}.probes.liveness.enabled = false" "${APP_TARGET_DIR}/app-values.yaml"
        yq -i ".workload.main.podSpec.containers.${container_key}.probes.readiness.enabled = false" "${APP_TARGET_DIR}/app-values.yaml"
        yq -i ".workload.main.podSpec.containers.${container_key}.probes.startup.enabled = false" "${APP_TARGET_DIR}/app-values.yaml"

        if [ "${is_primary}" = true ]; then
          yq -i ".workload.main.podSpec.containers.${container_key}.resources.requests.cpu = \"10m\"" "${APP_TARGET_DIR}/app-values-dimensioning.yaml"
          yq -i ".workload.main.podSpec.containers.${container_key}.resources.requests.memory = \"50Mi\"" "${APP_TARGET_DIR}/app-values-dimensioning.yaml"
          yq -i ".workload.main.podSpec.containers.${container_key}.resources.limits.cpu = \"1\"" "${APP_TARGET_DIR}/app-values-dimensioning.yaml"
          yq -i ".workload.main.podSpec.containers.${container_key}.resources.limits.memory = \"1Gi\"" "${APP_TARGET_DIR}/app-values-dimensioning.yaml"
        fi
      done

      echo "Adding spacing between top-level sections ..."
      sed -i '2,$ s/^\([A-Za-z0-9_.-]\)/\n\1/' "${APP_TARGET_DIR}/app-values.yaml"
    fi
  fi
}

function kickstart_k8s() {
  if [ -n "${SUBTYPE}" ] && [ -d "${REPO_ROOT}/_templates/${TYPE}" ]; then
    cp -r "${REPO_ROOT}/_templates/${TYPE}"/* "${APP_TARGET_DIR}"
  fi
  mkdir -p "${APP_TARGET_DIR}/config/templates"
  : > "${APP_TARGET_DIR}/config/templates/app-values-private.yaml.j2"
  if [ "${SUBTYPE}" == "truecharts" ]; then
    kickstart_k8s_truecharts
  elif [ "${SUBTYPE}" == "truecharts-local" ]; then
    kickstart_k8s_truecharts_local
  fi
}

function check_and_set_variables() {
  [ -z "${APP_FOLDERNAME}" ] && echo "ERROR: No foldername specified" && usage && exit 1
  [ -z "${APP_NAME}" ] && echo "ERROR: No appname specified" && usage && exit 1

  case "${TYPE}" in
    binary|docker|k8s.helm|k8s.kompose|k8s.kustomize|k8s.truecharts|k8s.truecharts-local) ;;
    *)
      echo "ERROR: Invalid type '${TYPE}'"
      usage
      exit 1
      ;;
  esac

  if [[ ! "${APP_NAME}" =~ ^[A-Za-z0-9_-]+$ ]]; then
    echo "ERROR: The appname may only contain letters, digits, '-' and '_'"
    exit 1
  fi

  if [[ ! "${APP_FOLDERNAME}" =~ ^[A-Za-z0-9_./-]+$ ]] || [[ "${APP_FOLDERNAME}" == /* ]] \
      || [[ "/${APP_FOLDERNAME%/}/" =~ /\.\.?/ ]]; then
    echo "ERROR: The foldername must be a relative path inside the repo, no '.' or '..' parts"
    exit 1
  fi

  if [ -n "${APP_DOCKER_COMPOSE_URL}" ] && [[ ! "${APP_DOCKER_COMPOSE_URL}" =~ ^https?:// ]]; then
    echo "ERROR: The docker-compose URL must start with http:// or https://"
    exit 1
  fi

  if [ -n "${INVENTORY}" ] && [ ! -f "${INVENTORY}/group_vars/all" ]; then
    echo "ERROR: No group_vars/all file in the inventory '${INVENTORY}'"
    exit 1
  fi

  local -a required_commands=("yq" "curl" "jq")

  local -a missing_commands=()
  local cmd
  for cmd in "${required_commands[@]}"; do
    command -v "${cmd}" > /dev/null 2>&1 || missing_commands+=("${cmd}")
  done
  if [ "${#missing_commands[@]}" -gt 0 ]; then
    echo "ERROR: Missing required command(s): ${missing_commands[*]}"
    echo "Please install them and try again."
    exit 1
  fi

  REPO_ROOT="."
  if command -v git > /dev/null 2>&1; then
    REPO_ROOT=$(git rev-parse --show-toplevel)
  fi

  APP_TARGET_DIR="${REPO_ROOT}/${APP_FOLDERNAME}"

  # Re-running over an existing App overwrites its template files (handy while developing
  # this script); only a docker-compose.yaml placed there beforehand is expected
  if [ -d "${APP_TARGET_DIR}" ]; then
    local existing
    local answer
    existing=$(find "${APP_TARGET_DIR}" -mindepth 1 -maxdepth 1 ! -name docker-compose.yaml -printf '%f\n' | sort | tr '\n' ' ')
    if [ -n "${existing}" ] && [ -t 0 ]; then
      read -r -p "'${APP_TARGET_DIR}' already has content (${existing% }). Overwrite? [Y/n] " answer
      if [[ "${answer}" =~ ^[Nn] ]]; then
        echo "Stopped, nothing was changed."
        exit 1
      fi
    fi
  fi

  if [[ "${MAINTYPE}" == "docker" || "${TYPE}" == "k8s.truecharts-local" || "${TYPE}" == "k8s.kompose" ]] && [ -z "${APP_DOCKER_COMPOSE_URL}" ] && [ ! -f "${APP_TARGET_DIR}/docker-compose.yaml" ]; then
    echo "ERROR: No docker-compose.yaml found in '${APP_TARGET_DIR}' and no --docker-compose-url specified."
    usage
    exit 1
  fi
}

while [ $# -ge 1 ]; do
  case "$1" in
    --foldername)
      require_value "$1" "$2"
      shift
      APP_FOLDERNAME=$1
      ;;
    --appname)
      require_value "$1" "$2"
      shift
      APP_NAME=$1
      APP_NAME_LOWERCASE=$(echo "${APP_NAME}" | tr '[:upper:]' '[:lower:]')
      # Ansible variable names can't contain '-'
      APP_VAR_NAME=${APP_NAME_LOWERCASE//-/_}
      ;;
    --host)
      require_value "$1" "$2"
      shift
      ANSIBLE_HOST=$1
      ;;
    --docker-compose-url)
      require_value "$1" "$2"
      shift
      APP_DOCKER_COMPOSE_URL=$1
      ;;
    --inventory)
      require_value "$1" "$2"
      shift
      INVENTORY=$1
      ;;
    --type)
      require_value "$1" "$2"
      shift
      TYPE=$1
      MAINTYPE=$(echo "${TYPE}" | awk -F. '{print $1}')
      SUBTYPE=$(echo "${TYPE}" | awk -F. '{print $2}')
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

check_and_set_variables

echo "Preparing to kickstart app '${APP_NAME}' in folder '${APP_FOLDERNAME}' using '${TYPE}' templates."
mkdir -p "${APP_TARGET_DIR}"

echo "Copy files ..."
cp -r "${REPO_ROOT}/_templates/${MAINTYPE}"/* "${APP_TARGET_DIR}"

fetch_docker_compose_and_repo_info
preprocess_docker_compose

if [ "${MAINTYPE}" == "binary" ]; then
  kickstart_binary
elif [ "${MAINTYPE}" == "docker" ]; then
  kickstart_docker
elif [ "${MAINTYPE}" == "k8s" ]; then
  kickstart_k8s
fi

populate_readme
populate_inventory

swap_out_templates
rename_files
note_test_inventory

# The kompose type deploys by converting docker-compose.yaml, so it stays
if [ "${TYPE}" != "k8s.kompose" ]; then
  echo "Deleting docker-compose.yaml file ..."
  rm -rf "${APP_TARGET_DIR}/docker-compose.yaml"
fi

echo
echo "=============================================================================================================="
echo "Kickstart completed successfully for app '${APP_NAME}' in folder '${APP_FOLDERNAME}'."
REMAINING=$(grep -rnoE '<[A-Za-z_][A-Za-z0-9_]*>|PLACEHOLDER_[A-Z_]+' "${APP_TARGET_DIR}" | sort -u | sort -t: -k1,1 -k2,2n)
if [ -n "${REMAINING}" ]; then
  echo "Still to fill in by hand (file:line:token):"
  echo "${REMAINING}" | sed "s|^${APP_TARGET_DIR}/|  |"
else
  echo "No placeholders left."
fi
echo "Also review '${APP_TARGET_DIR}' for unfinished sections."
if [ "${#INVENTORY_ADDED[@]}" -gt 0 ]; then
  echo "Added as empty entries to '${INVENTORY}/group_vars/all', move them to the right place and fill them in by hand:"
  printf '  %s\n' "${INVENTORY_ADDED[@]}"
fi
