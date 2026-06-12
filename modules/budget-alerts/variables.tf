# Defines the configurable inputs for this reusable module.
variable "name" { type = string }
variable "subscription_id" { type = string }
variable "amount" { type = number }
variable "start_date" { type = string }
variable "end_date" {
  type    = string
  default = "2036-12-31T00:00:00Z"
}
variable "thresholds" {
  type    = list(number)
  default = [80, 90, 100]
}
variable "contact_emails" { type = list(string) }
