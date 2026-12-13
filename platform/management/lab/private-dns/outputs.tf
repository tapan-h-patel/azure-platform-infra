output "resource_group_name" { value = module.resource_group.name }
output "zones" {
  description = "Zone names, IDs and VNet link IDs, keyed by zone purpose."
  value = {
    for key, zone in module.private_dns_zones : key => {
      id                       = zone.id
      name                     = zone.name
      virtual_network_link_ids = zone.virtual_network_link_ids
    }
  }
}
