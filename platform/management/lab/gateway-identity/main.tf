module "workload_identity" {
  source                        = "../../../../modules/workload-identity"
  identity_name                 = var.identity_name
  resource_group_name           = var.resource_group_name
  location                      = var.location
  tags                          = var.tags
  federated_credential_name     = var.federated_credential_name
  oidc_issuer_url               = var.oidc_issuer_url
  kubernetes_namespace          = var.kubernetes_namespace
  service_account_name          = var.service_account_name
  federated_credential_audience = var.federated_credential_audience
  identity_principal_type       = var.identity_principal_type
  key_vault_role_assignments    = var.key_vault_role_assignments
}
