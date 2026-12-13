module "resource_group" {
  source   = "../../../../modules/resource-group"
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

module "private_dns_zones" {
  source   = "../../../../modules/private-dns-zone"
  for_each = var.zones

  name                  = each.value.name
  resource_group_name   = module.resource_group.name
  tags                  = var.tags
  virtual_network_links = var.virtual_network_links
}
