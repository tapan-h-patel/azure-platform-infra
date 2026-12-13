module "resource_group" {
  source   = "../resource-group"
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_user_assigned_identity" "control_plane" {
  name                = var.identity_name
  resource_group_name = module.resource_group.name
  location            = module.resource_group.location
  tags                = var.tags
}

resource "azurerm_role_assignment" "subnet_network_contributor" {
  scope                = var.node_subnet_id
  role_definition_name = var.subnet_role_definition_name
  principal_id         = azurerm_user_assigned_identity.control_plane.principal_id
  principal_type       = var.identity_principal_type
}

resource "azurerm_role_assignment" "private_dns_zone_contributor" {
  count                = var.private_cluster_enabled && var.private_dns_zone_id != null ? 1 : 0
  scope                = var.private_dns_zone_id
  role_definition_name = var.private_dns_role_definition_name
  principal_id         = azurerm_user_assigned_identity.control_plane.principal_id
  principal_type       = var.identity_principal_type
}

resource "azurerm_kubernetes_cluster" "aks" {
  name                                = var.name
  location                            = module.resource_group.location
  resource_group_name                 = module.resource_group.name
  dns_prefix                          = var.dns_prefix
  kubernetes_version                  = var.kubernetes_version
  private_cluster_enabled             = var.private_cluster_enabled
  private_cluster_public_fqdn_enabled = var.private_cluster_enabled ? var.private_cluster_public_fqdn_enabled : false
  private_dns_zone_id                 = var.private_cluster_enabled ? var.private_dns_zone_id : null
  local_account_disabled              = var.local_account_disabled
  role_based_access_control_enabled   = var.role_based_access_control_enabled
  oidc_issuer_enabled                 = var.oidc_issuer_enabled
  workload_identity_enabled           = var.workload_identity_enabled
  azure_policy_enabled                = var.azure_policy_enabled
  tags                                = var.tags

  lifecycle {
    precondition {
      condition     = !var.container_insights_enabled || try(length(trimspace(var.log_analytics_workspace_id)) > 0, false)
      error_message = "Provide a Log Analytics workspace ID when Container Insights is enabled."
    }
    precondition {
      condition = !var.private_cluster_enabled || try(
        can(regex("(?i)^/subscriptions/[0-9a-f-]{36}/resourceGroups/[^/]+/providers/Microsoft\\.Network/privateDnsZones/[^/]+$", var.private_dns_zone_id)),
        false
      )
      error_message = "A private cluster requires the resource ID of an existing central private DNS zone."
    }
  }

  identity {
    type         = var.identity_type
    identity_ids = [azurerm_user_assigned_identity.control_plane.id]
  }
  default_node_pool {
    name                         = var.system_pool_name
    vm_size                      = var.system_pool_vm_size
    vnet_subnet_id               = var.node_subnet_id
    auto_scaling_enabled         = var.system_pool_auto_scaling_enabled
    min_count                    = var.system_pool_auto_scaling_enabled ? var.system_pool_min_count : null
    max_count                    = var.system_pool_auto_scaling_enabled ? var.system_pool_max_count : null
    node_count                   = var.system_pool_auto_scaling_enabled ? null : var.system_pool_node_count
    zones                        = var.system_pool_zones
    only_critical_addons_enabled = var.system_pool_only_critical_addons_enabled
    upgrade_settings {
      max_surge = var.system_pool_max_surge
    }
  }
  node_provisioning_profile {
    mode = var.node_provisioning_mode
  }
  azure_active_directory_role_based_access_control {
    azure_rbac_enabled     = var.azure_rbac_enabled
    admin_group_object_ids = [var.admin_group_object_id]
  }
  network_profile {
    network_plugin      = var.network_plugin
    network_plugin_mode = var.network_plugin_mode
    network_data_plane  = var.network_data_plane
    network_policy      = var.network_policy
    outbound_type       = var.outbound_type
    pod_cidr            = var.pod_cidr
    service_cidr        = var.service_cidr
    dns_service_ip      = var.dns_service_ip
  }
  service_mesh_profile {
    mode      = var.service_mesh_mode
    revisions = var.istio_revisions
  }
  dynamic "key_vault_secrets_provider" {
    for_each = var.key_vault_secrets_provider_enabled ? [1] : []
    content {
      secret_rotation_enabled  = var.key_vault_secret_rotation_enabled
      secret_rotation_interval = var.key_vault_secret_rotation_enabled ? var.key_vault_secret_rotation_interval : null
    }
  }
  dynamic "oms_agent" {
    for_each = var.container_insights_enabled ? [1] : []
    content {
      log_analytics_workspace_id = var.log_analytics_workspace_id
    }
  }

  depends_on = [
    azurerm_role_assignment.subnet_network_contributor,
    azurerm_role_assignment.private_dns_zone_contributor,
  ]
}

# AzureRM 5.14 does not expose the AKS managed Gateway API installation.
resource "azapi_update_resource" "gateway_api" {
  type        = var.gateway_api_resource_type
  resource_id = azurerm_kubernetes_cluster.aks.id
  body = {
    properties = {
      ingressProfile = {
        gatewayAPI = { installation = var.gateway_api_installation }
      }
    }
  }
}
