resource "azurerm_key_vault" "key_vault" {
  name                          = var.name
  location                      = var.location
  resource_group_name           = var.resource_group_name
  tenant_id                     = var.tenant_id
  sku_name                      = var.sku_name
  rbac_authorization_enabled    = var.rbac_authorization_enabled
  public_network_access_enabled = var.public_network_access_enabled
  purge_protection_enabled      = var.purge_protection_enabled
  soft_delete_retention_days    = var.soft_delete_retention_days
  tags                          = var.tags

  lifecycle {
    precondition {
      condition     = var.rbac_authorization_enabled || length(var.role_assignments) == 0
      error_message = "Vault data-plane role assignments require RBAC authorization."
    }
    precondition {
      condition     = var.public_network_access_enabled || var.private_endpoint_enabled
      error_message = "Enable a private endpoint when public network access is disabled."
    }
    precondition {
      condition     = !var.private_endpoint_enabled || (try(length(trimspace(var.private_endpoint_subnet_id)) > 0, false) && try(length(trimspace(var.private_endpoint_name)) > 0, false) && try(length(trimspace(var.private_service_connection_name)) > 0, false))
      error_message = "An enabled private endpoint requires its name, service connection name and subnet ID."
    }
    precondition {
      condition     = !var.private_dns_zone_group_enabled || (var.private_endpoint_enabled && try(length(trimspace(var.private_dns_zone_id)) > 0, false) && try(length(trimspace(var.private_dns_zone_group_name)) > 0, false))
      error_message = "A DNS zone group requires an enabled private endpoint, zone ID and zone group name."
    }
  }
}

resource "azurerm_role_assignment" "key_vault_access" {
  for_each             = var.role_assignments
  scope                = azurerm_key_vault.key_vault.id
  principal_id         = each.value.principal_id
  principal_type       = each.value.principal_type
  role_definition_name = each.value.role_definition_name
}

resource "azurerm_private_endpoint" "key_vault" {
  count               = var.private_endpoint_enabled ? 1 : 0
  name                = var.private_endpoint_name
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.private_endpoint_subnet_id
  tags                = var.tags

  private_service_connection {
    name                           = var.private_service_connection_name
    private_connection_resource_id = azurerm_key_vault.key_vault.id
    is_manual_connection           = var.private_connection_is_manual
    subresource_names              = var.private_endpoint_subresource_names
  }

  dynamic "private_dns_zone_group" {
    for_each = var.private_dns_zone_group_enabled ? [1] : []
    content {
      name                 = var.private_dns_zone_group_name
      private_dns_zone_ids = [var.private_dns_zone_id]
    }
  }
}
