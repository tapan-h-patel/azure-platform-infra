variable "name" { type = string }
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "tenant_id" { type = string }
variable "sku_name" { type = string }
variable "rbac_authorization_enabled" { type = bool }
variable "role_assignments" {
  description = "Vault-scoped Azure RBAC assignments keyed by a stable caller-defined name."
  type = map(object({
    principal_id         = string
    principal_type       = string
    role_definition_name = string
  }))
  default = {}
}
variable "public_network_access_enabled" { type = bool }
variable "purge_protection_enabled" { type = bool }
variable "soft_delete_retention_days" { type = number }
variable "tags" { type = map(string) }
variable "private_endpoint_enabled" { type = bool }
variable "private_endpoint_name" {
  type     = string
  nullable = true
}
variable "private_endpoint_subnet_id" {
  type     = string
  nullable = true
}
variable "private_service_connection_name" {
  type     = string
  nullable = true
}
variable "private_connection_is_manual" { type = bool }
variable "private_endpoint_subresource_names" { type = list(string) }
variable "private_dns_zone_group_enabled" { type = bool }
variable "private_dns_zone_group_name" {
  type     = string
  nullable = true
}
variable "private_dns_zone_id" {
  type     = string
  nullable = true
}
