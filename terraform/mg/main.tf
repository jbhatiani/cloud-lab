terraform {
  required_version = ">= 1.6.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

variable "prod_subscription_id" {
  type        = string
  description = "Subscription GUID for prod-landingzone"
}

variable "location" {
  type        = string
  description = "Azure region for the Prod resource group"
  default     = "centralus"
}

provider "azurerm" {
  features {}
  subscription_id = var.prod_subscription_id
  use_oidc        = true
}

data "azurerm_subscription" "prod_landingzone" {
  subscription_id = var.prod_subscription_id
}

resource "azurerm_management_group" "enterprise_landing_zones" {
  name         = "mg-enterprise-landing-zones"
  display_name = "Enterprise Landing Zones"
}

resource "azurerm_management_group_subscription_association" "prod_landingzone" {
  management_group_id = azurerm_management_group.enterprise_landing_zones.id
  subscription_id     = data.azurerm_subscription.prod_landingzone.id
}

resource "azurerm_resource_group" "prod" {
  name     = "Prod"
  location = var.location

  depends_on = [azurerm_management_group_subscription_association.prod_landingzone]
}

output "enterprise_landing_zones_mg_id" {
  value = azurerm_management_group.enterprise_landing_zones.id
}

output "prod_landingzone_subscription_id" {
  value = data.azurerm_subscription.prod_landingzone.subscription_id
}

output "prod_rg_id" {
  value = azurerm_resource_group.prod.id
}