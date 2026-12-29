#!/usr/bin/env bats
# common-terraform.sh: runs a Terraform command in a project folder, with a private umask; passes other options on, checks the project and its variables file first, saves the
# plan and applies only the saved plan, and destroys only the VMs with --vms-only
# covers: common-terraform.sh

load helpers

setup() {
  setup_fake_repo
  copy_into_repo common-terraform.sh
  mkdir -p "${FAKE_REPO}/automation/terraform/k8s"
  touch "${FAKE_REPO}/automation/terraform/k8s/terraform.tfvars"
  PROJECT_DIR=automation/terraform/k8s
  cd "${FAKE_REPO}" || exit 1
}

@test "it runs the command in the project's folder" {
  local command
  make_stub terraform
  touch "${PROJECT_DIR}/tfplan"
  for command in init plan apply destroy; do
    run "${FAKE_REPO}/common-terraform.sh" --command "${command}" --project "${PROJECT_DIR}"
    assert_success
  done
  assert_stub_calls "terraform -chdir=${PROJECT_DIR} init" "terraform -chdir=${PROJECT_DIR} plan -out=tfplan" \
    "terraform -chdir=${PROJECT_DIR} apply tfplan" "terraform -chdir=${PROJECT_DIR} destroy"
}

@test "it takes the project folder as given, relative to the current folder or absolute" {
  make_stub terraform
  cd "${FAKE_REPO}/automation/terraform" || exit 1
  run "${FAKE_REPO}/common-terraform.sh" --command plan --project k8s
  assert_success
  mkdir -p "${BATS_TEST_TMPDIR}/elsewhere"
  cd "${BATS_TEST_TMPDIR}/elsewhere" || exit 1
  run "${FAKE_REPO}/common-terraform.sh" --command plan --project "${FAKE_REPO}/${PROJECT_DIR}"
  assert_success
  assert_stub_calls "terraform -chdir=k8s plan -out=tfplan" "terraform -chdir=${FAKE_REPO}/${PROJECT_DIR} plan -out=tfplan"
}

@test "other options are passed on to terraform" {
  make_stub terraform
  run "${FAKE_REPO}/common-terraform.sh" --command plan -refresh=false --project "${PROJECT_DIR}" -compact-warnings
  assert_success
  touch "${PROJECT_DIR}/tfplan"
  run "${FAKE_REPO}/common-terraform.sh" --command apply --project "${PROJECT_DIR}" -compact-warnings
  assert_success
  assert_stub_calls "terraform -chdir=${PROJECT_DIR} plan -out=tfplan -refresh=false -compact-warnings" \
    "terraform -chdir=${PROJECT_DIR} apply -compact-warnings tfplan"
}

@test "apply refuses to run without a saved plan" {
  make_stub terraform
  run "${FAKE_REPO}/common-terraform.sh" --command apply --project "${PROJECT_DIR}"
  assert_failure 1
  assert_line "ERROR: No saved plan in ${PROJECT_DIR}, run --command plan first"
  assert_stub_not_called terraform
}

@test "apply removes the saved plan afterwards, also when it fails, and passes the exit code on" {
  make_stub terraform
  touch "${PROJECT_DIR}/tfplan"
  run "${FAKE_REPO}/common-terraform.sh" --command apply --project "${PROJECT_DIR}"
  assert_success
  [ ! -e "${PROJECT_DIR}/tfplan" ]
  make_stub terraform 1
  touch "${PROJECT_DIR}/tfplan"
  run "${FAKE_REPO}/common-terraform.sh" --command apply --project "${PROJECT_DIR}"
  assert_failure 1
  [ ! -e "${PROJECT_DIR}/tfplan" ]
}

@test "terraform runs with umask 077, so the state files it writes stay private" {
  make_stub_script terraform "umask >> '${STUB_LOG}'"
  run "${FAKE_REPO}/common-terraform.sh" --command plan --project "${PROJECT_DIR}"
  assert_success
  assert_stub_calls "terraform -chdir=${PROJECT_DIR} plan -out=tfplan" "0077"
}

@test "terraform's exit code is passed on" {
  make_stub terraform 2
  run "${FAKE_REPO}/common-terraform.sh" --command plan --project "${PROJECT_DIR}"
  assert_failure 2
}

