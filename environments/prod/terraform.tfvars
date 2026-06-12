# Environment-specific values; replace placeholders before running plan or apply.
location              = "centralindia"
environment           = "prod"
workload              = "platform"
region_code           = "ci"
subscription_id       = "00000000-0000-0000-0000-000000000000"
owner                 = "platform-team@example.com"
cost_center           = "CC-0001"
business_unit         = "Technology"
criticality           = "High"
data_classification   = "Confidential"
created_by            = "terraform"
container_image       = "platform/sample-api:latest"
budget_amount         = 5000
budget_contact_emails = ["platform-team@example.com"]
alert_email_receivers = { platform = "platform-team@example.com" }
frontdoor_sku_name    = "Premium_AzureFrontDoor"
