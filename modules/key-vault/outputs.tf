# Publishes key resource attributes for composition by environment roots and other modules.
output "id" { value = module.keyvault.id }
output "name" { value = module.keyvault.name }
output "vault_uri" { value = module.keyvault.vault_uri }
