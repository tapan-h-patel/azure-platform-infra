variable "tenant_id" { type = string }
variable "deployment_subscription_id" { type = string }
variable "name" { type = string }
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "identity_name" { type = string }
variable "dns_prefix" { type = string }
variable "kubernetes_version" { type = string }
variable "network_subscription_id" { type = string }
variable "network_resource_group_name" { type = string }
variable "virtual_network_name" { type = string }
variable "node_subnet_name" { type = string }
variable "dns_subscription_id" { type = string }
variable "dns_resource_group_name" { type = string }
variable "aks_private_dns_zone_name" { type = string }
variable "admin_group_name" {
  description = "Display name of the existing Entra security group used for AKS administration."
  type        = string
}
variable "container_insights_enabled" { type = bool }
variable "log_analytics_workspace_id" {
  type     = string
  nullable = true
}
variable "pod_cidr" { type = string }
variable "service_cidr" { type = string }
variable "dns_service_ip" { type = string }
variable "system_pool_name" { type = string }
variable "system_pool_vm_size" { type = string }
variable "system_pool_min_count" { type = number }
variable "system_pool_node_count" {
  type     = number
  nullable = true
}
variable "system_pool_max_count" { type = number }
variable "system_pool_zones" { type = list(string) }
variable "system_pool_max_surge" { type = string }
variable "istio_revisions" { type = list(string) }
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
variable "argocd_enabled" { type = bool }
variable "argocd_server_insecure" { type = bool }
variable "argocd_extension_name" { type = string }
variable "argocd_extension_type" { type = string }
variable "argocd_namespace" { type = string }
variable "argocd_app_registration_name" { type = string }
variable "argocd_workload_identity_name" { type = string }
variable "argocd_federated_credential_name" { type = string }
variable "argocd_url" {
  type     = string
  nullable = true
  validation {
    condition     = !var.argocd_enabled || try(can(regex("^https://[^/]+/?$", var.argocd_url)), false)
    error_message = "An HTTPS Argo CD base URL is required when the extension is enabled."
  }
}
variable "key_vault_secrets_provider_enabled" { type = bool }
variable "key_vault_secret_rotation_enabled" { type = bool }
variable "key_vault_secret_rotation_interval" {
  type     = string
  nullable = true
}

