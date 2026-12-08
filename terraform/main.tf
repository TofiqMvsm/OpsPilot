terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
  backend "azurerm" {
    resource_group_name  = "rg-opspilot-tfstate"
    storage_account_name = "sttfstateopspilot"
    container_name       = "tfstate"
    key                  = "dev.terraform.tfstate"
    use_azuread_auth     = true

  }
}


provider "azurerm" {
  features {

  }
}


resource "azurerm_resource_group" "main" {
  name            =       var.resource_group_name
  location = var.location
  tags     = var.tags
}


resource "azurerm_storage_account" "main" {
  name                     = var.storage_account_name
  resource_group_name      = azurerm_resource_group.main.name
  location                 = azurerm_resource_group.main.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  tags                     = var.tags
}

