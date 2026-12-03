variable "resource_group_name" {
  description = "Resource group for Smart Hotel"
  type        = string
  default     = "smart-hotel-rg"
}

variable "location" {
  description = "Azure deployment region"
  type        = string
  default     = "eastasia"
}

variable "vm_name" {
  description = "Smart Hotel virtual machine name"
  type        = string
  default     = "smart-hotel-vm"
}

variable "vm_size" {
  description = "Azure virtual machine size"
  type        = string
  default     = "Standard_B2s_v2"
}

variable "admin_username" {
  description = "Linux VM administrator username"
  type        = string
  default     = "azureuser"
}
variable "admin_source_ip" {
  description = "Public IP allowed to access the VM through SSH"
  type        = string
  default     = "192.248.50.253"
}
