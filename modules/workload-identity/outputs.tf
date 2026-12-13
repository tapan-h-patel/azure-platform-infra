output "identity_id" { value = azurerm_user_assigned_identity.workload.id }
output "client_id" { value = azurerm_user_assigned_identity.workload.client_id }
output "principal_id" { value = azurerm_user_assigned_identity.workload.principal_id }
output "tenant_id" { value = azurerm_user_assigned_identity.workload.tenant_id }
output "federated_credential_id" { value = azurerm_federated_identity_credential.service_account.id }
output "service_account_subject" { value = azurerm_federated_identity_credential.service_account.subject }
