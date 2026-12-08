
locals {
  # Read all the locals from the different levels to enable overridable locals e.g. for backend configuration
  root_locals     = read_terragrunt_config(format("%s/../../../../root.hcl", replace(get_terragrunt_dir(), "\\", "/"))).locals
  env_locals      = read_terragrunt_config(format("%s/../../../env.hcl", replace(get_terragrunt_dir(), "\\", "/"))).locals
  level_locals    = read_terragrunt_config(format("%s/../../level.hcl", replace(get_terragrunt_dir(), "\\", "/"))).locals
  area_locals     = read_terragrunt_config(format("%s/../area.hcl", replace(get_terragrunt_dir(), "\\", "/"))).locals
  versions_locals = read_terragrunt_config("${replace(get_parent_terragrunt_dir(), "\\", "/")}/root-versions.hcl").locals
  unit_config_path = format(
    "%s/lib/terragrunt-common/ecp-v1/%s/unit-config.hcl",
    replace(get_repo_root(), "\\", "/"),
    can(regex("(?:^|/)level3/vending/[^/]+$", replace(get_terragrunt_dir(), "\\", "/")))
    # vending: collapse to the shared unit -> "<level3>/vending/az-alz-vending-subscription"
    ? format(
      "%s/az-alz-vending-subscription",
      regexall("^.*(?:/)(.+?(?:/).+?)(?:/).+?$", replace(get_terragrunt_dir(), "\\", "/"))[0][0]
    )
    # default: last three folders -> "<level>/<area>/<unit>"
    : regexall("^.*(?:/)(.+?(?:/).+?(?:/).+?)$", replace(get_terragrunt_dir(), "\\", "/"))[0][0]
  )
  unit_config_locals = read_terragrunt_config(local.unit_config_path).locals

  merged_locals = merge(
    local.root_locals,
    # local.versions_vars.locals,
    local.env_locals,
    local.level_locals,
    local.area_locals,
    local.unit_config_locals
  )

  terraform_command = get_terraform_command()

  ######## ECP Defaults ########

  ecp_azure_main_location                        = "WestEurope"
  ecp_network_main_ipv4_address_space            = "10.0.0.0/16"
  ecp_azure_devops_organization_name             = "<not_defined>"
  ecp_azure_devops_project_name                  = "ECP"
  ecp_azure_devops_automation_repository_name    = "ECP.Automation"
  ecp_azure_devops_configuration_repository_name = "ECP.Configuration"
  ecp_azure_devops_pool_type                     = coalesce(local.merged_locals.ecp_azure_devops_pool_type, "ManagedDevOpsPool")
  ecp_azure_root_parent_management_group_id      = "mg-ecpa-root"

  deployment_unit_default = "main"

  ######## Launchpad ########
  ecp_launchpad_subscription_id    = coalesce(local.merged_locals.ecp_launchpad_subscription_id, "00000000-0000-0000-0000-000000000000") # from env.hcl normally
  ecp_management_subscription_id   = local.merged_locals.ecp_management_subscription_id
  ecp_connectivity_subscription_id = coalesce(local.merged_locals.ecp_connectivity_subscription_id, "00000000-0000-0000-0000-000000000000")
  ecp_identity_subscription_id     = coalesce(local.merged_locals.ecp_identity_subscription_id, "00000000-0000-0000-0000-000000000000")
  ecp_security_subscription_id     = coalesce(local.merged_locals.ecp_security_subscription_id, "00000000-0000-0000-0000-000000000000")

  ecp_launchpad_subscription_id_provider    = local.ecp_launchpad_subscription_id == "00000000-0000-0000-0000-000000000000" ? local.ecp_management_subscription_id : local.ecp_launchpad_subscription_id
  ecp_management_subscription_id_provider   = local.ecp_management_subscription_id # the management group subscription must always be defined
  ecp_connectivity_subscription_id_provider = local.ecp_connectivity_subscription_id == "00000000-0000-0000-0000-000000000000" ? local.ecp_management_subscription_id : local.ecp_connectivity_subscription_id
  ecp_identity_subscription_id_provider     = local.ecp_identity_subscription_id == "00000000-0000-0000-0000-000000000000" ? local.ecp_management_subscription_id : local.ecp_identity_subscription_id
  ecp_security_subscription_id_provider     = local.ecp_security_subscription_id == "00000000-0000-0000-0000-000000000000" ? local.ecp_management_subscription_id : local.ecp_security_subscription_id

  ecp_environment_stage = local.merged_locals.ecp_deployment_env
  ecp_environment_name  = lower("${local.merged_locals.ecp_deployment_code}-${substr(local.merged_locals.ecp_deployment_env, 0, 1)}${local.merged_locals.ecp_deployment_number}")


  ecp_configuration_repo = "github.com/rafabu/enterprise-cloud-platform-conf.git"
  ecp_azure_modules_repo = "github.com/rafabu/enterprise-cloud-platform-azure.git"

  tfplan_path = get_env("TF_PLAN_PATH", "./")


  ############ Tags ############
  root_common_azure_tags = {
    # "hidden-ecpTgUnitRootCommon" = format("%s/root-common.hcl", replace(get_parent_terragrunt_dir(), "\\", "/"))
    createdBy = "ecp-terraform"
    # tag helps to identify resources deployed by ECP (e.g. for reporting or cleanups)
    #    hidden as to not clutter up UI (and make it less likely to be accidentally modified by users)
    hidden-deployed_by_ecp = "true"
  }
}

