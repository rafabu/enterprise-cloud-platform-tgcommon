dependencies {
  paths = flatten(distinct(concat(
    get_env("ECP_TF_BACKEND_STORAGE_AZURE_L0", "") == "" || get_env("ECP_TF_BACKEND_STORAGE_AZURE_L1", "") == "" ? [
      format("%s/../../../level0/bootstrap/az-launchpad-bootstrap-helper", replace(get_original_terragrunt_dir(), "\\", "/"))
    ] : []
  )))
}

dependency "az-amba-base" {
  config_path = format("%s/../az-amba-base", replace(get_original_terragrunt_dir(), "\\", "/"))
  mock_outputs = {
    amba_policy_assignment_thumbprints = {
      assignmentkey-01 = {
        id                   = "/providers/Microsoft.Management/managementGroups/mock-mg/providers/Microsoft.Authorization/policyAssignments/mock-assignment-01"
        name                 = "mock-assignment-01"
        parametersThumbprint = "ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff"
        policyDefinitionId   = "/providers/Microsoft.Management/managementGroups/mock-mg/providers/Microsoft.Authorization/policySetDefinitions/mock-policyset"
        policyDefinitionReferenceIds = [
          "mock-policy-ref-01",
          "mock-policy-ref-02"
        ]
        policyDefinitionThumbprint = "ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff"
        scope                      = "/providers/Microsoft.Management/managementGroups/mock-mg"
      }
      assignmentkey-02 = {
        id                           = "/providers/Microsoft.Management/managementGroups/mock-mg/providers/Microsoft.Authorization/policyAssignments/mock-assignment-02"
        name                         = "mock-assignment-02"
        parametersThumbprint         = "ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff"
        policyDefinitionId           = "/providers/Microsoft.Management/managementGroups/mock-mg/providers/Microsoft.Authorization/policyDefinitions/mock-policy"
        policyDefinitionReferenceIds = null
        policyDefinitionThumbprint   = "ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff"
        scope                        = "/providers/Microsoft.Management/managementGroups/mock-mg"
      }
    }
    amba_policy_assignment_subscription_thumbprints = {
      mock-subscription = {
        "id" = "/subscriptions/00000000-0000-0000-0000-000000000000"
        "managementGroups" = [
          "mock-mg-name-01",
          "mock-mg-name-02"
        ]
        "policyAssignmentsThumbprint" = "ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff"
        "subscriptionId"              = "00000000-0000-0000-0000-000000000000"
      }
    }
  }


  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
  mock_outputs_merge_strategy_with_state  = "deep_map_only"
}

locals {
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
  policy_assignments_with_thumbprints             = dependency.az-amba-base.outputs.amba_policy_assignment_thumbprints
  subscription_policy_assignments_with_thumbprint = dependency.az-amba-base.outputs.amba_policy_assignment_subscription_thumbprints
}
