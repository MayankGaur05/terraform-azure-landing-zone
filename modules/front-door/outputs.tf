# Publishes key resource attributes for composition by environment roots and other modules.
output "profile_id" { value = module.frontdoor.profile_id }
output "endpoint_host_names" { value = module.frontdoor.endpoint_host_names }
output "route_ids" { value = module.frontdoor.route_ids }
