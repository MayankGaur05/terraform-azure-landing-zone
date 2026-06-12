# Compatibility wrapper for callers that use the hyphenated Key Vault module path.
module "keyvault" {
  source = "../keyvault"

  name                       = var.name
  location                   = var.location
  resource_group_name        = var.resource_group_name
  sku_name                   = var.sku_name
  soft_delete_retention_days = var.soft_delete_retention_days
  tags                       = var.tags
}
