variable "name" { type = string }
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "identity_name" { type = string }
variable "dns_prefix" { type = string }
variable "kubernetes_version" { type = string }
variable "node_subnet_id" { type = string }
variable "private_dns_zone_id" {
  type        = string
  nullable    = true
  description = "Existing central private DNS zone resource ID; null when private cluster access is disabled."
}
variable "admin_group_object_id" { type = string }
variable "container_insights_enabled" { type = bool }
variable "log_analytics_workspace_id" {
  type        = string
  nullable    = true
  description = "Existing Log Analytics workspace ID, required when Container Insights is enabled."
}
variable "pod_cidr" {
  type = string
  validation {
    condition     = can(cidrhost(var.pod_cidr, 0))
    error_message = "Provide a valid pod CIDR."
  }
}
variable "service_cidr" {
  type = string
  validation {
    condition     = can(cidrhost(var.service_cidr, 0))
    error_message = "Provide a valid service CIDR."
  }
}
variable "dns_service_ip" {
  type = string
  validation {
    condition     = can(cidrhost("${var.dns_service_ip}/32", 0))
    error_message = "Provide a valid IPv4 DNS service IP."
  }
}
variable "system_pool_name" { type = string }
variable "system_pool_vm_size" { type = string }
variable "system_pool_min_count" { type = number }
variable "system_pool_node_count" {
  type     = number
  nullable = true
  validation {
    condition     = var.system_pool_auto_scaling_enabled || (var.system_pool_node_count != null && try(var.system_pool_node_count >= 1, false))
    error_message = "Provide a positive node count when autoscaling is disabled."
  }
}
variable "system_pool_max_count" {
  type = number
  validation {
    condition     = var.system_pool_min_count >= 1 && var.system_pool_max_count >= var.system_pool_min_count
    error_message = "System pool minimum must be at least one and maximum must not be below minimum."
  }
}
variable "system_pool_zones" { type = list(string) }
variable "system_pool_max_surge" { type = string }
variable "istio_revisions" {
  type = list(string)
  validation {
    condition = length(var.istio_revisions) >= 1 && length(var.istio_revisions) <= 2 && alltrue([
      for revision in var.istio_revisions : can(regex("^asm-1-([2-9][6-9]|[3-9][0-9])$", revision))
    ])
    error_message = "Provide one or two compatible Istio revisions, asm-1-26 or later."
  }
}
variable "tags" { type = map(string) }

variable "subnet_role_definition_name" { type = string }
variable "private_dns_role_definition_name" { type = string }
variable "identity_principal_type" { type = string }
variable "private_cluster_enabled" { type = bool }
variable "private_cluster_public_fqdn_enabled" { type = bool }
variable "local_account_disabled" { type = bool }
variable "role_based_access_control_enabled" { type = bool }
variable "oidc_issuer_enabled" { type = bool }
variable "workload_identity_enabled" { type = bool }
variable "identity_type" { type = string }
variable "system_pool_auto_scaling_enabled" { type = bool }
variable "system_pool_only_critical_addons_enabled" { type = bool }
variable "node_provisioning_mode" { type = string }
variable "azure_rbac_enabled" { type = bool }
variable "network_plugin" { type = string }
variable "network_plugin_mode" { type = string }
variable "network_data_plane" { type = string }
variable "network_policy" { type = string }
variable "outbound_type" { type = string }
variable "service_mesh_mode" { type = string }
variable "gateway_api_resource_type" { type = string }
variable "gateway_api_installation" { type = string }
variable "azure_policy_enabled" { type = bool }
variable "key_vault_secrets_provider_enabled" { type = bool }
variable "key_vault_secret_rotation_enabled" { type = bool }
variable "key_vault_secret_rotation_interval" {
  type        = string
  nullable    = true
  description = "Rotation polling interval when rotation is enabled; null uses the provider default."
}

