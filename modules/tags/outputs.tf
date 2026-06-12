# Publishes key resource attributes for composition by environment roots and other modules.
output "tags" {
  value       = local.tags
  description = "Enterprise required tags."
}
