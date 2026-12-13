output "resource_group_name" { value = module.resource_group.name }
output "virtual_network_id" { value = module.virtual_network.id }
output "virtual_network_name" { value = module.virtual_network.name }
output "subnet_ids" { value = module.virtual_network.subnet_ids }
