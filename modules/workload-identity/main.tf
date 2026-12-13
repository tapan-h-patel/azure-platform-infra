resource "azurerm_user_assigned_identity" "workload" {
  name                = var.identity_name
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = var.tags
}

resource "azurerm_federated_identity_credential" "service_account" {
  name                      = var.federated_credential_name
  user_assigned_identity_id = azurerm_user_assigned_identity.workload.id
  issuer                    = var.oidc_issuer_url
  subject                   = "system:serviceaccount:${var.kubernetes_namespace}:${var.service_account_name}"
  audience                  = var.federated_credential_audience
}

resource "azurerm_role_assignment" "key_vault_access" {
  for_each             = var.key_vault_role_assignments
  scope                = each.value.scope
  role_definition_name = each.value.role_definition_name
  principal_id         = azurerm_user_assigned_identity.workload.principal_id
  principal_type       = var.identity_principal_type
}
