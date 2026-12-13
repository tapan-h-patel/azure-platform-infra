output "id" {
  description = "AKS cluster resource ID."
  value       = azurerm_kubernetes_cluster.aks.id
}
output "name" {
  description = "AKS cluster name."
  value       = azurerm_kubernetes_cluster.aks.name
}
output "resource_group_name" {
  description = "Cluster resource group."
  value       = module.resource_group.name
}
output "oidc_issuer_url" {
  description = "OIDC issuer URL for workload identity federation."
  value       = azurerm_kubernetes_cluster.aks.oidc_issuer_url
}
output "control_plane_identity_id" {
  description = "Control-plane managed identity resource ID."
  value       = azurerm_user_assigned_identity.control_plane.id
}
