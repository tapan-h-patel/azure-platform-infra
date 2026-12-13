terraform {
  required_version = "= 1.17.2"
  required_providers {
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
