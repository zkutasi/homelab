#!/usr/bin/env bats
# _templates/variables-tables.sh and variables-resolve.sh: the variables files' README table generator and its
# resolver of references
# covers: _templates/variables-tables.sh _templates/variables-resolve.sh

load helpers

setup() {
  setup_fake_repo
  copy_into_repo _templates/variables-tables.sh _templates/variables-resolve.sh
  mkdir -p "${FAKE_REPO}/app"
  cat > "${FAKE_REPO}/app/variables.yaml" <<'EOF'
port_app:
  required: true
  type: int
  format: port
  description: The host port of the App
app_disks:
  required: false
  level: host
  type: map
  key_name: label
  fields:
    role:
      required: true
      type: string
      choices: [data, parity]
      description: What the disk holds
  description: The disks of the App
EOF
  cat > "${FAKE_REPO}/app/README.md" <<'EOF'
# App

### Ansible inventory setup

1. Add the following variables to the inventory:

    |Name|Level|Mandatory/Optional|Details|
    |----|-----|------------------|-------|
    |stale|all|M|A row that isn't in the file|

### Deploy the app

|Name|Level|Mandatory/Optional|Details|
EOF
  cd "${FAKE_REPO}" || exit 1
}

@test "writes the chapter's table in the file's order, with dotted rows for the fields" {
  run _templates/variables-tables.sh app/variables.yaml
  assert_success
  assert_output "INFO: Updated app/README.md"
  run cat app/README.md
  # bats' lines leave out the blank ones
  assert_line --index 3 "    |Name|Level|Mandatory/Optional|Details|"
  assert_line --index 5 "    |port_app|all|M|The host port of the App|"
  assert_line --index 6 '    |app_disks|host|O|The disks of the App|'
  assert_line --index 7 '    |app_disks.\<label\>.role||M|What the disk holds|'
  assert_line --index 8 "### Deploy the app"
  # A table outside the chapter stays as it is
  assert_line --index 9 "|Name|Level|Mandatory/Optional|Details|"
  refute_output --partial "stale"
}

@test "a dotted name is a variable of its own, with its Level" {
  yq -i '.["app.hostname"] = {"required": true, "level": "host", "type": "string", "description": "The hostname of the App"}' \
    app/variables.yaml
  run _templates/variables-tables.sh app/variables.yaml
  assert_success
  run cat app/README.md
  assert_line --index 8 '    |app.hostname|host|M|The hostname of the App|'
}

@test "--check fails on a stale table and changes nothing" {
  cp app/README.md before.md
  run _templates/variables-tables.sh --check app/variables.yaml
  assert_failure
  assert_line --index 0 "ERROR: The variable table of app/README.md isn't current, run _templates/variables-tables.sh app/variables.yaml"
  run cmp app/README.md before.md
  assert_success
}

@test "--check passes once the table is written, also when given the README" {
  _templates/variables-tables.sh app/variables.yaml
  run _templates/variables-tables.sh --check app/README.md app/other.txt
  assert_success
  assert_output ""
}

@test "a chapter with two variable tables fails" {
  sed -i 's/^### Deploy the app$/    |Name|Mandatory\/Optional|Details|/' app/README.md
  run _templates/variables-tables.sh --check app/variables.yaml
  assert_failure
  assert_output "ERROR: app/README.md needs exactly one '|Name|Level|Mandatory/Optional|Details|' table in its \"Ansible inventory setup\" chapter, for app/variables.yaml"
}

@test "a README without the chapter fails" {
  sed -i 's/^### Ansible inventory setup$/### Setup/' app/README.md
  run _templates/variables-tables.sh --check app/variables.yaml
  assert_failure
  assert_output --partial "needs exactly one"
}

@test "a conditionally mandatory field shows its condition" {
  yq -i '.app_disks.fields.role.required_when = "parity disks"' app/variables.yaml
  _templates/variables-tables.sh app/variables.yaml
  run grep -F 'app_disks.\<label\>.role||M (parity disks)|' app/README.md
  assert_success
}

@test "a table that ends the README stays its last line" {
  sed -i '/^### Deploy the app$/,$d' app/README.md
  sed -i '${/^$/d}' app/README.md
  run _templates/variables-tables.sh app/variables.yaml
  assert_success
  run tail -c 60 app/README.md
  assert_output --partial 'What the disk holds|'
  run bash -c 'tail -c 1 app/README.md | od -An -c'
  assert_output --regexp '\\n$'
  run bash -c 'tail -n 1 app/README.md'
  refute_output ""
}

# References to another App's variables

function write_consumer() {
  mkdir -p other
  cat > other/variables.yaml <<EOF
port_app:
  from: app
  required: false
  note: If not set, nothing is linked
EOF
  printf '# Other\n\n### Ansible inventory setup\n\n|Name|Level|Mandatory/Optional|Details|\n' > other/README.md
}

@test "a reference gets the owner's row, with its own M/O and note" {
  write_consumer
  run _templates/variables-tables.sh other/variables.yaml
  assert_success
  run grep -F '|port_app|all|O|The host port of the App. If not set, nothing is linked|' other/README.md
  assert_success
}

@test "a reference to an owner without a variables file fails" {
  write_consumer
  yq -i '.port_app.from = "missing"' other/variables.yaml
  run _templates/variables-tables.sh --check other/variables.yaml
  assert_failure
  assert_output "ERROR: other/variables.yaml: port_app is taken from missing, which has no variables.yaml"
}

@test "a reference to a variable the owner doesn't declare in full fails" {
  write_consumer
  yq -i 'with_entries(.key = "port_other")' other/variables.yaml
  run _templates/variables-tables.sh --check other/variables.yaml
  assert_failure
  assert_output "ERROR: other/variables.yaml: port_other is taken from app, whose variables.yaml doesn't declare it in full"
}

@test "a variable declared in full in two files fails, on any run" {
  write_consumer
  yq -i '.port_app = {"required": true, "type": "int", "description": "A copy"}' other/variables.yaml
  run _templates/variables-tables.sh --check app/README.md
  assert_failure
  assert_line --index 0 "ERROR: port_app is declared in full in app/variables.yaml and other/variables.yaml; keep it in its owner's file and refer to it with 'from' elsewhere"
}

# Fields of fields

@test "fields of fields get rows below their parent field, with every dictionary's placeholder" {
  yq -i '.app_disks.fields.shares = {"required": false, "type": "list", "description": "The shares on the disk",
    "fields": {"name": {"required": true, "type": "string", "description": "The share name"}}}' app/variables.yaml
  run _templates/variables-tables.sh app/variables.yaml
  assert_success
  run cat app/README.md
  assert_line --index 7 '    |app_disks.\<label\>.role||M|What the disk holds|'
  assert_line --index 8 '    |app_disks.\<label\>.shares||O|The shares on the disk|'
  assert_line --index 9 '    |app_disks.\<label\>.shares.name||M|The share name|'
  assert_line --index 10 "### Deploy the app"
}

@test "fields nested deeper than the table supports fail" {
  yq -i '.app_disks.fields.a = {"required": true, "type": "map", "description": "x", "fields": {"b": {"required": true,
    "type": "map", "description": "x", "fields": {"c": {"required": true, "type": "map", "description": "x",
    "fields": {"d": {"required": true, "type": "string", "description": "x"}}}}}}}' app/variables.yaml
  cp app/README.md before.md
  run _templates/variables-tables.sh app/variables.yaml
  assert_failure
  assert_output "ERROR: app/variables.yaml nests fields more than 3 levels deep, which the table can't show"
  run cmp app/README.md before.md
  assert_success
}