# remote state logic is in each unit-common.hcl file
# remote_state {}

terraform {
  # 'ref': unlike the examples in the Terragrunt documentation, the ref parameter doesn't come at the end of the path. If set there, it will break (last examined with terragrunt v1.1.3)
  #        e.g. like "git::github.com/rafabu/enterprise-cloud-platform-azure.git?ref=dev/modules-tf//launchpad-bootstrap-helper"
  source = "git::${local.ecp_azure_modules_repo}?ref=${local.versions_locals.ecp_azure_modules_repo_version}/modules-tf//${local.unit_config_locals.azure_tf_module_folder}"

  # Force Terraform to keep trying to acquire a lock for
  # up to 20 minutes if someone else already has the lock
  extra_arguments "retry_lock" {
    commands = get_terraform_commands_that_need_locking()
    arguments = [
      "-lock-timeout=20m"
    ]
  }
  extra_arguments "init" {
    commands = ["init"]
    arguments = [
      "-lock=false" # assure we don't need "Blob Data Contributor"
    ]
  }
  extra_arguments "plan" {
    commands = ["plan"]
    arguments = [
      "--out=${local.tfplan_path}${basename(path_relative_to_include())}.tfplan",
      "-lock=false" # assure we don't need "Blob Data Contributor"
    ]
  }
  # TODO:
  # WHEN IN AUTOMATION and plan file exists:
  #     run apply using the previously saved plan file
  # # # extra_arguments "apply_from_saved_plan" {
  # # #   commands  = ["apply"]
  # # #   arguments = [
  # # #     "-input=false",
  # # #     "${local.tfplan_path}${basename(path_relative_to_include())}.tfplan"
  # # #   ]
  # # # }
}

