dependencies {
  paths = flatten(distinct(concat(
    get_env("ECP_TF_BACKEND_STORAGE_AZURE_L0", "") == "" || get_env("ECP_TF_BACKEND_STORAGE_AZURE_L1", "") == "" ? [
      format("%s/../../../level0/bootstrap/az-launchpad-bootstrap-helper", replace(get_original_terragrunt_dir(), "\\", "/"))
    ] : [],
    [
      format("%s/../../management/az-alz-base", replace(get_original_terragrunt_dir(), "\\", "/"))
    ]
  )))
}

dependency "az-ecp-parent" {
  config_path = format("%s/../../ecproot/az-ecp-parent", replace(get_original_terragrunt_dir(), "\\", "/"))
  mock_outputs = {
    parent_management_group_name = "mock-mg"
    parent_management_group_id   = "/providers/Microsoft.Management/managementGroups/mock-mg"
    role_group_contributor_name  = "mock-role-group-contributor"
    role_group_contributor_id    = "00000000-0000-0000-0000-000000000000"
    role_group_reader_name       = "mock-role-group-reader"
    role_group_reader_id         = "00000000-0000-0000-0000-000000000000"
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
  mock_outputs_merge_strategy_with_state  = "deep_map_only"
}

dependency "az-amba-management-resources" {
  config_path = format("%s/../az-amba-management-resources", replace(get_original_terragrunt_dir(), "\\", "/"))
  mock_outputs = {
    resource_group_name                 = "mock-rg"
    resource_group_id                   = "subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/mock-rg"
    user_assigned_managed_identity_id   = "subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/mock-rg/providers/Microsoft.ManagedIdentity/userAssignedIdentities/mock-id"
    user_assigned_managed_identity_name = "mock-id"
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
  mock_outputs_merge_strategy_with_state  = "deep_map_only"
}

dependency "az-amba-shared-library-render" {
  config_path = format("%s/../az-amba-shared-library-render", replace(get_original_terragrunt_dir(), "\\", "/"))
  mock_outputs = {
    alz_library_path_shared                = "mock-path"
    alz_library_artefact_templating_result = "mock"
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
  mock_outputs_merge_strategy_with_state  = "deep_map_only"
}

locals {
  alz_library_path_base            = format("%s/lib/ecp-lib/platform/", replace(get_repo_root(), "\\", "/"))
  alz_library_path_unit            = "${replace(get_terragrunt_dir(), "\\", "/")}/lib/"
  alz_library_path_shared_rendered = "${trimsuffix(local.TG_DOWNLOAD_DIR, "/")}/${uuidv5("dns", "${local.alz_library_path_base}/amba-artefacts")}/"

  ################# terragrunt specifics #################
  TG_DOWNLOAD_DIR = replace(coalesce(
    try(get_env("TG_DOWNLOAD_DIR"), null),
    try(get_env("TMPDIR"), null),
    try(trimspace(run_cmd("--terragrunt-quiet", "pwsh", "-NoLogo", "-NoProfile", "-NonInteractive", "-Command", "[System.IO.Path]::GetTempPath()")), null),
    "/tmp"
  ), "\\", "/")

  # see if backend variables are set
  backend_config_present = alltrue([
    get_env("ECP_TG_BACKEND_LEVEL1_SUBSCRIPTION_ID", "") != "",
    get_env("ECP_TG_BACKEND_LEVEL1_RESOURCE_GROUP_NAME", "") != "",
    get_env("ECP_TG_BACKEND_LEVEL1_NAME", "") != "",
    get_env("ECP_TG_BACKEND_LEVEL1_CONTAINER", "") != ""
  ])

  ################# bootstrap-helper unit output (fallback) #################
  bootstrap_helper_folder = "${local.TG_DOWNLOAD_DIR}/${uuidv5("dns", "az-launchpad-bootstrap-helper")}"
  bootstrap_helper_output = jsondecode(
    try(file("${local.bootstrap_helper_folder}/terraform_output.json"), "{}")
  )

  bootstrap_backend_type         = "azurerm"
  bootstrap_backend_type_changed = false

  backend_config = local.backend_config_present ? {
    subscription_id      = get_env("ECP_TG_BACKEND_LEVEL1_SUBSCRIPTION_ID")
    resource_group_name  = get_env("ECP_TG_BACKEND_LEVEL1_RESOURCE_GROUP_NAME")
    storage_account_name = get_env("ECP_TG_BACKEND_LEVEL1_NAME")
    container_name       = get_env("ECP_TG_BACKEND_LEVEL1_CONTAINER")
    use_azuread_auth     = true
    key                  = "${basename(path_relative_to_include())}.tfstate"
    } : {
    subscription_id      = local.bootstrap_helper_output.backend_storage_accounts["l1"].subscription_id
    resource_group_name  = local.bootstrap_helper_output.backend_storage_accounts["l1"].resource_group_name
    storage_account_name = local.bootstrap_helper_output.backend_storage_accounts["l1"].name
    container_name       = local.bootstrap_helper_output.backend_storage_accounts["l1"].tf_backend_container
    use_azuread_auth     = true
    key                  = "${basename(path_relative_to_include())}.tfstate"

    # ECP fully provisions the backend during initial run with backend/* modules
    #     and also handles state migration
    skip_resource_group_creation  = true
    skip_storage_account_creation = true
    skip_container_creation       = true
    skip_versioning               = true
  }

  ################# tags #################
  unit_common_azure_tags = {
    # "hidden-ecpTgUnitCommon" = format("%s/unit-common.hcl", replace(get_parent_terragrunt_dir(), "\\", "/"))
  }
}

terraform {
  # in order to successfully DESTROY on freshly initialized agents, make sure
  #     the shared ALZ library is present locally. terragrunt dependencies only work forward ;-)
  before_hook "assure-shared-library-render-before-destroy" {
    commands = [
      "destroy"
    ]
    execute = [
      "pwsh",
      "-NoLogo", "-NoProfile", "-NonInteractive",
      "-Command",
      <<-EOT
  Get-ChildItem Env:TF_VAR_* | Remove-Item -ErrorAction Stop
  & terragrunt run plan --non-interactive --working-dir '${replace(get_original_terragrunt_dir(), "\\", "/")}/../az-amba-shared-library-render'
  exit $LASTEXITCODE
EOT
    ]
    run_on_error = false
  }

  # remove any remaining AMBA resources that were deployed by policies DINE actions.
  #     detects those by tag (_deployed_by_amba by default)
  after_hook "remove-amba-resources-after-destroy" {
    commands = [
      "destroy"
    ]
    execute = [
      "pwsh",
      "-NoLogo", "-NoProfile", "-NonInteractive",
      "-Command",
      <<-EOT
  Get-ChildItem Env:TF_VAR_* | Remove-Item -ErrorAction Stop
  WRITE-OUTPUT ""
  WRITE-OUTPUT "Removing remaining AMBA resources, identified by AMBA resource tag '_deployed_by_amba'"
  WRITE-OUTPUT "  executing a series for terraform actions:"
  WRITE-OUTPUT ""
  WRITE-OUTPUT "   - amba_policy_assignment..."
  WRITE-OUTPUT ""
  & terragrunt run apply --all --non-interactive --working-dir '${replace(get_original_terragrunt_dir(), "\\", "/")}' -- -invoke="action.azapi_resource_action.amba_policy_assignment_delete"
  WRITE-OUTPUT ""
  WRITE-OUTPUT "   - amba_policy_set_definition..."
  WRITE-OUTPUT ""
  & terragrunt run apply --all --non-interactive --working-dir '${replace(get_original_terragrunt_dir(), "\\", "/")}' -- -invoke="action.azapi_resource_action.amba_policy_set_definition_delete"
  WRITE-OUTPUT ""
  WRITE-OUTPUT "   - amba_policy_definition..."
  WRITE-OUTPUT ""
  & terragrunt run apply --all --non-interactive --working-dir '${replace(get_original_terragrunt_dir(), "\\", "/")}' -- -invoke="action.azapi_resource_action.amba_policy_definition_delete"
  WRITE-OUTPUT ""
  WRITE-OUTPUT "   - amba_role_assignment..."
  WRITE-OUTPUT ""
  & terragrunt run apply --all --non-interactive --working-dir '${replace(get_original_terragrunt_dir(), "\\", "/")}' -- -invoke="action.azapi_resource_action.amba_role_assignment_delete"
  WRITE-OUTPUT ""
  WRITE-OUTPUT "   - amba_user_assigned_managed_identity..."
  WRITE-OUTPUT ""
  & terragrunt run apply --all --non-interactive --working-dir '${replace(get_original_terragrunt_dir(), "\\", "/")}' -- -invoke="action.azapi_resource_action.amba_user_assigned_managed_identity_delete"
  WRITE-OUTPUT ""
  WRITE-OUTPUT "   - amba_alert..."
  WRITE-OUTPUT ""
  & terragrunt run apply --all --non-interactive --working-dir '${replace(get_original_terragrunt_dir(), "\\", "/")}' -- -invoke="action.azapi_resource_action.amba_alert_delete"
  WRITE-OUTPUT ""
  WRITE-OUTPUT "   - amba_alert_processing_rule..."
  WRITE-OUTPUT ""
  & terragrunt run apply --all --non-interactive --working-dir '${replace(get_original_terragrunt_dir(), "\\", "/")}' -- -invoke="action.azapi_resource_action.amba_alert_processing_rule_delete"
  WRITE-OUTPUT ""
  WRITE-OUTPUT "   - amba_action_group..."
  WRITE-OUTPUT ""
  & terragrunt run apply --all --non-interactive --working-dir '${replace(get_original_terragrunt_dir(), "\\", "/")}' -- -invoke="action.azapi_resource_action.amba_action_group_delete"
  WRITE-OUTPUT ""
  WRITE-OUTPUT "   - amba_resource_group..."
  WRITE-OUTPUT ""
  & terragrunt run apply --all --non-interactive --working-dir '${replace(get_original_terragrunt_dir(), "\\", "/")}' -- -invoke="action.azapi_resource_action.amba_resource_group_delete"
  WRITE-OUTPUT ""

  exit $LASTEXITCODE
EOT
    ]
    run_on_error = false
  }
}

remote_state {
  backend = local.bootstrap_backend_type
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite"
  }
  config       = local.backend_config
  disable_init = tobool(get_env("TERRAGRUNT_DISABLE_INIT", "false"))
}

inputs = {
  azure_tags = local.unit_common_azure_tags

  # additional ALZ library paths (for ALZ provider configuration)
  alz_library_path_shared_rendered = local.alz_library_path_shared_rendered

  amba_root_management_group_name        = dependency.az-ecp-parent.outputs.parent_management_group_name
  amba_resource_group_id                 = dependency.az-amba-management-resources.outputs.resource_group_id
  amba_user_assigned_managed_identity_id = dependency.az-amba-management-resources.outputs.user_assigned_managed_identity_id
}
