# Outputs for GCP Platform

# Network Outputs
output "network_name" {
  description = "The name of the VPC network"
  value       = module.network.network_name
}

output "network_id" {
  description = "The ID of the VPC network"
  value       = module.network.network_id
}

output "subnet_names" {
  description = "List of subnet names"
  value       = module.network.subnet_names
}

# GKE Outputs
output "cluster_name" {
  description = "The name of the GKE cluster"
  value       = module.gke.cluster_name
}

output "cluster_endpoint" {
  description = "The endpoint of the GKE cluster"
  value       = module.gke.cluster_endpoint
  sensitive   = true
}

output "cluster_ca_certificate" {
  description = "The CA certificate of the GKE cluster"
  value       = module.gke.cluster_ca_certificate
  sensitive   = true
}

output "get_credentials_command" {
  description = "Command to get kubectl credentials"
  value       = "gcloud container clusters get-credentials ${module.gke.cluster_name} --region ${var.region} --project ${var.project_id}"
}

# Cloud SQL Outputs
output "cloudsql_connection_name" {
  description = "Cloud SQL connection name"
  value       = var.enable_cloudsql ? module.cloudsql[0].connection_name : null
}

output "cloudsql_private_ip" {
  description = "Cloud SQL private IP address"
  value       = var.enable_cloudsql ? module.cloudsql[0].private_ip : null
}

# BigTable Outputs
output "bigtable_instance_id" {
  description = "BigTable instance ID"
  value       = var.enable_bigtable ? module.bigtable[0].instance_id : null
}

# BigQuery Outputs
output "bigquery_dataset_ids" {
  description = "BigQuery dataset IDs"
  value       = var.enable_bigquery ? module.bigquery[0].dataset_ids : []
}
