variable "cluster_id" { type = string }
variable "cluster_oidc_issuer_url" { type = string }
variable "tenant_id" { type = string }
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "tags" { type = map(string) }
variable "extension_name" { type = string }
variable "extension_type" { type = string }
variable "namespace" {
  type = string
  validation {
    condition     = var.namespace == "argocd"
    error_message = "This implementation uses the extension's default argocd namespace."
  }
}
variable "app_registration_name" { type = string }
variable "workload_identity_name" { type = string }
variable "federated_credential_name" { type = string }
variable "admin_group_object_id" { type = string }
variable "server_insecure" { type = bool }
variable "url" {
  type = string
  validation {
    condition     = can(regex("^https://[^/]+/?$", var.url))
    error_message = "Use an HTTPS Argo CD base URL without a path."
  }
}
