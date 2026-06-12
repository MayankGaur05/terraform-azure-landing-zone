# Publishes key resource attributes for composition by environment roots and other modules.
output "profile_id" { value = azurerm_cdn_frontdoor_profile.this.id }
output "endpoint_host_names" { value = { for k, v in azurerm_cdn_frontdoor_endpoint.this : k => v.host_name } }
output "route_ids" { value = { for k, v in azurerm_cdn_frontdoor_route.this : k => v.id } }
