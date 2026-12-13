variable "identity_name" { type = string }
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "tags" { type = map(string) }
variable "federated_credential_name" { type = string }
variable "oidc_issuer_url" {
  type = string
  validation {
    condition     = can(regex("^https://[^/]+/.+/$", var.oidc_issuer_url))
    error_message = "Supply the AKS OIDC issuer HTTPS URL, including its trailing slash."
  }
}
variable "kubernetes_namespace" {
  type = string
  validation {
    condition     = length(var.kubernetes_namespace) <= 63 && can(regex("^[a-z0-9]([-a-z0-9]*[a-z0-9])?$", var.kubernetes_namespace))
    error_message = "Provide a valid Kubernetes namespace name."
  }
}
variable "service_account_name" {
  type = string
  validation {
    condition     = length(var.service_account_name) <= 253 && can(regex("^[a-z0-9]([-a-z0-9.]*[a-z0-9])?$", var.service_account_name))
    error_message = "Provide a valid Kubernetes service account name."
  }
}
variable "federated_credential_audience" {
  type = list(string)
  validation {
    condition     = length(var.federated_credential_audience) == 1 && contains(var.federated_credential_audience, "api://AzureADTokenExchange")
    error_message = "Use api://AzureADTokenExchange as the workload identity audience."
  }
}
variable "identity_principal_type" { type = string }
variable "key_vault_role_assignments" {
  description = "Stable caller-defined keys mapping to Key Vault RBAC scopes and role names."
  type = map(object({
    scope                = string
    role_definition_name = string
  }))
}
