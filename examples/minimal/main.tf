# Minimal Example - GKE Cluster Only
# This example deploys a basic GKE cluster with default settings

module "platform" {
  source = "../.."

  project_id  = var.project_id
  region      = var.region
  environment = "dev"

  # Network
  network_name = "minimal-vpc"
  subnets = [
    {
      name          = "gke-subnet"
      ip_cidr_range = "10.0.0.0/20"
      region        = var.region
    }
  ]

  # GKE
  cluster_name = "minimal-cluster"
  node_pools = [
    {
      name         = "default-pool"
      machine_type = "e2-medium"
      min_count    = 1
      max_count    = 3
      disk_size_gb = 50
      disk_type    = "pd-standard"
      preemptible  = true
      labels       = {}
      taints       = []
    }
  ]

  # Disable optional services
  enable_cloudsql  = false
  enable_bigtable  = false
  enable_bigquery  = false
}

variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "region" {
  description = "GCP Region"
  type        = string
  default     = "us-central1"
}

output "cluster_name" {
  value = module.platform.cluster_name
}

output "get_credentials" {
  value = module.platform.get_credentials_command
}
