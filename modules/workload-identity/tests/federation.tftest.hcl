mock_provider "azurerm" {}

run "federation_matches_service_account" {
  command = plan
  assert {
    condition     = azurerm_federated_identity_credential.service_account.subject == "system:serviceaccount:app1:app1-sa"
    error_message = "The federation subject must match the workload service account."
  }
  assert {
    condition     = azurerm_federated_identity_credential.service_account.issuer == var.oidc_issuer_url
    error_message = "The federation issuer must use the supplied AKS issuer."
  }
  assert {
    condition     = azurerm_role_assignment.key_vault_access["secrets_read"].role_definition_name == "Key Vault Secrets User"
    error_message = "The selected workload must receive the requested Key Vault role."
  }
}
