# Implements this reusable Azure landing-zone module with secure enterprise defaults.
resource "azurerm_service_plan" "this" {
  name                = var.service_plan_name
  location            = var.location
  resource_group_name = var.resource_group_name
  os_type             = "Linux"
  sku_name            = var.sku_name
  tags                = var.tags
}

# The app is private by default and uses managed identity to pull from ACR.
resource "azurerm_linux_web_app" "this" {
  name                          = var.name
  location                      = var.location
  resource_group_name           = var.resource_group_name
  service_plan_id               = azurerm_service_plan.this.id
  https_only                    = true
  public_network_access_enabled = false
  virtual_network_subnet_id     = var.virtual_network_subnet_id
  tags                          = var.tags

  identity {
    # System-assigned identity keeps credential rotation handled by Azure.
    type = "SystemAssigned"
  }

  site_config {
    # Harden the runtime surface and require traffic through HTTPS and private networking.
    always_on                         = true
    ftps_state                        = "Disabled"
    http2_enabled                     = true
    health_check_path                 = var.health_check_path
    health_check_eviction_time_in_min = var.health_check_eviction_time_in_min
    minimum_tls_version               = "1.2"
    scm_minimum_tls_version           = "1.2"
    vnet_route_all_enabled            = true

    application_stack {
      # No registry password is supplied; AcrPull RBAC grants image access to the managed identity.
      docker_image_name   = var.container_image
      docker_registry_url = "https://${var.container_registry_login_server}"
    }
  }

  app_settings = merge(var.app_settings, {
    WEBSITES_ENABLE_APP_SERVICE_STORAGE = "false"
    DOCKER_ENABLE_CI                    = "true"
    DOCKER_REGISTRY_SERVER_URL          = "https://${var.container_registry_login_server}"
  })

  lifecycle {
    precondition {
      condition     = length(trimspace(var.container_registry_login_server)) > 0
      error_message = "container_registry_login_server must be provided so the app can pull images through managed identity."
    }
  }
}
