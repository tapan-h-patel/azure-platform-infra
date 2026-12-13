data "azuread_group" "aks_administrators" {
  display_name     = var.admin_group_name
  security_enabled = true
}

data "azurerm_subnet" "aks_nodes" {
  provider             = azurerm.network
  name                 = var.node_subnet_name
  virtual_network_name = var.virtual_network_name
  resource_group_name  = var.network_resource_group_name
}

data "azurerm_private_dns_zone" "aks_api" {
  provider            = azurerm.dns
  count               = var.private_cluster_enabled ? 1 : 0
  name                = var.aks_private_dns_zone_name
  resource_group_name = var.dns_resource_group_name
}

module "aks" {
  source = "../../../../modules/aks"

  subnet_role_definition_name              = var.subnet_role_definition_name
  private_dns_role_definition_name         = var.private_dns_role_definition_name
  identity_principal_type                  = var.identity_principal_type
  private_cluster_enabled                  = var.private_cluster_enabled
  private_cluster_public_fqdn_enabled      = var.private_cluster_public_fqdn_enabled
  local_account_disabled                   = var.local_account_disabled
  role_based_access_control_enabled        = var.role_based_access_control_enabled
  oidc_issuer_enabled                      = var.oidc_issuer_enabled
  workload_identity_enabled                = var.workload_identity_enabled
  identity_type                            = var.identity_type
  system_pool_auto_scaling_enabled         = var.system_pool_auto_scaling_enabled
  system_pool_only_critical_addons_enabled = var.system_pool_only_critical_addons_enabled
  node_provisioning_mode                   = var.node_provisioning_mode
  azure_rbac_enabled                       = var.azure_rbac_enabled
  network_plugin                           = var.network_plugin
  network_plugin_mode                      = var.network_plugin_mode
  network_data_plane                       = var.network_data_plane
  network_policy                           = var.network_policy
  outbound_type                            = var.outbound_type
  service_mesh_mode                        = var.service_mesh_mode
  gateway_api_resource_type                = var.gateway_api_resource_type
  gateway_api_installation                 = var.gateway_api_installation
  azure_policy_enabled                     = var.azure_policy_enabled
  key_vault_secrets_provider_enabled       = var.key_vault_secrets_provider_enabled
  key_vault_secret_rotation_enabled        = var.key_vault_secret_rotation_enabled
  key_vault_secret_rotation_interval       = var.key_vault_secret_rotation_interval

  name                       = var.name
  resource_group_name        = var.resource_group_name
  location                   = var.location
  identity_name              = var.identity_name
  dns_prefix                 = var.dns_prefix
  kubernetes_version         = var.kubernetes_version
  node_subnet_id             = data.azurerm_subnet.aks_nodes.id
  private_dns_zone_id        = var.private_cluster_enabled ? data.azurerm_private_dns_zone.aks_api[0].id : null
  admin_group_object_id      = data.azuread_group.aks_administrators.object_id
  container_insights_enabled = var.container_insights_enabled
  log_analytics_workspace_id = var.log_analytics_workspace_id
  pod_cidr                   = var.pod_cidr
  service_cidr               = var.service_cidr
  dns_service_ip             = var.dns_service_ip
  system_pool_name           = var.system_pool_name
  system_pool_vm_size        = var.system_pool_vm_size
  system_pool_min_count      = var.system_pool_min_count
  system_pool_node_count     = var.system_pool_node_count
  system_pool_max_count      = var.system_pool_max_count
  system_pool_zones          = var.system_pool_zones
  system_pool_max_surge      = var.system_pool_max_surge
  istio_revisions            = var.istio_revisions
  tags                       = var.tags
}

module "argocd" {
  source = "../../../../modules/argocd"
  count  = var.argocd_enabled ? 1 : 0

  cluster_id                = module.aks.id
  cluster_oidc_issuer_url   = module.aks.oidc_issuer_url
  resource_group_name       = module.aks.resource_group_name
  tenant_id                 = var.tenant_id
  location                  = var.location
  tags                      = var.tags
  extension_name            = var.argocd_extension_name
  extension_type            = var.argocd_extension_type
  namespace                 = var.argocd_namespace
  app_registration_name     = var.argocd_app_registration_name
  workload_identity_name    = var.argocd_workload_identity_name
  federated_credential_name = var.argocd_federated_credential_name
  admin_group_object_id     = data.azuread_group.aks_administrators.object_id
  server_insecure           = var.argocd_server_insecure
  url                       = var.argocd_url
}
