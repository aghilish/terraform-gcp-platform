# IAM Module Outputs

output "service_account_emails" {
  description = "Map of service account ID to email"
  value       = { for k, sa in google_service_account.service_accounts : k => sa.email }
}

output "service_account_names" {
  description = "Map of service account ID to name"
  value       = { for k, sa in google_service_account.service_accounts : k => sa.name }
}
