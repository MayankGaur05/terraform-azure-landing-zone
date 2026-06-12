# Publishes key resource attributes for composition by environment roots and other modules.
output "id" { value = azurerm_private_endpoint.this.id }
output "private_service_connection" { value = azurerm_private_endpoint.this.private_service_connection }
