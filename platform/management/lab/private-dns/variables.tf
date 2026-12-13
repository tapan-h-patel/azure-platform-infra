variable "tenant_id" { type = string }
variable "deployment_subscription_id" { type = string }
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "tags" { type = map(string) }
variable "zones" {
  description = "Stable zone keys and Azure Private DNS zone names."
  type        = map(object({ name = string }))
  validation {
    condition     = length(distinct([for zone in values(var.zones) : lower(zone.name)])) == length(var.zones)
    error_message = "Zone names must be unique."
  }
}
variable "virtual_network_links" {
  description = "Resolution links applied to every zone; supply real VNet IDs for clients that need them."
  type = map(object({
    name                 = string
    virtual_network_id   = string
    registration_enabled = bool
    resolution_policy    = string
    tags                 = map(string)
  }))
}
