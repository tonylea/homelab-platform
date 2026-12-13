#!/usr/bin/env bash
set -euo pipefail

organization_name="homelab"
admin_team_name="TERRAKUBE_ADMIN"
admin_team_role="admin"
template_name="Plan, approve and apply"
template_version="1.0.0"
template_description="Terraform plan, then wait for TERRAKUBE_ADMIN approval, then apply"
ssh_key_name="homelab-platform"
ssh_key_type="ed25519"
workspace_name="terrakube"
repository="git@github.com:tonylea/homelab-platform.git"
branch="main"
folder="/terraform/terrakube"
iac_type="terraform"
terraform_version="1.11.3"
execution_mode="remote"
op_service_account_token_description="1Password service account token this workspace reads its secrets with"
terrakube_endpoint_description="Terrakube API the terrakube provider talks to"
terrakube_token_description="Terrakube API token the terrakube provider authenticates with"
export TERRAKUBE_ENDPOINT_VALUE="http://terrakube-api-service.terrakube:8080"

template_file="$(dirname "${BASH_SOURCE[0]}")/../terraform/terrakube/modules/organization/templates/plan-approve-apply.yaml"

for required_variable in TERRAKUBE_API_URL TERRAKUBE_TOKEN SEED_SSH_PRIVATE_KEY SEED_OP_SERVICE_ACCOUNT_TOKEN; do
  if [[ -z "${!required_variable:-}" ]]; then
    echo "missing required environment variable: ${required_variable}" >&2
    exit 1
  fi
done

if [[ ! -r "${template_file}" ]]; then
  echo "template file not readable: ${template_file}" >&2
  exit 1
fi

api_base="${TERRAKUBE_API_URL%/}/api/v1"

log() {
  echo "$*" >&2
}

api() {
  local method=$1 path=$2 output status
  local data_args=(--data-binary @-)
  if [[ "${method}" != "POST" ]]; then
    data_args=(--request "${method}")
  fi
  output=$(curl --silent --show-error -g \
    --connect-timeout 10 --max-time 60 \
    --header @<(printf 'Authorization: Bearer %s\n' "${TERRAKUBE_TOKEN}") \
    --header "Content-Type: application/vnd.api+json" \
    "${data_args[@]}" \
    --write-out $'\n%{http_code}' \
    "${api_base}${path}") || return 1
  status=${output##*$'\n'}
  output=${output%$'\n'*}
  if [[ "${status}" -ge 400 ]]; then
    log "${method} ${path} failed with HTTP ${status}: ${output}"
    return 1
  fi
  printf '%s' "${output}"
}

ensure() {
  local collection=$1 match_attribute=$2 match_value=$3 body_function=$4
  shift 4
  local id
  id=$(api GET "${collection}" | jq -r --arg attribute "${match_attribute}" --arg value "${match_value}" \
    '[.data[] | select(.attributes[$attribute] == $value)] | first | .id // empty') || return 1
  if [[ -n "${id}" ]]; then
    log "found ${collection} ${match_value}"
  else
    log "creating ${collection} ${match_value}"
    id=$("${body_function}" "$@" | api POST "${collection}" | jq -er '.data.id') || return 1
  fi
  printf '%s' "${id}"
}

organization_body() {
  jq -n --arg name "${organization_name}" --arg mode "${execution_mode}" \
    '{data: {type: "organization", attributes: {name: $name, executionMode: $mode}}}'
}

team_body() {
  jq -n --arg name "${admin_team_name}" --arg role "${admin_team_role}" \
    '{data: {type: "team", attributes: {name: $name, role: $role}}}'
}

template_body() {
  local content
  content=$(base64 <"${template_file}" | tr -d '\n')
  jq -n --arg name "${template_name}" --arg description "${template_description}" \
    --arg version "${template_version}" --arg tcl "${content}" \
    '{data: {type: "template", attributes: {name: $name, description: $description, version: $version, tcl: $tcl}}}'
}

ssh_body() {
  local private_key=${SEED_SSH_PRIVATE_KEY}
  if [[ "${private_key}" != *$'\n' ]]; then
    private_key+=$'\n'
  fi
  SEED_SSH_PRIVATE_KEY_WITH_NEWLINE=${private_key} jq -n --arg name "${ssh_key_name}" --arg type "${ssh_key_type}" \
    '{data: {type: "ssh", attributes: {name: $name, sshType: $type, privateKey: $ENV.SEED_SSH_PRIVATE_KEY_WITH_NEWLINE}}}'
}

workspace_body() {
  local template_id=$1 ssh_id=$2
  jq -n --arg name "${workspace_name}" --arg source "${repository}" --arg branch "${branch}" \
    --arg folder "${folder}" --arg iac_type "${iac_type}" --arg version "${terraform_version}" \
    --arg mode "${execution_mode}" --arg template_id "${template_id}" --arg ssh_id "${ssh_id}" \
    '{data: {type: "workspace",
      attributes: {name: $name, source: $source, branch: $branch, folder: $folder, iacType: $iac_type,
        terraformVersion: $version, executionMode: $mode, defaultTemplate: $template_id,
        requireApproveToApply: true},
      relationships: {ssh: {data: {type: "ssh", id: $ssh_id}}}}}'
}

variable_body() {
  local key=$1 description=$2 category=$3 value_environment_variable=$4
  jq -n --arg key "${key}" --arg description "${description}" --arg category "${category}" \
    --arg value_environment_variable "${value_environment_variable}" \
    '{data: {type: "variable", attributes: {key: $key, value: $ENV[$value_environment_variable],
      description: $description, category: $category, sensitive: true, hcl: false}}}'
}

organization_id=$(ensure /organization name "${organization_name}" organization_body)
team_id=$(ensure "/organization/${organization_id}/team" name "${admin_team_name}" team_body)
template_id=$(ensure "/organization/${organization_id}/template" name "${template_name}" template_body)
ssh_id=$(ensure "/organization/${organization_id}/ssh" name "${ssh_key_name}" ssh_body)
workspace_id=$(ensure "/organization/${organization_id}/workspace" name "${workspace_name}" workspace_body "${template_id}" "${ssh_id}")

variables_path="/organization/${organization_id}/workspace/${workspace_id}/variable"
endpoint_variable_id=$(ensure "${variables_path}" key TERRAKUBE_ENDPOINT variable_body \
  TERRAKUBE_ENDPOINT "${terrakube_endpoint_description}" ENV TERRAKUBE_ENDPOINT_VALUE)
token_variable_id=$(ensure "${variables_path}" key TERRAKUBE_TOKEN variable_body \
  TERRAKUBE_TOKEN "${terrakube_token_description}" ENV TERRAKUBE_TOKEN)
service_account_variable_id=$(ensure "${variables_path}" key TF_VAR_op_service_account_token variable_body \
  TF_VAR_op_service_account_token "${op_service_account_token_description}" ENV SEED_OP_SERVICE_ACCOUNT_TOKEN)

cat <<IDS
organization=${organization_id}
team=${team_id}
template=${template_id}
ssh=${ssh_id}
workspace=${workspace_id}
variable_TERRAKUBE_ENDPOINT=${endpoint_variable_id}
variable_TERRAKUBE_TOKEN=${token_variable_id}
variable_op_service_account_token=${service_account_variable_id}
IDS
