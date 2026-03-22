# BigQuery Module Outputs

output "dataset_ids" {
  description = "List of dataset IDs"
  value       = [for d in google_bigquery_dataset.datasets : d.dataset_id]
}

output "dataset_self_links" {
  description = "Map of dataset ID to self-link"
  value       = { for k, d in google_bigquery_dataset.datasets : k => d.self_link }
}
