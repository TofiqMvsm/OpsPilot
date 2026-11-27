terraform {
    required_providers{
        azurerm = {
            source = "hashicorp/azurerm"
            version = "~> 4.0"
        }
    }
}


provider "azurerm" {
    features { 

    }
 }


resource "azurerm_resource_group" "main" {
    name = "rg-opspilot-dev"
    location = "swedencentral"    
}


resource "azurerm_storage_account" "main" {
  name = "stopspilotdev"
  resource_group_name = azurerm_resource_group.main.name
  location = "swedencentral"
  account_tier = "Standard"
  account_replication_type = "LRS"

}

