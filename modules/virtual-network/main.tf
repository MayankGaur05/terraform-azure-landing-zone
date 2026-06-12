# Implements this reusable Azure landing-zone module with secure enterprise defaults.
resource "azurerm_virtual_network" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.address_space
  dns_servers         = var.dns_servers
  tags                = var.tags
}

# Subnets are data-driven so each environment can add delegations, service endpoints, or policies without module changes.
resource "azurerm_subnet" "this" {
  for_each = var.subnets

  name                                          = each.key
  resource_group_name                           = var.resource_group_name
  virtual_network_name                          = azurerm_virtual_network.this.name
  address_prefixes                              = each.value.address_prefixes
  private_endpoint_network_policies             = try(each.value.private_endpoint_network_policies, "Disabled")
  private_link_service_network_policies_enabled = try(each.value.private_link_service_network_policies_enabled, true)
  service_endpoints                             = try(each.value.service_endpoints, [])

  dynamic "delegation" {
    # Delegation is optional; App Service uses it while management and private endpoint subnets do not.
    for_each = try(each.value.delegation, null) == null ? [] : [each.value.delegation]
    content {
      name = delegation.value.name
      service_delegation {
        name    = delegation.value.service_delegation_name
        actions = delegation.value.actions
      }
    }
  }
}

# NSG associations are created only for subnets that provide an NSG id.
resource "azurerm_subnet_network_security_group_association" "this" {
  for_each = { for k, v in var.subnets : k => v if try(v.network_security_group_id, null) != null }

  subnet_id                 = azurerm_subnet.this[each.key].id
  network_security_group_id = each.value.network_security_group_id
}

# Route table associations are optional to support simple and hub-spoke network designs.
resource "azurerm_subnet_route_table_association" "this" {
  for_each = { for k, v in var.subnets : k => v if try(v.route_table_id, null) != null }

  subnet_id      = azurerm_subnet.this[each.key].id
  route_table_id = each.value.route_table_id
}
