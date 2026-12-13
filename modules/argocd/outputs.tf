output "extension_id" { value = azurerm_kubernetes_cluster_extension.argocd.id }
output "sso_client_id" { value = azuread_application.argocd_sso.client_id }
output "workload_identity_client_id" { value = azurerm_user_assigned_identity.argocd.client_id }
