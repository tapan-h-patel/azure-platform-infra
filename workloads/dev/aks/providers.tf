provider "azurerm" {
  features {}
  tenant_id                       = var.tenant_id
  subscription_id                 = var.deployment_subscription_id
  resource_provider_registrations = "none"
}

provider "azapi" {
  tenant_id       = var.tenant_id
  subscription_id = var.deployment_subscription_id
}
