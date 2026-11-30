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
  use_oidc = true
}

variable "subscription_id" {
  type      = string
  sensitive = true
}

variable "oidc_sp_object_id" {
  type      = string
  default   = ""
  sensitive = true
}

data "azurerm_client_config" "current" {}

data "azurerm_management_group" "mg" {
  name = "mg-enterprise-landing-zones"
}

resource "azurerm_management_group_subscription_association" "mg" {
  management_group_id = data.azurerm_management_group.mg.id
  subscription_id     = "/subscriptions/${var.subscription_id}"
}

resource "azurerm_role_assignment" "rbac" {
  scope                = "/subscriptions/${var.subscription_id}"
  role_definition_name = "Contributor"
  principal_id         = var.oidc_sp_object_id != "" ? var.oidc_sp_object_id : data.azurerm_client_config.current.object_id
}

output "subscription_id" {
  value     = var.subscription_id
  sensitive = true
}