# add providers conditionally based on module name
generate "provider" {
  path      = "providers.tf"
  if_exists = "overwrite"
  contents = <<EOF
%{if contains(
  ["az-alz-base"],
  basename(replace(get_terragrunt_dir(), "\\", "/"))
  )}
provider "alz" {
  tenant_id       = "${local.merged_locals.ecp_entra_tenant_id}"
  subscription_id = "${local.ecp_management_subscription_id_provider}"
  environment         = "public"
  library_fetch_dependencies = true
  library_overwrite_enabled = true
  library_references = [
    {
      path = "platform/${try(local.merged_locals.ecp_deployment_alz_library, "alz")}"
      ref = "${try(local.merged_locals.ecp_deployment_alz_library, "alz") == "alz" ? local.versions_locals.tf_provider_alz_alz_lib_version : local.versions_locals.tf_provider_alz_slz_lib_version}"
    },
    # load additional ALZ artifacts via ecp's own library
    {
      custom_url = "file::${replace(get_repo_root(), "\\", "/")}/lib/ecp-lib/platform/${try(local.merged_locals.ecp_deployment_alz_library, "alz")}-artefacts/?archive=false"
    },
    # template-rendered local path (variable interpreted by terraform, not terragrunt: hence double $ sign)
    {
      custom_url = "file::$${var.alz_library_path_shared_rendered}?archive=false"
    }
  ]
  suppress_warning_policy_role_assignments = false
}
%{endif}

%{if contains(
  ["az-amba-base"],
  basename(replace(get_terragrunt_dir(), "\\", "/"))
  )}
provider "alz" {
  tenant_id       = "${local.merged_locals.ecp_entra_tenant_id}"
  subscription_id = "${local.ecp_management_subscription_id_provider}"
  environment         = "public"
  library_fetch_dependencies = true
  library_overwrite_enabled = true
  library_references = [
    {
      path = "platform/amba"
      ref = "${local.versions_locals.tf_provider_alz_amba_lib_version}"
    },
    # load additional ALZ artifacts via ecp's own library
    {
      custom_url = "file::${replace(get_repo_root(), "\\", "/")}/lib/ecp-lib/platform/${try(local.merged_locals.ecp_deployment_alz_library, "alz")}-artefacts/?archive=false"
    },
    # template-rendered local path (variable interpreted by terraform, not terragrunt: hence double $ sign)
    {
      custom_url = "file::$${var.alz_library_path_shared_rendered}?archive=false"
    }
  ]
  suppress_warning_policy_role_assignments = false
}
%{endif}

%{if contains(
  ["az-amba-management-resources"],
  basename(replace(get_terragrunt_dir(), "\\", "/"))
  )}
provider "azapi" {
  alias  = "management"

  tenant_id       = "${local.merged_locals.ecp_entra_tenant_id}"
  subscription_id = "${local.ecp_management_subscription_id_provider}"

  environment         = "public"
}
%{endif}

%{if contains(
  ["az-launchpad-bootstrap-helper", "az-alz-base", "az-alz-connectivity-virtual-wan", "az-alz-connectivity-hub-spoke", "az-alz-management-resources", "az-connectivity-bastion", "az-connectivity-management", "az-privatelink-privatedns-zones", "ado-mpool", "az-ecp-parent", "az-launchpad-backend", "az-devcenter", "az-platform-subscriptions", "az-amba-base"],
  basename(replace(get_terragrunt_dir(), "\\", "/"))
  )}
provider "azapi" {
  tenant_id       = "${local.merged_locals.ecp_entra_tenant_id}"
  subscription_id = "${local.ecp_launchpad_subscription_id_provider}"

  environment         = "public"
}
%{endif}

%{if contains(
  ["az-ecp-parent", "ado-mpool", "az-launchpad-bootstrap-helper", "az-connectivity-bastion", "entraid-policies"],
  basename(replace(get_terragrunt_dir(), "\\", "/"))
  )}
provider "azuread" {
  tenant_id       = "${local.merged_locals.ecp_entra_tenant_id}"
}
%{endif}

provider "azurecaf" {}

%{if contains(
  ["ado-mpool", "ado-project", "ado-repo-sync-automation", "ado-repo-sync-configuration", "ado-pipeline"],
  basename(replace(get_terragrunt_dir(), "\\", "/"))
  )}
provider "azuredevops" {
  org_service_url = "https://dev.azure.com/$${var.ecp_azure_devops_organization_name}"
}
%{endif}

%{if contains(
  ["ado-mpool", "az-ecp-parent", "az-devcenter", "az-launchpad-bootstrap-finalizer"],
  basename(replace(get_terragrunt_dir(), "\\", "/"))
  )}
provider "azurerm" {
  alias  = "launchpad"

  tenant_id       = "${local.merged_locals.ecp_entra_tenant_id}"
  subscription_id = "${local.ecp_launchpad_subscription_id_provider}"

  environment         = "public"
  storage_use_azuread = true

  resource_provider_registrations = "none"

  features {}
}
%{endif}

%{if contains(
  ["az-launchpad-backend"],
  basename(replace(get_terragrunt_dir(), "\\", "/"))
  )}
# azurerm 5.x specific (handles subscription-specific resource provider registration)
provider "azurerm" {
  alias  = "launchpad"

  tenant_id       = "${local.merged_locals.ecp_entra_tenant_id}"
  subscription_id = "${local.ecp_launchpad_subscription_id_provider}"

  environment         = "public"
  storage_use_azuread = true

  resource_provider_registrations = "core"

  # add all required providers for the launchpad subscription to hosts its resources
  resource_providers_to_register = [
    "Microsoft.DevCenter",
    "Microsoft.DevOpsInfrastructure",
    "Microsoft.Quota"
  ]

  features {}
}
%{endif}

%{if contains(
  ["az-alz-connectivity-virtual-wan", "az-alz-connectivity-hub-spoke", "az-alz-management-resources", "az-connectivity-management"],
  basename(replace(get_terragrunt_dir(), "\\", "/"))
  )}
provider "azurerm" {
  alias  = "connectivity"

  tenant_id       = "${local.merged_locals.ecp_entra_tenant_id}"
  subscription_id = "${local.ecp_connectivity_subscription_id_provider}"

  environment         = "public"
  storage_use_azuread = true

  resource_provider_registrations = "none"

  features {}
}
%{endif}

%{if contains(
  ["az-alz-management-resources", "az-connectivity-management", "az-amba-management-resources"],
  basename(replace(get_terragrunt_dir(), "\\", "/"))
  )}
provider "azurerm" {
  alias  = "management"
  tenant_id       = "${local.merged_locals.ecp_entra_tenant_id}"
  subscription_id = "${local.ecp_management_subscription_id_provider}"

  environment         = "public"
  storage_use_azuread = true

  resource_provider_registrations = "none"

  features {}
}
%{endif}

%{if contains(
  ["az-alz-base", "az-alz-connectivity-virtual-wan", "az-alz-connectivity-hub-spoke", "az-privatelink-privatedns-zones", "az-amba-base"],
  basename(replace(get_terragrunt_dir(), "\\", "/"))
  )}
provider "modtm" {
  enabled = false
}
%{endif}

%{if contains(
  ["entraid-policies"],
  basename(replace(get_terragrunt_dir(), "\\", "/"))
  )}
provider "msgraph" {
  tenant_id = "${local.merged_locals.ecp_entra_tenant_id}"
}
%{endif}

%{if contains(
  ["ado-mpool", "ado-project", "az-alz-connectivity-virtual-wan", "az-alz-connectivity-hub-spoke", "az-ecp-parent", "az-platform-subscriptions", "devcenter"],
  basename(replace(get_terragrunt_dir(), "\\", "/"))
)}
provider "time" {}
%{endif}

# subscription vending
%{if strcontains(replace(get_terragrunt_dir(), "\\", "/"), "/level3/vending/")}
provider "azapi" {
  tenant_id       = "${local.merged_locals.ecp_entra_tenant_id}"
  subscription_id = "${local.ecp_launchpad_subscription_id_provider}"

  environment         = "public"
}
provider "azuread" {
  tenant_id       = "${local.merged_locals.ecp_entra_tenant_id}"
}
provider "azuredevops" {
  org_service_url = "https://dev.azure.com/$${var.ecp_azure_devops_organization_name}"
}
# vending still references azurerm in module avm-ptn-alz-sub-vending (v0.3.1) via
#     avm-res-network-virtualnetwork (v0.17.1) which requires azurerm 4.x
provider "azurerm" {
  tenant_id       = "${local.merged_locals.ecp_entra_tenant_id}"
  # uses launchpad's subscription - modules create their own, instanced provider for the landing zone
  subscription_id = "${local.ecp_launchpad_subscription_id_provider}"

  environment         = "public"
  storage_use_azuread = true

  resource_provider_registrations = "none"

  features {}
}
%{endif}
EOF
}

