output "id" {
  description = "Private DNS zone resource ID."
  value       = azurerm_private_dns_zone.private_dns_zone.id
}
output "name" {
  description = "Private DNS zone name."
  value       = azurerm_private_dns_zone.private_dns_zone.name
}
output "virtual_network_link_ids" {
  description = "VNet link IDs keyed by the caller's link keys."
  value       = { for key, link in azurerm_private_dns_zone_virtual_network_link.virtual_network_link : key => link.id }
}
