############ Versions ############
locals {
  ecp_configuration_repo_version = "feature/troubleshoot-mock-on-apply" # "main" # "feature/xxxxx"
  ecp_azure_modules_repo_version = "dev"                                # "v0.5.1-alpha"

  tg_version_automation = "1.2.4"  # pin terragrunt version for pipelines (interactive execution will use the installed version)
  tf_version_automation = "1.17.3" # pin terraform version for pipelines (interactive execution will use the installed version)

  tf_required_version = ">= 1.15" # for versions.tf file generated

  tf_provider_azuread_version = "~> 3.10"
  # tf_provider_azurecaf_version    = "~> 1.2"

  tf_provider_azurecaf_version = "~> 2.0"

  tf_provider_azurerm_version_4   = "~> 4.81"
  tf_provider_azurerm_version_5   = "~> 5.16"
  tf_provider_azapi_version       = "~> 2.14"
  tf_provider_azuredevops_version = "~> 1.16"
  tf_provider_external_version    = "~> 2.4"
  tf_provider_http_version        = "~> 3.6"
  tf_provider_local_version       = "~> 2.9"
  tf_provider_random_version      = "~> 3.9"
  tf_provider_msgraph_version     = "~> 0.6"
  tf_provider_time_version        = "~> 0.14"
  # ALZ
  tf_provider_alz_version = "~> 0.22"

  # refresh to newer ALZ / SLZ / AMBA
  #     IMPORTANT !!!!!
  #     --> do NOT include this again in "alz_library_metadata.json" file found in the custom library
  #         enterprise-cloud-platform-lib. That would lead to including the library twice and potentially causing conflicts.
  #         The versions below are used to configure the ALZ terraform provider, hence define the base.
  tf_provider_alz_alz_lib_version  = "2026.11.0"
  tf_provider_alz_slz_lib_version  = "2026.11.0"
  tf_provider_alz_amba_lib_version = "2026.10.0"

  # Azure Verified Modules
  tf_provider_modtm_version = "~> 0.4"

  tf_module_avm-ptn-alz_version                                    = "0.24.0"
  tf_module_avm-ptn-alz-connectivity-virtual-wan_version           = "0.18.2"
  tf_module_avm-ptn-alz-connectivity-hub-and-spoke-vnet_version    = "0.18.4"
  tf_module_avm-ptn-alz-management_version                         = "0.10.0"
  tf_module_avm-ptn-network-private-link-private-dns-zones_version = "0.23.3"
  tf_module_avm-ptn-alz-sub-vending_version                        = "0.3.4"
  tf_module_avm-ptn-monitoring-amba-alz_version                    = "0.5.0"
  tf_module_avm-res-network-natgateway_version                     = "0.4.0"
  # tf_module_avm-res-network-virtualnetwork_version               = "0.23.0"
  # tf_module_avm-res-network-publicipaddress_version              = "0.2.1"
  tf_module_avm-res-storage-storageaccount_version = "0.11.0"
  tf_module_avm-utl-regions_version                = "0.15.0"
  tf_module_avm-utl-roledefinitions_version        = "0.4.0"
}
