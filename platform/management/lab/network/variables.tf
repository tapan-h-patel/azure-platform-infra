variable "tenant_id" { type = string }
variable "deployment_subscription_id" { type = string }
variable "resource_group_name" { type = string }
variable "virtual_network_name" { type = string }
variable "location" { type = string }
variable "tags" { type = map(string) }
variable "dns_servers" { type = list(string) }
variable "address_space" { type = list(string) }
variable "subnets" {
  type = map(object({
    name                              = string
    address_prefixes                  = list(string)
    default_outbound_access_enabled   = bool
    private_endpoint_network_policies = string
  }))
}
