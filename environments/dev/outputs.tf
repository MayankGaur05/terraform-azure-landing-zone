# Exposes the primary deployment outputs needed by operators and downstream automation.
output "resource_groups" {
  value = {
    shared  = module.rg_shared.name
    network = module.rg_network.name
    app     = module.rg_app.name
  }
}

output "frontdoor_endpoint_host_names" {
  value = module.frontdoor.endpoint_host_names
}

output "app_default_hostname" {
  value = module.app.default_hostname
}
