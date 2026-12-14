terraform {
  required_version = ">= 1.6.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

variable "location" {
  type        = string
  description = "Azure region for the Prod resource group"
  default     = "centralus"
}

provider "azurerm" {
  features {}
  use_oidc = true
}

resource "azurerm_resource_group" "prod" {
  name     = "Prod"
  location = var.location
}

output "prod_rg_id" {
  value = azurerm_resource_group.prod.id
}

output "prod_rg_name" {
  value = azurerm_resource_group.prod.name
}