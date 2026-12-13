variable "tenant_id" { type = string }
variable "deployment_subscription_id" { type = string }
variable "identity_name" { type = string }
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "tags" { type = map(string) }
variable "federated_credential_name" { type = string }
variable "oidc_issuer_url" { type = string }
variable "kubernetes_namespace" { type = string }
variable "service_account_name" { type = string }
variable "federated_credential_audience" { type = list(string) }
variable "identity_principal_type" { type = string }
variable "key_vault_role_assignments" {
  type = map(object({
    scope                = string
    role_definition_name = string
  }))
}
