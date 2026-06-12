# Declares environment inputs so each environment can vary settings without Terraform workspaces.
variable "location" { type = string }
variable "environment" { type = string }
variable "workload" { type = string }
variable "region_code" { type = string }
variable "subscription_id" { type = string }
variable "owner" { type = string }
variable "cost_center" { type = string }
variable "business_unit" { type = string }
variable "criticality" { type = string }
variable "data_classification" { type = string }
variable "created_by" { type = string }
variable "container_image" { type = string }
variable "budget_amount" { type = number }
variable "budget_contact_emails" { type = list(string) }
variable "alert_email_receivers" {
  type    = map(string)
  default = {}
}
variable "frontdoor_sku_name" {
  type    = string
  default = "Premium_AzureFrontDoor"
}
