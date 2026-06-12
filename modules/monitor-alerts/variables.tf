# Defines the configurable inputs for this reusable module.
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "action_group_name" { type = string }
variable "action_group_short_name" {
  type    = string
  default = "lzops"
}
variable "email_receivers" {
  type    = map(string)
  default = {}
}
variable "metric_alerts" {
  type = map(object({
    scopes           = list(string)
    description      = string
    severity         = number
    frequency        = string
    window_size      = string
    metric_namespace = string
    metric_name      = string
    aggregation      = string
    operator         = string
    threshold        = number
  }))
  default = {}
}
variable "scheduled_query_alerts" {
  type = map(object({
    scopes                                   = list(string)
    description                              = string
    severity                                 = number
    evaluation_frequency                     = string
    window_duration                          = string
    query                                    = string
    time_aggregation_method                  = string
    operator                                 = string
    threshold                                = number
    minimum_failing_periods_to_trigger_alert = number
    number_of_evaluation_periods             = number
  }))
  default = {}
}
variable "tags" {
  type    = map(string)
  default = {}
}
