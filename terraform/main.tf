
# 1. Create Azure Resource Group
resource "azurerm_resource_group" "smart_hotel" {
  name     = var.resource_group_name
  location = var.location
}

# 2. Create Virtual Network
resource "azurerm_virtual_network" "smart_hotel_vnet" {
  name                = "smart-hotel-vnet"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.smart_hotel.location
  resource_group_name = azurerm_resource_group.smart_hotel.name
}

# 3. Create Subnet
resource "azurerm_subnet" "smart_hotel_subnet" {
  name                 = "smart-hotel-subnet"
  resource_group_name  = azurerm_resource_group.smart_hotel.name
  virtual_network_name = azurerm_virtual_network.smart_hotel_vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}

# 4. Create Static Public IP
resource "azurerm_public_ip" "smart_hotel_public_ip" {
  name                = "smart-hotel-public-ip"
  location            = azurerm_resource_group.smart_hotel.location
  resource_group_name = azurerm_resource_group.smart_hotel.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

# 5. Create Network Security Group
resource "azurerm_network_security_group" "smart_hotel_nsg" {
  name                = "smart-hotel-nsg"
  location            = azurerm_resource_group.smart_hotel.location
  resource_group_name = azurerm_resource_group.smart_hotel.name

  # Allow SSH only from your public IP
  security_rule {
    name                       = "Allow-SSH-My-IP"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.admin_source_ip
    destination_address_prefix = "*"
  }

  # Allow public HTTP traffic to Nginx
  security_rule {
    name                       = "Allow-HTTP"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

# 6. Create Network Interface
resource "azurerm_network_interface" "smart_hotel_nic" {
  name                = "smart-hotel-nic"
  location            = azurerm_resource_group.smart_hotel.location
  resource_group_name = azurerm_resource_group.smart_hotel.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.smart_hotel_subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.smart_hotel_public_ip.id
  }
}

# 7. Associate Network Security Group
resource "azurerm_network_interface_security_group_association" "smart_hotel_nsg_association" {
  network_interface_id      = azurerm_network_interface.smart_hotel_nic.id
  network_security_group_id = azurerm_network_security_group.smart_hotel_nsg.id
}

# 8. Create Linux Virtual Machine
resource "azurerm_linux_virtual_machine" "smart_hotel_vm" {
  name                = var.vm_name
  resource_group_name = azurerm_resource_group.smart_hotel.name
  location            = azurerm_resource_group.smart_hotel.location
  size                = var.vm_size
  admin_username      = var.admin_username

  network_interface_ids = [
    azurerm_network_interface.smart_hotel_nic.id
  ]

  # Configure SSH authentication
  admin_ssh_key {
    username   = var.admin_username
    public_key = file(pathexpand("~/.ssh/smart_hotel_azure.pub"))
  }

  # Configure OS disk
  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  # Ubuntu 22.04 image
  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }
  # Automatically install Docker on the Azure VM
  custom_data = base64encode(<<-EOF
    #cloud-config
    package_update: true

    packages:
      - ca-certificates
      - curl

    runcmd:
      - curl -fsSL https://get.docker.com -o /tmp/get-docker.sh
      - sh /tmp/get-docker.sh
      - systemctl enable --now docker
      - usermod -aG docker ${var.admin_username}
    EOF
  )
  disable_password_authentication = true
}


