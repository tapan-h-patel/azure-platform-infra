module "resource_group" {
  source   = "../../../../modules/resource-group"
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

module "virtual_network" {
  source              = "../../../../modules/vnet"
  name                = var.virtual_network_name
  resource_group_name = module.resource_group.name
  location            = var.location
  tags                = var.tags
  dns_servers         = var.dns_servers
  address_space       = var.address_space
  subnets             = var.subnets
}
