locals {
  ecp_deployment_area             = "ecpa"
  ecp_deployment_unit             = "amba-monitoring"
  ecp_resource_name_random_length = 0

  # uses the alz library renderer (with different parameter set)
  azure_tf_module_folder = "az-alz-shared-library-render"
}
