output "id" { value = module.aks.id }
output "name" { value = module.aks.name }
output "resource_group_name" { value = module.aks.resource_group_name }
output "oidc_issuer_url" { value = module.aks.oidc_issuer_url }
output "control_plane_identity_id" { value = module.aks.control_plane_identity_id }
output "argocd_sso_client_id" { value = try(module.argocd[0].sso_client_id, null) }
output "argocd_extension_id" { value = try(module.argocd[0].extension_id, null) }
