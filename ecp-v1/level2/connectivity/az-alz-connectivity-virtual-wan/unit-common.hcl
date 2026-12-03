dependencies {
  paths = flatten(distinct(concat(
    get_env("ECP_TF_BACKEND_STORAGE_AZURE_L0", "") == "" || get_env("ECP_TF_BACKEND_STORAGE_AZURE_L1", "") == "" || get_env("ECP_TF_BACKEND_STORAGE_AZURE_L2", "") == "" ? [
      format("%s/../../../level0/bootstrap/az-launchpad-bootstrap-helper", replace(get_original_terragrunt_dir(), "\\", "/"))
    ] : [],
    [
    ]
  )))
}

dependency "l0-az-lp-backend" {
  config_path = format("%s/../../../level0/launchpad/az-launchpad-backend", replace(get_original_terragrunt_dir(), "\\", "/"))
  mock_outputs = {
    resource_group_launchpad = {
      id       = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/mock-rg-lp"
      name     = "mock-rg-lp"
      location = "westeurope"
    }
    resource_group_tf_backend = {
      id       = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/mock-rg-be"
      name     = "mock-rg-be"
      location = "westeurope"
    }
    virtual_networks = {
      l0-launchpad-main = {
        id                  = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/mock-rg/providers/Microsoft.Network/virtualNetworks/mock-vnet"
        name                = "mock-vnet"
        resource_group_name = "mock-rg"
        location            = "westeurope"
        address_space = [
          "192.0.2.0/24"
        ]
      }
    }
    virtual_network_subnets = {
      l0-launchpad-main-default = {
        id                   = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/mock-rg/providers/Microsoft.Network/virtualNetworks/mock-vnet/subnets/mock"
        name                 = "mock"
        resource_group_name  = "mock-rg"
        virtual_network_name = "mock-vnet"
        address_prefixes = [
          "192.0.2.0/24"
        ]
      }
    }
    storage_accounts = {
      l0 = {
        ecp_level           = "l0"
        subscription_id     = "00000000-0000-0000-0000-000000000000"
        resource_group_name = "mock-rg"
        id                  = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/mock-rg/providers/Microsoft.Storage/storageAccounts/mocksal0"
        name                = "mocksal0"
        location            = "westeurope"
        private_endpoint_blob = {
          fqdn               = "mocksal0.blob.core.windows.net"
          private_ip_address = "192.0.2.4"
          subnet_id          = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/mock-rg/providers/Microsoft.Network/virtualNetworks/mock-vnet/subnets/mock"
          subresource_names = [
            "blob",
          ]
        }
        tf_backend_container = "tfstate"
      }
      l1 = {
        ecp_level           = "l1"
        subscription_id     = "00000000-0000-0000-0000-000000000000"
        resource_group_name = "mock-rg"
        id                  = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/mock-rg/providers/Microsoft.Storage/storageAccounts/mocksal1"
        name                = "mocksal1"
        location            = "westeurope"
        private_endpoint_blob = {
          fqdn               = "mocksal1.blob.core.windows.net"
          private_ip_address = "192.0.2.5"
          subnet_id          = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/mock-rg/providers/Microsoft.Network/virtualNetworks/mock-vnet/subnets/mock"
          subresource_names = [
            "blob",
          ]
        }
        tf_backend_container = "tfstate"
      }
      l2 = {
        ecp_level           = "l2"
        subscription_id     = "00000000-0000-0000-0000-000000000000"
        resource_group_name = "mock-rg"
        id                  = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/mock-rg/providers/Microsoft.Storage/storageAccounts/mocksal2"
        name                = "mocksal2"
        location            = "westeurope"
        private_endpoint_blob = {
          fqdn               = "mocksal2.blob.core.windows.net"
          private_ip_address = "192.0.2.6"
          subnet_id          = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/mock-rg/providers/Microsoft.Network/virtualNetworks/mock-vnet/subnets/mock"
          subresource_names = [
            "blob",
          ]
        }
        tf_backend_container = "tfstate"
      }
      l3 = {
        ecp_level           = "l3"
        subscription_id     = "00000000-0000-0000-0000-000000000000"
        resource_group_name = "mock-rg"
        id                  = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/mock-rg/providers/Microsoft.Storage/storageAccounts/mocksal3"
        name                = "mocksal3"
        location            = "westeurope"
        private_endpoint_blob = {
          fqdn               = "mocksal3.blob.core.windows.net"
          private_ip_address = "192.0.2.7"
          subnet_id          = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/mock-rg/providers/Microsoft.Network/virtualNetworks/mock-vnet/subnets/mock"
          subresource_names = [
            "blob",
          ]
        }
        tf_backend_container = "tfstate"
      }
    }
    ecp_environment_name                           = "mock"
    ecp_azure_devops_automation_repository_name    = "mock-repo-automation"
    ecp_azure_devops_configuration_repository_name = "mock-repo-configuration"
    ecp_configuration_repo_deployment_root_path    = "mock/deployment/root/path"
    azuredevops_organization_name                  = "mock"
    ecp_automation_terragrunt_version              = "0.0.0"
    ecp_automation_terraform_version               = "0.0.0"
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
  mock_outputs_merge_strategy_with_state  = "deep_map_only"
}

dependency "l2-con-az-con-mgmt" {
  config_path = format("%s/../az-connectivity-management", replace(get_original_terragrunt_dir(), "\\", "/"))
  mock_outputs = {
    virtual_networks = {
      main_l2-connectivity-management-vnet = {
        id                  = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/mock-rg/providers/Microsoft.Network/virtualNetworks/mock-vnet"
        name                = "mock-vnet"
        resource_group_name = "mock-rg"
        location            = "westeurope"
        address_space = [
          "192.0.2.0/24"
        ]
      }
    }
    virtual_network_subnets = {
      main-l2-connectivity-management-default = {
        id                   = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/mock-rg/providers/Microsoft.Network/virtualNetworks/mock-vnet/subnets/mock"
        name                 = "mock"
        resource_group_name  = "mock-rg"
        virtual_network_name = "mock-vnet"
        address_prefixes = [
          "192.0.2.0/24"
        ]
      }
    }
    key_vault = {
      id                  = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/mock-rg/providers/Microsoft.KeyVault/vaults/mock-kv"
      name                = "mock-kv"
      resource_group_name = "mock-rg"
      location            = "westeurope"
    }
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
  mock_outputs_merge_strategy_with_state  = "deep_map_only"
}

dependency "l2-con-az-con-bastion" {
  config_path = format("%s/../az-connectivity-bastion", replace(get_original_terragrunt_dir(), "\\", "/"))
  mock_outputs = {
    virtual_networks = {
      main = {
        id                  = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/mock-rg/providers/Microsoft.Network/virtualNetworks/mock-vnet"
        name                = "mock-vnet"
        resource_group_name = "mock-rg"
        location            = "westeurope"
        address_space = [
          "192.0.2.0/24"
        ]
      }
    }
    virtual_network_subnets = {
      main = {
        id                   = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/mock-rg/providers/Microsoft.Network/virtualNetworks/mock-vnet/subnets/mock"
        name                 = "mock"
        resource_group_name  = "mock-rg"
        virtual_network_name = "mock-vnet"
        address_prefixes = [
          "192.0.2.0/24"
        ]
      }
    }
    bastion_hosts = {
      main = {
        id                  = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/mock-rg/providers/Microsoft.Network/bastionHosts/mock-bastion"
        name                = "mock-bastion"
        resource_group_name = "mock-rg"
        location            = "westeurope"
      }
    }
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
  mock_outputs_merge_strategy_with_state  = "deep_map_only"
}

locals {
  library_path_shared = format("%s/lib/ecp-lib", replace(get_repo_root(), "\\", "/"))
  library_path_unit   = "${replace(get_terragrunt_dir(), "\\", "/")}/lib"

  ################# virtual network artefacts #################
  # exclude the ones named in the *.exclude.json
  library_virtualNetworks_path_shared    = "${local.library_path_shared}/platform/ecp-artefacts/ms-azure/network/virtualNetworks"
  library_virtualNetworks_path_unit      = "${local.library_path_unit}/virtualNetworks"
  library_virtualNetworks_filter         = "*.virtualNetwork.json"
  library_virtualNetworks_exclude_filter = "*.virtualNetwork.exclude.json"

  # load JSON artefact files and bring them into hcl map of objects as input to the terraform module
  virtualNetwork_definition_shared = try({
    # for fileName in fileset(local.library_virtualNetworks_path_shared, local.library_virtualNetworks_filter) : jsondecode(file(format("%s/%s", local.library_virtualNetworks_path_shared, fileName))).artefactName => jsondecode(file(format("%s/%s", local.library_virtualNetworks_path_shared, fileName)))
    for fileName in fileset(local.library_virtualNetworks_path_shared, local.library_virtualNetworks_filter) : jsondecode(file(format("%s/%s", local.library_virtualNetworks_path_shared, fileName))).artefactName => {
      filePath = format("%s/%s", local.library_virtualNetworks_path_shared, fileName)
      artefact = jsondecode(file(format("%s/%s", local.library_virtualNetworks_path_shared, fileName)))
    }
  }, {})
  virtualNetwork_definition_unit = try({
    # for fileName in fileset(local.library_virtualNetworks_path_unit, local.library_virtualNetworks_filter) : jsondecode(file(format("%s/%s", local.library_virtualNetworks_path_unit, fileName))).artefactName => jsondecode(file(format("%s/%s", local.library_virtualNetworks_path_unit, fileName)))
    for fileName in fileset(local.library_virtualNetworks_path_unit, local.library_virtualNetworks_filter) : jsondecode(file(format("%s/%s", local.library_virtualNetworks_path_unit, fileName))).artefactName => {
      filePath = format("%s/%s", local.library_virtualNetworks_path_unit, fileName)
      artefact = jsondecode(file(format("%s/%s", local.library_virtualNetworks_path_unit, fileName)))
    }
  }, {})
  virtualNetwork_definition_exclude_unit = try({
    for fileName in fileset(local.library_virtualNetworks_path_unit, local.library_virtualNetworks_exclude_filter) : jsondecode(file(format("%s/%s", local.library_virtualNetworks_path_unit, fileName))).artefactName => jsondecode(file(format("%s/%s", local.library_virtualNetworks_path_unit, fileName)))
  }, {})
  virtualNetwork_definition_merged = merge(
    {
      for key, val in local.virtualNetwork_definition_shared : key => val
      if(contains(keys(local.virtualNetwork_definition_exclude_unit), key) == false)
    },
    local.virtualNetwork_definition_unit
  )

  ################# virtual WAN #################
  # exclude the ones named in the *.exclude.json
  library_virtualwan_path_shared    = "${local.library_path_shared}/platform/ecp-artefacts/ms-azure/network/virtualWans"
  library_virtualwan_path_unit      = "${local.library_path_unit}/virtualWans"
  library_virtualwan_filter         = "*.virtualWan.json"
  library_virtualwan_exclude_filter = "*.virtualWan.exclude.json"

  # read JSON artefact files and bring them into a map of
  # - artefactName
  #    - filePath
  virtualWan_definition_shared = try({
    for fileName in fileset(local.library_virtualwan_path_shared, local.library_virtualwan_filter) : jsondecode(file(format("%s/%s", local.library_virtualwan_path_shared, fileName))).artefactName => {
      filePath = format("%s/%s", local.library_virtualwan_path_shared, fileName)
      artefact = jsondecode(file(format("%s/%s", local.library_virtualwan_path_shared, fileName)))
    }
  }, {})
  virtualWan_definition_unit = try({
    for fileName in fileset(local.library_virtualwan_path_unit, local.library_virtualwan_filter) : jsondecode(file(format("%s/%s", local.library_virtualwan_path_unit, fileName))).artefactName => {
      filePath = format("%s/%s", local.library_virtualwan_path_unit, fileName)
      artefact = jsondecode(file(format("%s/%s", local.library_virtualwan_path_unit, fileName)))
    }
  }, {})
  virtualWan_definition_exclude_unit = try({
    for fileName in fileset(local.library_virtualwan_path_unit, local.library_virtualwan_exclude_filter) : jsondecode(file(format("%s/%s", local.library_virtualwan_path_unit, fileName))).artefactName => {
      filePath = format("%s/%s", local.library_virtualwan_path_unit, fileName)
    }
  }, {})
  virtualWan_definition_merged = merge(
    {
      for key, val in local.virtualWan_definition_shared : key => val
      if(contains(keys(local.virtualWan_definition_exclude_unit), key) == false)
    },
    local.virtualWan_definition_unit
  )

  ################# virtual WAN hub #################
  # exclude the ones named in the *.exclude.json
  library_virtualhub_path_shared    = "${local.library_path_shared}/platform/ecp-artefacts/ms-azure/network/virtualHubs"
  library_virtualhub_path_unit      = "${local.library_path_unit}/virtualHubs"
  library_virtualhub_filter         = "*.virtualHub.json"
  library_virtualhub_exclude_filter = "*.virtualHub.exclude.json"

  # read JSON artefact files and bring them into a map of
  # - artefactName
  #    - filePath
  virtualHub_definition_shared = try({
    for fileName in fileset(local.library_virtualhub_path_shared, local.library_virtualhub_filter) : jsondecode(file(format("%s/%s", local.library_virtualhub_path_shared, fileName))).artefactName => {
      filePath = format("%s/%s", local.library_virtualhub_path_shared, fileName)
      artefact = jsondecode(file(format("%s/%s", local.library_virtualhub_path_shared, fileName)))
    }
  }, {})
  virtualHub_definition_unit = try({
    for fileName in fileset(local.library_virtualhub_path_unit, local.library_virtualhub_filter) : jsondecode(file(format("%s/%s", local.library_virtualhub_path_unit, fileName))).artefactName => {
      filePath = format("%s/%s", local.library_virtualhub_path_unit, fileName)
      artefact = jsondecode(file(format("%s/%s", local.library_virtualhub_path_unit, fileName)))
    }
  }, {})
  virtualHub_definition_exclude_unit = try({
    for fileName in fileset(local.library_virtualhub_path_unit, local.library_virtualhub_exclude_filter) : jsondecode(file(format("%s/%s", local.library_virtualhub_path_unit, fileName))).artefactName => {
      filePath = format("%s/%s", local.library_virtualhub_path_unit, fileName)
    }
  }, {})
  virtualHub_definition_merged = merge(
    {
      for key, val in local.virtualHub_definition_shared : key => val
      if(contains(keys(local.virtualHub_definition_exclude_unit), key) == false)
    },
    local.virtualHub_definition_unit
  )

  ################# virtual vpn Gateway #################
  # exclude the ones named in the *.exclude.json
  library_vpngateway_path_shared    = "${local.library_path_shared}/platform/ecp-artefacts/ms-azure/network/vpnGateways"
  library_vpngateway_path_unit      = "${local.library_path_unit}/vpnGateways"
  library_vpngateway_filter         = "*.vpnGateway.json"
  library_vpngateway_exclude_filter = "*.vpnGateway.exclude.json"

  # read JSON artefact files and bring them into a map of
  # - artefactName
  #    - filePath
  vpnGateway_definition_shared = try({
    for fileName in fileset(local.library_vpngateway_path_shared, local.library_vpngateway_filter) : jsondecode(file(format("%s/%s", local.library_vpngateway_path_shared, fileName))).artefactName => {
      filePath = format("%s/%s", local.library_vpngateway_path_shared, fileName)
      artefact = jsondecode(file(format("%s/%s", local.library_vpngateway_path_shared, fileName)))
    }
  }, {})
  vpnGateway_definition_unit = try({
    for fileName in fileset(local.library_vpngateway_path_unit, local.library_vpngateway_filter) : jsondecode(file(format("%s/%s", local.library_vpngateway_path_unit, fileName))).artefactName => {
      filePath = format("%s/%s", local.library_vpngateway_path_unit, fileName)
      artefact = jsondecode(file(format("%s/%s", local.library_vpngateway_path_unit, fileName)))
    }
  }, {})
  vpnGateway_definition_exclude_unit = try({
    for fileName in fileset(local.library_vpngateway_path_unit, local.library_vpngateway_exclude_filter) : jsondecode(file(format("%s/%s", local.library_vpngateway_path_unit, fileName))).artefactName => {
      filePath = format("%s/%s", local.library_vpngateway_path_unit, fileName)
    }
  }, {})
  vpnGateway_definition_merged = merge(
    {
      for key, val in local.vpnGateway_definition_shared : key => val
      if(contains(keys(local.vpnGateway_definition_exclude_unit), key) == false)
    },
    local.vpnGateway_definition_unit
  )

  ################# virtual vpn Remote Sites #################
  # exclude the ones named in the *.exclude.json
  library_vpnsite_path_shared    = "${local.library_path_shared}/platform/ecp-artefacts/ms-azure/network/vpnSites"
  library_vpnsite_path_unit      = "${local.library_path_unit}/vpnSites"
  library_vpnsite_filter         = "*.vpnSite.json"
  library_vpnsite_exclude_filter = "*.vpnSite.exclude.json"

  # read JSON artefact files and bring them into a map of
  # - artefactName
  #    - filePath
  vpnSite_definition_shared = try({
    for fileName in fileset(local.library_vpnsite_path_shared, local.library_vpnsite_filter) : jsondecode(file(format("%s/%s", local.library_vpnsite_path_shared, fileName))).artefactName => {
      filePath = format("%s/%s", local.library_vpnsite_path_shared, fileName)
      artefact = jsondecode(file(format("%s/%s", local.library_vpnsite_path_shared, fileName)))
    }
  }, {})
  vpnSite_definition_unit = try({
    for fileName in fileset(local.library_vpnsite_path_unit, local.library_vpnsite_filter) : jsondecode(file(format("%s/%s", local.library_vpnsite_path_unit, fileName))).artefactName => {
      filePath = format("%s/%s", local.library_vpnsite_path_unit, fileName)
      artefact = jsondecode(file(format("%s/%s", local.library_vpnsite_path_unit, fileName)))
    }
  }, {})
  vpnSite_definition_exclude_unit = try({
    for fileName in fileset(local.library_vpnsite_path_unit, local.library_vpnsite_exclude_filter) : jsondecode(file(format("%s/%s", local.library_vpnsite_path_unit, fileName))).artefactName => {
      filePath = format("%s/%s", local.library_vpnsite_path_unit, fileName)
    }
  }, {})
  vpnSite_definition_merged = merge(
    {
      for key, val in local.vpnSite_definition_shared : key => val
      if(contains(keys(local.vpnSite_definition_exclude_unit), key) == false)
    },
    local.vpnSite_definition_unit
  )

  ################# vpn connections #################
  # exclude the ones named in the *.exclude.json
  library_vpnconnection_path_shared    = "${local.library_path_shared}/platform/ecp-artefacts/ms-azure/network/vpnConnections"
  library_vpnconnection_path_unit      = "${local.library_path_unit}/vpnConnections"
  library_vpnconnection_filter         = "*.vpnConnection.json"
  library_vpnconnection_exclude_filter = "*.vpnConnection.exclude.json"

  # read JSON artefact files and bring them into a map of
  # - artefactName
  #    - filePath
  vpnConnection_definition_shared = try({
    for fileName in fileset(local.library_vpnconnection_path_shared, local.library_vpnconnection_filter) : jsondecode(file(format("%s/%s", local.library_vpnconnection_path_shared, fileName))).artefactName => {
      filePath = format("%s/%s", local.library_vpnconnection_path_shared, fileName)
      artefact = jsondecode(file(format("%s/%s", local.library_vpnconnection_path_shared, fileName)))
    }
  }, {})
  vpnConnection_definition_unit = try({
    for fileName in fileset(local.library_vpnconnection_path_unit, local.library_vpnconnection_filter) : jsondecode(file(format("%s/%s", local.library_vpnconnection_path_unit, fileName))).artefactName => {
      filePath = format("%s/%s", local.library_vpnconnection_path_unit, fileName)
      artefact = jsondecode(file(format("%s/%s", local.library_vpnconnection_path_unit, fileName)))
    }
  }, {})
  vpnConnection_definition_exclude_unit = try({
    for fileName in fileset(local.library_vpnconnection_path_unit, local.library_vpnconnection_exclude_filter) : jsondecode(file(format("%s/%s", local.library_vpnconnection_path_unit, fileName))).artefactName => {
      filePath = format("%s/%s", local.library_vpnconnection_path_unit, fileName)
    }
  }, {})
  vpnConnection_definition_merged = merge(
    {
      for key, val in local.vpnConnection_definition_shared : key => val
      if(contains(keys(local.vpnConnection_definition_exclude_unit), key) == false)
    },
    local.vpnConnection_definition_unit
  )


  ################# firewalls #################
  # exclude the ones named in the *.exclude.json
  library_firewall_path_shared    = "${local.library_path_shared}/platform/ecp-artefacts/ms-azure/network/azureFirewalls"
  library_firewall_path_unit      = "${local.library_path_unit}/azureFirewalls"
  library_firewall_filter         = "*.azureFirewall.json"
  library_firewall_exclude_filter = "*.azureFirewall.exclude.json"

  # read JSON artefact files and bring them into a map of
  # - artefactName
  #    - filePath
  firewall_definition_shared = try({
    for fileName in fileset(local.library_firewall_path_shared, local.library_firewall_filter) : jsondecode(file(format("%s/%s", local.library_firewall_path_shared, fileName))).artefactName => {
      filePath = format("%s/%s", local.library_firewall_path_shared, fileName)
      artefact = jsondecode(file(format("%s/%s", local.library_firewall_path_shared, fileName)))
    }
  }, {})
  firewall_definition_unit = try({
    for fileName in fileset(local.library_firewall_path_unit, local.library_firewall_filter) : jsondecode(file(format("%s/%s", local.library_firewall_path_unit, fileName))).artefactName => {
      filePath = format("%s/%s", local.library_firewall_path_unit, fileName)
      artefact = jsondecode(file(format("%s/%s", local.library_firewall_path_unit, fileName)))
    }
  }, {})
  firewall_definition_exclude_unit = try({
    for fileName in fileset(local.library_firewall_path_unit, local.library_firewall_exclude_filter) : jsondecode(file(format("%s/%s", local.library_firewall_path_unit, fileName))).artefactName => {
      filePath = format("%s/%s", local.library_firewall_path_unit, fileName)
    }
  }, {})
  firewall_definition_merged = merge(
    {
      for key, val in local.firewall_definition_shared : key => val
      if(contains(keys(local.firewall_definition_exclude_unit), key) == false)
    },
    local.firewall_definition_unit
  )

  ################# firewall-policies #################
  # exclude the ones named in the *.exclude.json
  library_firewall_policy_path_shared    = "${local.library_path_shared}/platform/ecp-artefacts/ms-azure/network/firewallPolicies"
  library_firewall_policy_path_unit      = "${local.library_path_unit}/firewallPolicies"
  library_firewall_policy_filter         = "*.firewallPolicy.json"
  library_firewall_policy_exclude_filter = "*.firewallPolicy.exclude.json"

  # read JSON artefact files and bring them into a map of
  # - artefactName
  #    - filePath
  firewall_policy_definition_shared = try({
    for fileName in fileset(local.library_firewall_policy_path_shared, local.library_firewall_policy_filter) : jsondecode(file(format("%s/%s", local.library_firewall_policy_path_shared, fileName))).artefactName => {
      filePath = format("%s/%s", local.library_firewall_policy_path_shared, fileName)
      artefact = jsondecode(file(format("%s/%s", local.library_firewall_policy_path_shared, fileName)))
    }
  }, {})
  firewall_policy_definition_unit = try({
    for fileName in fileset(local.library_firewall_policy_path_unit, local.library_firewall_policy_filter) : jsondecode(file(format("%s/%s", local.library_firewall_policy_path_unit, fileName))).artefactName => {
      filePath = format("%s/%s", local.library_firewall_policy_path_unit, fileName)
      artefact = jsondecode(file(format("%s/%s", local.library_firewall_policy_path_unit, fileName)))
    }
  }, {})
  firewall_policy_definition_exclude_unit = try({
    for fileName in fileset(local.library_firewall_policy_path_unit, local.library_firewall_policy_exclude_filter) : jsondecode(file(format("%s/%s", local.library_firewall_policy_path_unit, fileName))).artefactName => {
      filePath = format("%s/%s", local.library_firewall_policy_path_unit, fileName)
    }
  }, {})
  firewall_policy_definition_merged = merge(
    {
      for key, val in local.firewall_policy_definition_shared : key => val
      if(contains(keys(local.firewall_policy_definition_exclude_unit), key) == false)
    },
    local.firewall_policy_definition_unit
  )

  ################# terragrunt specifics #################
  TG_DOWNLOAD_DIR = replace(coalesce(
    try(get_env("TG_DOWNLOAD_DIR"), null),
    try(get_env("TMPDIR"), null),
    try(trimspace(run_cmd("--terragrunt-quiet", "pwsh", "-NoLogo", "-NoProfile", "-NonInteractive", "-Command", "[System.IO.Path]::GetTempPath()")), null),
    "/tmp"
  ), "\\", "/")

  # see if backend variables are set
  backend_config_present = alltrue([
    get_env("ECP_TG_BACKEND_LEVEL2_SUBSCRIPTION_ID", "") != "",
    get_env("ECP_TG_BACKEND_LEVEL2_RESOURCE_GROUP_NAME", "") != "",
    get_env("ECP_TG_BACKEND_LEVEL2_NAME", "") != "",
    get_env("ECP_TG_BACKEND_LEVEL2_CONTAINER", "") != ""
  ])

  ################# bootstrap-helper unit output (fallback) #################
  bootstrap_helper_folder = "${local.TG_DOWNLOAD_DIR}/${uuidv5("dns", "az-launchpad-bootstrap-helper")}"
  bootstrap_helper_output = jsondecode(
    try(file("${local.bootstrap_helper_folder}/terraform_output.json"), "{}")
  )

  bootstrap_backend_type         = "azurerm"
  bootstrap_backend_type_changed = false

  backend_config = local.backend_config_present ? {
    subscription_id      = get_env("ECP_TG_BACKEND_LEVEL2_SUBSCRIPTION_ID")
    resource_group_name  = get_env("ECP_TG_BACKEND_LEVEL2_RESOURCE_GROUP_NAME")
    storage_account_name = get_env("ECP_TG_BACKEND_LEVEL2_NAME")
    container_name       = get_env("ECP_TG_BACKEND_LEVEL2_CONTAINER")
    use_azuread_auth     = true
    key                  = "${basename(path_relative_to_include())}.tfstate"
    } : {
    subscription_id      = local.bootstrap_helper_output.backend_storage_accounts["l2"].subscription_id
    resource_group_name  = local.bootstrap_helper_output.backend_storage_accounts["l2"].resource_group_name
    storage_account_name = local.bootstrap_helper_output.backend_storage_accounts["l2"].name
    container_name       = local.bootstrap_helper_output.backend_storage_accounts["l2"].tf_backend_container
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
  azure_tags = local.unit_common_azure_tags

  ecp_hub_locations = {}

  # load merged vnet artefact objects
  virtual_network_artefacts = local.virtualNetwork_definition_merged

  # load merged virtual wan artefact objects
  virtual_wan_artefacts = local.virtualWan_definition_merged

  # load merged virtual hub artefact objects
  virtual_hub_artefacts = local.virtualHub_definition_merged

  # load merged vpnGateway artefact objects
  vpn_gateway_artefacts = local.vpnGateway_definition_merged

  # load merged expressRoute gateway artefact objects
  # express_route_gateway_artefacts = local.erGateway_definition_merged

  # load merged vpnSite artefact objects
  vpn_site_artefacts = local.vpnSite_definition_merged

  # load merged vpnConnection artefact objects
  vpn_connection_artefacts = local.vpnConnection_definition_merged

  # load merged azureFirewall artefact objects
  firewall_artefacts = local.firewall_definition_merged

  # load merged azureFirewall artefact objects
  firewall_policy_artefacts = local.firewall_policy_definition_merged

  # which artefacts are active in this unit
  ecp_archetype_definitions = {
    name = "ecpa-vwan"
    virtual_wan = [
      "l2-connectivity-vwan-basic-sku"
    ]
    virtual_hub = [
      "l2-connectivity-default-vwan-hub"
    ]
    vpn_gateway     = []
    vpn_site        = []
    vpn_connection  = []
    er_gateway      = []
    er_connection   = []
    firewall        = []
    firewall_policy = []
  }

  # direct inputs to AVM ALZ vWAN module (merged with artefacts)
  virtual_wan_hubs = {
    # required pre-defined vnet links to upstream vnets
    #     - launchpad
    #     - connectivity management
    "l2-connectivity-default-vwan-hub" = {
      virtual_network_connections = {
        ecpa-launchpad = {
          remote_virtual_network_id = dependency.l0-az-lp-backend.outputs.virtual_networks["l0-launchpad-main"].id
          # module will take care of activating "internet_security" (default internet route) if
          #    Azure Firewall with Routing Intent is configured
          # internet_security_enabled = false
          # only connect at main location
          connect_to_main_location = true
        }
        ecpa-connectivity = {
          remote_virtual_network_id = dependency.l2-con-az-con-mgmt.outputs.virtual_networks["main_l2-connectivity-management-vnet"].id
          # module will take care of activating "internet_security" (default internet route) if
          #    Azure Firewall with Routing Intent is configured
          # internet_security_enabled = false
          # only connect at main location
          connect_to_main_location = true
        }
        ecpa-connectivity-bastion = {
          remote_virtual_network_id = dependency.l2-con-az-con-bastion.outputs.virtual_networks["main"].id
          # module will take care of activating "internet_security" (default internet route) if
          #    Azure Firewall with Routing Intent is configured
          # internet_security_enabled = false
          # only connect at main location
          connect_to_main_location = true
        }
      }

      virtual_network_gateways = {}
      vpn_sites                = {}
      vpn_site_connections     = {}
      firewall                 = {}
      firewall_policy          = {}
    }
  }

  # key vault for PSK secrets
  key_vault_id = dependency.l2-con-az-con-mgmt.outputs.key_vault.id

}