generate "versions" {
  path      = "versions.tf"
  if_exists = "overwrite"
  contents = <<EOF
terraform {
  required_version = "${local.versions_locals.tf_required_version}"

  required_providers {
%{if contains(
  ["az-alz-base", "az-amba-base"],
  basename(replace(get_terragrunt_dir(), "\\", "/"))
  )}
    alz = {
      source  = "azure/alz"
      version = "${local.versions_locals.tf_provider_alz_version}"
    }
%{endif}
%{if contains(
  ["ado-mpool", "az-launchpad-bootstrap-finalizer", "az-launchpad-bootstrap-helper", "az-connectivity-bastion", "entraid-policies"],
  basename(replace(get_terragrunt_dir(), "\\", "/"))
  )}
    azuread = {
      source  = "hashicorp/azuread"
      version = "${local.versions_locals.tf_provider_azuread_version}"
    }
%{endif}
    azurecaf = {
      source  = "aztfmod/azurecaf"
      version = "${local.versions_locals.tf_provider_azurecaf_version}"
    }
%{if contains(
  ["az-alz-management-resources", "az-alz-connectivity-virtual-wan", "az-alz-connectivity-hub-spoke"],
  basename(replace(get_terragrunt_dir(), "\\", "/"))
  )}
    # units still needing azurerm 4.x for some resources (mostly AVM modules)
    #    - avm-ptn-alz-management: v0.9.0
    #    - avm-ptn-alz-connectivity-virtual-wan: v0.17.2
    #    - avm-ptn-alz-connectivity-hub-and-spoke-vnet: v0.17.5
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "${local.versions_locals.tf_provider_azurerm_version_4}"
    }
%{endif}
%{if contains(
  ["az-launchpad-bootstrap-finalizer", "az-launchpad-backend", "az-devcenter", "ado-mpool", "az-ecp-parent", "az-connectivity-management"],
  basename(replace(get_terragrunt_dir(), "\\", "/"))
  )}
    # units fully azurerm 5.x compatible
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "${local.versions_locals.tf_provider_azurerm_version_5}"
    }
%{endif}
%{if contains(
  ["az-launchpad-bootstrap-helper", "az-alz-base", "az-alz-connectivity-virtual-wan", "az-alz-connectivity-hub-spoke", "az-alz-management-resources", "az-connectivity-bastion", "az-connectivity-management", "az-privatelink-privatedns-zones", "ado-mpool", "az-ecp-parent", "az-launchpad-backend", "az-devcenter", "az-platform-subscriptions", "az-amba-base", "az-amba-management-resources"],
  basename(replace(get_terragrunt_dir(), "\\", "/"))
  )}
    azapi = {
      source  = "azure/azapi"
      version = "${local.versions_locals.tf_provider_azapi_version}"
    }
%{endif}
%{if contains(
  ["ado-mpool", "ado-project", "ado-repo-sync-automation", "ado-repo-sync-configuration", "ado-pipeline"],
  basename(replace(get_terragrunt_dir(), "\\", "/"))
  )}
    azuredevops = {
      source  = "microsoft/azuredevops"
      version = "${local.versions_locals.tf_provider_azuredevops_version}"
    }
%{endif}
    local = {
      source  = "hashicorp/local"
      version = "${local.versions_locals.tf_provider_local_version}"
    }
    random = {
      source  = "hashicorp/random"
      version = "${local.versions_locals.tf_provider_random_version}"
    }
%{if contains(
  ["entraid-policies"],
  basename(replace(get_terragrunt_dir(), "\\", "/"))
  )}
    msgraph = {
      source  = "Microsoft/msgraph"
      version = "${local.versions_locals.tf_provider_msgraph_version}"
    }
%{endif}
%{if contains(
  ["az-alz-shared-library-render", "az-ecp-parent", "az-launchpad-bootstrap-helper"],
  basename(replace(get_terragrunt_dir(), "\\", "/"))
  )}
    external = {
      source  = "hashicorp/external"
      version = "${local.versions_locals.tf_provider_external_version}"
    }
%{endif}
%{if contains(
  ["az-launchpad-bootstrap-helper"],
  basename(replace(get_terragrunt_dir(), "\\", "/"))
  )}
    http = {
      source  = "hashicorp/http"
      version = "${local.versions_locals.tf_provider_http_version}"
    }
%{endif}
%{if contains(
  ["az-alz-base", "az-alz-connectivity-virtual-wan", "az-alz-connectivity-hub-spoke", "az-privatelink-privatedns-zones", "az-amba-base"],
  basename(replace(get_terragrunt_dir(), "\\", "/"))
  )}
    modtm = {
      source  = "azure/modtm"
      version = "${local.versions_locals.tf_provider_modtm_version}"
    }
%{endif}
%{if contains(
  ["az-alz-base", "az-alz-connectivity-virtual-wan", "az-alz-connectivity-hub-spoke", "az-connectivity-management", "az-devcenter", "az-ecp-parent", "ado-mpool", "ado-project", "az-amba-base"],
  basename(replace(get_terragrunt_dir(), "\\", "/"))
)}
    time = {
      source  = "hashicorp/time"
      version = "${local.versions_locals.tf_provider_time_version}"
    }
%{endif}
%{if strcontains(replace(get_terragrunt_dir(), "\\", "/"), "/level3/vending/")}
    # subscription vending
    azapi = {
      source  = "azure/azapi"
      version = "${local.versions_locals.tf_provider_azapi_version}"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "${local.versions_locals.tf_provider_azuread_version}"
    }
    azuredevops = {
      source  = "microsoft/azuredevops"
      version = "${local.versions_locals.tf_provider_azuredevops_version}"
    }
    # vending avm-ptn-alz-sub-vending (v0.3.2) no longer requires azurerm - hence we can reference azurerm 5
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "${local.versions_locals.tf_provider_azurerm_version_5}"
    }
