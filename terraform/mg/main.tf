terraform {
  required_version = ">= 1.6.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
  use_oidc = true
}

resource "azurerm_management_group" "enterprise_landing_zones" {
  name         = "mg-enterprise-landing-zones"
  display_name = "Enterprise Landing Zones"
}

output "enterprise_landing_zones_mg_id" {
  value = azurerm_management_group.enterprise_landing_zones.id
}