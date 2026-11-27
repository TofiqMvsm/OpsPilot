variable "location" {
  description = "Azure region for all resources"
  type        = string
  default     = "swedencentral"

}


variable "resource_group_name" {
  description = "Globally unique name for the resource group"
  type        = string
  default     = "rg-opspilot-dev"
}


variable "storage_account_name" {
  description = "Globally unique name for the storage account"
  type        = string
  default     = "stopspilotdev"
}


variable "tags" {
  description = "Tags applied to all resources"
  type        = map(string)
  default = {
    project = "opspilot"
    env     = "dev"
  }
}
