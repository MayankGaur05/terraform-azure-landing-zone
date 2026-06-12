# Defines the configurable inputs for this reusable module.
variable "name" { type = string }
variable "service_plan_name" { type = string }
variable "location" { type = string }
variable "resource_group_name" { type = string }
variable "sku_name" {
  type    = string
  default = "P1v3"
}
variable "virtual_network_subnet_id" { type = string }
variable "container_registry_login_server" { type = string }
variable "container_image" { type = string }
variable "health_check_path" {
  type    = string
  default = "/health"
}
variable "health_check_eviction_time_in_min" {
  type        = number
  default     = 10
  description = "Minutes before an unhealthy instance is removed from load balancing."
}
variable "app_settings" {
  type    = map(string)
  default = {}
}
variable "tags" {
  type    = map(string)
  default = {}
}
