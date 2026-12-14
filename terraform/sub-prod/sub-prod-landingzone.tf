terraform {
  required_version = ">= 1.6.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

variable "billing_scope_id" {
  type        = string
  description = "Azure Billing Scope ID used to create the subscription"
}

variable "prod_subscription_id" {
  type        = string
  description = "GUID of the prod-landingzone subscription for the management group association"
}

variable "oidc_sp_object_id" {
  type        = string
  description = "Service Principal Object ID for github-oidc-app"
  default     = ""
}

provider "azurerm" {
  features {
    subscription {
      prevent_cancellation_on_destroy = true
    }
  }
  use_oidc = true
}

data "azurerm_management_group" "enterprise_landing_zones" {
  name = "mg-enterprise-landing-zones"
}

resource "azurerm_subscription" "prod_landingzone" {
  alias             = "prod-landingzone-alias"
  subscription_name = "prod-landingzone"
  billing_scope_id  = var.billing_scope_id
  workload          = "Production"
}

resource "azurerm_management_group_subscription_association" "prod_landingzone" {
  management_group_id = data.azurerm_management_group.enterprise_landing_zones.id
  subscription_id     = "/subscriptions/${var.prod_subscription_id}"

  depends_on = [azurerm_subscription.prod_landingzone]
}

output "prod_landingzone_alias_id" {
  value = azurerm_subscription.prod_landingzone.id
}