@test "--vms-only destroys every VM resource of the state in one call" {
  make_stub_script terraform 'if [ "$2" == "state" ]; then
  printf "%s\n" "proxmox_virtual_environment_file.user_data[0]" "proxmox_virtual_environment_vm.controller[0]" \
    "proxmox_virtual_environment_vm.controller[1]" "proxmox_virtual_environment_vm.worker[0]"
fi'
  run "${FAKE_REPO}/common-terraform.sh" --command destroy --vms-only --project "${PROJECT_DIR}"
  assert_success
  assert_stub_calls "terraform -chdir=${PROJECT_DIR} state list" \
    "terraform -chdir=${PROJECT_DIR} destroy -target=proxmox_virtual_environment_vm.controller -target=proxmox_virtual_environment_vm.worker"
}

@test "--vms-only with no VMs in the state destroys nothing" {
  make_stub_script terraform 'if [ "$2" == "state" ]; then echo "proxmox_virtual_environment_file.user_data[0]"; fi'
  run "${FAKE_REPO}/common-terraform.sh" --command destroy --vms-only --project "${PROJECT_DIR}"
  assert_success
  assert_output --partial "INFO: No VMs in the state of ${PROJECT_DIR}, nothing to destroy"
  assert_stub_calls "terraform -chdir=${PROJECT_DIR} state list"
}

@test "--vms-only fails without destroying when the state can't be read" {
  make_stub terraform 1
  run "${FAKE_REPO}/common-terraform.sh" --command destroy --vms-only --project "${PROJECT_DIR}"
  assert_failure 1
  assert_output --partial "ERROR: Could not read the state of ${PROJECT_DIR}"
  assert_stub_calls "terraform -chdir=${PROJECT_DIR} state list"
}

@test "--vms-only works only with destroy" {
  make_stub terraform
  run "${FAKE_REPO}/common-terraform.sh" --command plan --vms-only --project "${PROJECT_DIR}"
  assert_failure 1
  assert_line "ERROR: --vms-only works only with --command destroy"
  assert_stub_not_called terraform
}

@test "it refuses to run without the variables file when only its encrypted copy is there" {
  make_stub terraform
  rm "${FAKE_REPO}/automation/terraform/k8s/terraform.tfvars"
  touch "${FAKE_REPO}/automation/terraform/k8s/terraform.tfvars_encrypted"
  run "${FAKE_REPO}/common-terraform.sh" --command plan --project "${PROJECT_DIR}"
  assert_failure 1
  assert_output --partial "ERROR: ${PROJECT_DIR}/terraform.tfvars is missing, decrypt it first: ${FAKE_REPO}/security/secret-mgmt/age-sops/sops.sh --decrypt ${PROJECT_DIR}/terraform.tfvars_encrypted"
  assert_stub_not_called terraform
}

@test "init runs without the variables file" {
  make_stub terraform
  rm "${FAKE_REPO}/automation/terraform/k8s/terraform.tfvars"
  touch "${FAKE_REPO}/automation/terraform/k8s/terraform.tfvars_encrypted"
  run "${FAKE_REPO}/common-terraform.sh" --command init --project "${PROJECT_DIR}"
  assert_success
  assert_stub_calls "terraform -chdir=${PROJECT_DIR} init"
}

@test "it refuses a missing project folder" {
  make_stub terraform
  run "${FAKE_REPO}/common-terraform.sh" --command plan --project automation/terraform/vms
  assert_failure 1
  assert_line "ERROR: No project folder automation/terraform/vms"
  assert_stub_not_called terraform
}

@test "it refuses to run without --command or --project, or with an unknown command" {
  make_stub terraform
  run "${FAKE_REPO}/common-terraform.sh" --project "${PROJECT_DIR}"
  assert_failure 1
  assert_line "ERROR: --command is required"
  run "${FAKE_REPO}/common-terraform.sh" --command plan
  assert_failure 1
  assert_line "ERROR: --project is required"
  run "${FAKE_REPO}/common-terraform.sh" --command show --project "${PROJECT_DIR}"
  assert_failure 1
  assert_line 'ERROR: unknown command "show", use init, plan, apply or destroy'
  run "${FAKE_REPO}/common-terraform.sh" --command --project "${PROJECT_DIR}"
  assert_failure 1
  assert_line "ERROR: --command needs a value"
  assert_stub_not_called terraform
}

@test "--help shows the usage without running terraform" {
  make_stub terraform
  run "${FAKE_REPO}/common-terraform.sh" --help
  assert_success
  assert_line --partial "Usage:"
  assert_stub_not_called terraform
}
