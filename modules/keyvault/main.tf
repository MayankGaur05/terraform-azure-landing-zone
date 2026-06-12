# Implements this reusable Azure landing-zone module with secure enterprise defaults.
data "azurerm_client_config" "current" {}

# Key Vault uses Azure RBAC only; access policies are intentionally not configured.
resource "azurerm_key_vault" "this" {
  name                          = var.name
  location                      = var.location
  resource_group_name           = var.resource_group_name
  tenant_id                     = data.azurerm_client_config.current.tenant_id
  sku_name                      = var.sku_name
  rbac_authorization_enabled    = true
  soft_delete_retention_days    = var.soft_delete_retention_days
  purge_protection_enabled      = true
  public_network_access_enabled = false
  tags                          = var.tags

  network_acls {
    # Deny-by-default networking keeps the vault private while allowing trusted Azure service operations.
    bypass         = "AzureServices"
    default_action = "Deny"
  }

  lifecycle {
    prevent_destroy = true
  }
}
