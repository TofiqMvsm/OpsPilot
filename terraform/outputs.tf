
output "resource_group_name" {
  value = azurerm_resource_group.main.name
}

output "storage_acc_endpoint" {
  value = azurerm_storage_account.main.primary_blob_endpoint
}
