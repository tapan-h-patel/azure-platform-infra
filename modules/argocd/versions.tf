terraform {
  required_version = ">= 1.17.2, < 2.0.0"
  required_providers {
    azuread = {
      source  = "hashicorp/azuread"
      version = ">= 3.9.0, < 4.0.0"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 5.14.0, < 6.0.0"
    }
  }
}
