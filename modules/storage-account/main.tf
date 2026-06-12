# Implements this reusable Azure landing-zone module with secure enterprise defaults.
resource "azurerm_storage_account" "this" {
  name                              = var.name
  resource_group_name               = var.resource_group_name
  location                          = var.location
  account_tier                      = var.account_tier
  account_replication_type          = var.account_replication_type
  account_kind                      = "StorageV2"
  min_tls_version                   = "TLS1_2"
  allow_nested_items_to_be_public   = false
  cross_tenant_replication_enabled  = false
  default_to_oauth_authentication   = true
  infrastructure_encryption_enabled = var.infrastructure_encryption_enabled
  local_user_enabled                = false
  shared_access_key_enabled         = false
  public_network_access_enabled     = false
  tags                              = var.tags

  blob_properties {
    # Versioning, soft delete, and change feed improve recovery and auditability for blob data.
    change_feed_enabled = true
    versioning_enabled  = true

    delete_retention_policy {
      days = var.blob_soft_delete_days
    }

    container_delete_retention_policy {
      days = var.container_soft_delete_days
    }
  }

  lifecycle {
    prevent_destroy = true
  }
}
