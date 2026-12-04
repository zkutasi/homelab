#!/bin/sh
# One test inventory's run of the Kubernetes render tests (_tests/render/render-k8s.sh), given its label: the App's
# generate playbook in the App's copy, then localhost's variables as the same inventories resolve them
cd "/work/scenarios/$1" || exit 1
INVENTORIES="-i /code/_tests/render/base-inventory.yaml -i runtime.json -i /code/$1/hosts.yaml"
# shellcheck disable=SC2086
ansible-playbook ${INVENTORIES} "repo/${1%%/tests/inventories/*}/generate-configuration.yaml" --tags render-test \
  -e "${EXTRA_VARS}" > ansible.log 2>&1
echo $? > rc
# shellcheck disable=SC2086
ansible-inventory ${INVENTORIES} --host localhost > localhost-vars.json 2>> ansible.log
