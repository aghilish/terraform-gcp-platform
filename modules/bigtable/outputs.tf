# BigTable Module Outputs

output "instance_id" {
  description = "The ID of the BigTable instance"
  value       = google_bigtable_instance.instance.id
}

output "instance_name" {
  description = "The name of the BigTable instance"
  value       = google_bigtable_instance.instance.name
}

output "table_names" {
  description = "List of table names"
  value       = [for t in google_bigtable_table.tables : t.name]
}
