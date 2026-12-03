# Azure VM public IP address
output "vm_public_ip" {
  description = "Public IP address of the Smart Hotel VM"
  value       = azurerm_public_ip.smart_hotel_public_ip.ip_address
}

# Azure VM name
output "vm_name" {
  description = "Name of the Smart Hotel VM"
  value       = azurerm_linux_virtual_machine.smart_hotel_vm.name
}

# Azure resource group
output "resource_group_name" {
  description = "Name of the Smart Hotel resource group"
  value       = azurerm_resource_group.smart_hotel.name
}
