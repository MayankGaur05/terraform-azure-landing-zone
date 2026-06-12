# Defines the configurable inputs for this reusable module.
variable "resource_group_name" { type = string }
variable "virtual_network_id" { type = string }
variable "zone_names" {
  type        = list(string)
  description = "Private DNS zone names."
}
variable "tags" {
  type    = map(string)
  default = {}
}
