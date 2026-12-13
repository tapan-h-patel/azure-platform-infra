data "azuread_group" "key_vault_admins" {
  display_name     = var.admin_group_name
  security_enabled = true
}

module "resource_group" {
  source   = "../../../../modules/resource-group"
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

module "key_vault" {
  source                     = "../../../../modules/key-vault"
  name                       = var.name
  resource_group_name        = module.resource_group.name
  location                   = module.resource_group.location
  tenant_id                  = var.tenant_id
  sku_name                   = var.sku_name
  rbac_authorization_enabled = var.rbac_authorization_enabled
  role_assignments = {
    platform_admins = {
      principal_id         = data.azuread_group.key_vault_admins.object_id
      principal_type       = var.admin_group_principal_type
      role_definition_name = var.admin_role_definition_name
    }
  }
  public_network_access_enabled      = var.public_network_access_enabled
  purge_protection_enabled           = var.purge_protection_enabled
  soft_delete_retention_days         = var.soft_delete_retention_days
  tags                               = var.tags
  private_endpoint_enabled           = var.private_endpoint_enabled
  private_endpoint_name              = var.private_endpoint_name
  private_endpoint_subnet_id         = var.private_endpoint_subnet_id
  private_service_connection_name    = var.private_service_connection_name
  private_connection_is_manual       = var.private_connection_is_manual
  private_endpoint_subresource_names = var.private_endpoint_subresource_names
  private_dns_zone_group_enabled     = var.private_dns_zone_group_enabled
  private_dns_zone_group_name        = var.private_dns_zone_group_name
  private_dns_zone_id                = var.private_dns_zone_id
}
