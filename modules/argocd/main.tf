resource "azuread_application" "argocd_sso" {
  display_name            = var.app_registration_name
  sign_in_audience        = "AzureADMyOrg"
  group_membership_claims = ["SecurityGroup"]
  web {
    redirect_uris = ["${trimsuffix(var.url, "/")}/auth/callback"]
  }
}

resource "azuread_service_principal" "argocd_sso" {
  client_id = azuread_application.argocd_sso.client_id
}

resource "azuread_application_federated_identity_credential" "argocd_server" {
  application_id = azuread_application.argocd_sso.id
  display_name   = var.federated_credential_name
  audiences      = ["api://AzureADTokenExchange"]
  issuer         = var.cluster_oidc_issuer_url
  subject        = "system:serviceaccount:${var.namespace}:argocd-server"
}

resource "azurerm_user_assigned_identity" "argocd" {
  name                = var.workload_identity_name
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = var.tags
}

resource "azurerm_federated_identity_credential" "argocd_repo_server" {
  name                      = var.federated_credential_name
  user_assigned_identity_id = azurerm_user_assigned_identity.argocd.id
  audience                  = ["api://AzureADTokenExchange"]
  issuer                    = var.cluster_oidc_issuer_url
  subject                   = "system:serviceaccount:${var.namespace}:argocd-repo-server"
}

resource "azurerm_kubernetes_cluster_extension" "argocd" {
  name           = var.extension_name
  cluster_id     = var.cluster_id
  extension_type = var.extension_type
  configuration_settings = {
    "redis-ha.enabled"                        = "false"
    "configs.params.server\\.insecure"        = tostring(var.server_insecure)
    "azure.workloadIdentity.enabled"          = "true"
    "azure.workloadIdentity.clientId"         = azurerm_user_assigned_identity.argocd.client_id
    "azure.workloadIdentity.entraSSOClientId" = azuread_application.argocd_sso.client_id
    "configs.cm.url"                          = trimsuffix(var.url, "/")
    "configs.cm.oidc\\.config"                = yamlencode({ name = "Azure", issuer = "https://login.microsoftonline.com/${var.tenant_id}/v2.0", clientID = azuread_application.argocd_sso.client_id, azure = { useWorkloadIdentity = true }, requestedIDTokenClaims = { groups = { essential = true } }, requestedScopes = ["openid", "profile", "email"] })
    "configs.rbac.policy\\.csv"               = "g, ${var.admin_group_object_id}, role:admin"
    "configs.rbac.scopes"                     = "[groups]"
  }
  depends_on = [
    azuread_service_principal.argocd_sso,
    azuread_application_federated_identity_credential.argocd_server,
    azurerm_federated_identity_credential.argocd_repo_server,
  ]
}
