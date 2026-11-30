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
  use_oidc                        = true
  use_cli                         = false
  resource_provider_registrations = "none"
}

variable "billing_scope_id" {
  type      = string
  sensitive = true
}

variable "oidc_sp_object_id" {
  type      = string
  sensitive = true
}

data "azurerm_management_group" "mg" {
  name = "mg-enterprise-landing-zones"
}

resource "azurerm_subscription" "landing_zone" {
  subscription_name = "sub-landing-zone"
  billing_scope_id  = var.billing_scope_id
}

resource "azurerm_management_group_subscription_association" "mg" {
  management_group_id = data.azurerm_management_group.mg.id
  subscription_id     = azurerm_subscription.landing_zone.id
  depends_on          = [azurerm_subscription.landing_zone]
}

resource "azurerm_role_assignment" "rbac" {
  scope                = azurerm_subscription.landing_zone.id
  role_definition_name = "Contributor"
  principal_id         = var.oidc_sp_object_id
  depends_on           = [azurerm_subscription.landing_zone]
}

output "subscription_id" {
  value     = azurerm_subscription.landing_zone.subscription_id
  sensitive = true
}