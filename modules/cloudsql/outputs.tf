# Cloud SQL Module Outputs

output "instance_name" {
  description = "The name of the Cloud SQL instance"
  value       = google_sql_database_instance.instance.name
}

output "connection_name" {
  description = "The connection name for Cloud SQL Proxy"
  value       = google_sql_database_instance.instance.connection_name
}

output "private_ip" {
  description = "Private IP address"
  value       = google_sql_database_instance.instance.private_ip_address
}

output "database_names" {
  description = "List of database names"
  value       = [for db in google_sql_database.databases : db.name]
}
