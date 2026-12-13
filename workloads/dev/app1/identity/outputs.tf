output "identity_id" { value = module.workload_identity.identity_id }
output "client_id" { value = module.workload_identity.client_id }
output "principal_id" { value = module.workload_identity.principal_id }
output "tenant_id" { value = module.workload_identity.tenant_id }
output "federated_credential_id" { value = module.workload_identity.federated_credential_id }
output "service_account_subject" { value = module.workload_identity.service_account_subject }
