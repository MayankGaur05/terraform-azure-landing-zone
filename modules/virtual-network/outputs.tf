# Publishes key resource attributes for composition by environment roots and other modules.
output "id" { value = azurerm_virtual_network.this.id }
output "name" { value = azurerm_virtual_network.this.name }
output "subnet_ids" { value = { for k, v in azurerm_subnet.this : k => v.id } }
output "subnet_names" { value = { for k, v in azurerm_subnet.this : k => v.name } }
