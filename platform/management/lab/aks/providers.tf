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

provider "azuread" {
  tenant_id = var.tenant_id
}

provider "azurerm" {
  alias = "network"
  features {}
  tenant_id                       = var.tenant_id
  subscription_id                 = var.network_subscription_id
  resource_provider_registrations = "none"
}

provider "azurerm" {
  alias = "dns"
  features {}
  tenant_id                       = var.tenant_id
  subscription_id                 = var.dns_subscription_id
  resource_provider_registrations = "none"
}