%{endif}
  }
}
EOF
}

################# Terraform Import Statements #################
#      allows importing pre-existing resources into terraform state
generate "import" {
  path      = "import-resources.tf"
  if_exists = "overwrite"
  contents = <<EOF
%{if contains(
  ["az-alz-base"],
  basename(replace(get_terragrunt_dir(), "\\", "/"))
  ) && "${local.terraform_command}" != "destroy"}

# re-use the pre-created ECP parent management group
#     note: id must match ${local.ecp_environment_name}-mg-ecpa-deployment
import {
  to = module.alz.azapi_resource.management_groups_level_0["${local.ecp_environment_name}-mg-ecpa-deployment"] # Must be YOUR resource
  id = var.alz_parent_management_group_resource_id
}

%{endif}

%{if contains(
  ["az-alz-base"],
  basename(replace(get_terragrunt_dir(), "\\", "/"))
) && "${local.terraform_command}" == "destroy"}

###### terraform state remove 'module.alz.azapi_resource.management_groups_level_0'
###### move subscription out of management group before destroying the mg itself --> ECP root
###### az account management-group subscription add --name "${local.ecp_environment_name}-mg-ecpa-deployment" --subscription Subscription

# prevent destruction of pre-created parent management group
# removed {
#   from = module.alz.azapi_resource.management_groups_level_0 # ["${local.ecp_environment_name}-mg-ecpa-deployment"]

#   lifecycle {
#     destroy = false  # Keep the resource in Azure when destroying
#   }
# }

%{endif}
EOF
}

