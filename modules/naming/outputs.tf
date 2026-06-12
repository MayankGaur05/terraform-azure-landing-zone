# Publishes key resource attributes for composition by environment roots and other modules.
output "names" {
  value       = local.resource_names
  description = "CAF-aligned resource names."
}
