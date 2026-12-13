terraform {
  required_version = "= 1.17.3"
  required_providers {
    azuread = {
      source  = "hashicorp/azuread"
      version = "= 3.9.0"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "= 5.14.0"
    }
    azapi = {
      source  = "azure/azapi"
      version = "= 2.14.0"
    }
  }
}