inputs = {

  ecp_automation_terragrunt_version = local.versions_locals.tg_version_automation
  ecp_automation_terraform_version  = local.versions_locals.tf_version_automation

  azure_location = local.ecp_azure_main_location
  azure_resource_name_elements = {
    prefixes      = [local.ecp_environment_name]
    name          = local.merged_locals.ecp_deployment_area
    suffixes      = try([local.merged_locals.ecp_deployment_unit], [])
    random_length = try(local.merged_locals.ecp_resource_name_random_length, 0)
  }
  azure_tags = local.root_common_azure_tags

  ecp_environment_name  = local.ecp_environment_name
  ecp_environment_stage = local.ecp_environment_stage

  ecp_network_main_ipv4_address_space = local.ecp_network_main_ipv4_address_space

  slz_allowed_locations = try(local.merged_locals.ecp_azure_allowed_locations, null)

  # ECP Platform Azure Subscriptions variables
  ecp_management_subscription_id   = local.ecp_management_subscription_id_provider
  ecp_launchpad_subscription_id    = local.ecp_launchpad_subscription_id_provider
  ecp_identity_subscription_id     = local.ecp_identity_subscription_id_provider
  ecp_security_subscription_id     = local.ecp_security_subscription_id_provider
  ecp_connectivity_subscription_id = local.ecp_connectivity_subscription_id_provider

  ecp_azure_devops_organization_name             = local.ecp_azure_devops_organization_name
  ecp_azure_devops_project_name                  = local.ecp_azure_devops_project_name
  ecp_azure_devops_automation_repository_name    = local.ecp_azure_devops_automation_repository_name
  ecp_azure_devops_configuration_repository_name = local.ecp_azure_devops_configuration_repository_name
  ecp_azure_root_parent_management_group_id      = local.ecp_azure_root_parent_management_group_id

  ecp_azure_devops_pool_type = local.ecp_azure_devops_pool_type

  ecp_configuration_repo         = local.ecp_configuration_repo
  ecp_configuration_repo_version = local.versions_locals.ecp_configuration_repo_version
  # extract relative path from git repo root to root.hcl file (and remove leading slash if any)
  ecp_configuration_repo_deployment_root_path = replace(replace(replace(dirname(abspath(format("%s/../../../../root.hcl", replace(get_terragrunt_dir(), "\\", "/")))), "\\", "/"), replace(get_repo_root(), "\\", "/"), ""), "/^//", "")

  ecp_deployment_alz_library = try(local.merged_locals.ecp_deployment_alz_library, "alz")

  ##################################################################################
  ###  Level2
  ##################################################################################
  ###  Connectivity - Virtual WAN
  virtual_wan_hubs = {
    "ecpa-default-location" = {
      sku = "Basic"
    }
  }

  # terraform module versions
  avm-ptn-alz_version                                    = local.versions_locals.tf_module_avm-ptn-alz_version
  avm-ptn-alz-connectivity-virtual-wan_version           = local.versions_locals.tf_module_avm-ptn-alz-connectivity-virtual-wan_version
  avm-ptn-alz-connectivity-hub-and-spoke-vnet_version    = local.versions_locals.tf_module_avm-ptn-alz-connectivity-hub-and-spoke-vnet_version
  avm-ptn-alz-management_version                         = local.versions_locals.tf_module_avm-ptn-alz-management_version
  avm-ptn-alz-sub-vending_version                        = local.versions_locals.tf_module_avm-ptn-alz-sub-vending_version
  avm-ptn-monitoring-amba-alz_version                    = local.versions_locals.tf_module_avm-ptn-monitoring-amba-alz_version
  avm-ptn-network-private-link-private-dns-zones_version = local.versions_locals.tf_module_avm-ptn-network-private-link-private-dns-zones_version
  avm-utl-regions_version                                = local.versions_locals.tf_module_avm-utl-regions_version
  avm-res-storage-storageaccount_version                 = local.versions_locals.tf_module_avm-res-storage-storageaccount_version
  avm-res-network-natgateway_version                     = local.versions_locals.tf_module_avm-res-network-natgateway_version
  avm-utl-roledefinitions_version                        = local.versions_locals.tf_module_avm-utl-roledefinitions_version
}
