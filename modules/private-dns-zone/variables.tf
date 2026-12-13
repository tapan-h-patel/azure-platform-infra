variable "name" {
  type        = string
  description = "Private DNS zone name, such as privatelink.vaultcore.azure.net."
}
variable "resource_group_name" {
  type        = string
  description = "Existing resource group that owns the zone."
}
variable "tags" {
  type        = map(string)
  description = "Tags for the private DNS zone."
}
variable "virtual_network_links" {
  description = "Links keyed by a stable logical name; empty means no VNet can resolve this zone through Azure-provided DNS."
  type = map(object({
    name                 = string
    virtual_network_id   = string
    registration_enabled = bool
    resolution_policy    = string
    tags                 = map(string)
  }))
  validation {
    condition = alltrue([
      for link in values(var.virtual_network_links) :
      contains(["Default", "NxDomainRedirect"], link.resolution_policy)
    ])
    error_message = "Each DNS link resolution policy must be Default or NxDomainRedirect."
  }
}
