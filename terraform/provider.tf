terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}

  subscription_id                 = "2c173b8d-8811-4d32-b9ac-7484119be13d"
  resource_provider_registrations = "core"
}

