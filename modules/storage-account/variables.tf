# Defines the configurable inputs for this reusable module.
variable "name" { type = string }
variable "location" { type = string }
variable "resource_group_name" { type = string }
variable "account_tier" {
  type    = string
  default = "Standard"
}
variable "account_replication_type" {
  type    = string
  default = "ZRS"
}
variable "blob_soft_delete_days" {
  type    = number
  default = 30
}
variable "container_soft_delete_days" {
  type    = number
  default = 30
}
variable "infrastructure_encryption_enabled" {
  type        = bool
  default     = true
  description = "Enables double encryption for data at rest where supported by the storage account."
}
variable "tags" {
  type    = map(string)
  default = {}
}
