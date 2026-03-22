# Network Module Outputs

output "network_name" {
  description = "The name of the VPC network"
  value       = google_compute_network.vpc.name
}

output "network_id" {
  description = "The ID of the VPC network"
  value       = google_compute_network.vpc.id
}

output "network_self_link" {
  description = "The self-link of the VPC network"
  value       = google_compute_network.vpc.self_link
}

output "subnet_names" {
  description = "List of subnet names"
  value       = [for s in google_compute_subnetwork.subnets : s.name]
}

output "subnet_ids" {
  description = "Map of subnet name to ID"
  value       = { for k, s in google_compute_subnetwork.subnets : k => s.id }
}

output "subnet_self_links" {
  description = "Map of subnet name to self-link"
  value       = { for k, s in google_compute_subnetwork.subnets : k => s.self_link }
}
