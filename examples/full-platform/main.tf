# Full Platform Example - All Services
# This example deploys a complete platform with GKE, Cloud SQL, BigTable, and BigQuery

module "platform" {
  source = "../.."

  project_id  = var.project_id
  region      = var.region
  zone        = var.zone
  environment = "staging"

  # Network Configuration
  network_name = "platform-vpc"
  subnets = [
    {
      name          = "gke-subnet"
      ip_cidr_range = "10.0.0.0/20"
      region        = var.region
    },
    {
      name          = "data-subnet"
      ip_cidr_range = "10.1.0.0/20"
      region        = var.region
    }
  ]
  secondary_ranges = {
    "gke-subnet" = [
      {
        range_name    = "pods"
        ip_cidr_range = "10.10.0.0/16"
      },
      {
        range_name    = "services"
        ip_cidr_range = "10.20.0.0/20"
      }
    ]
  }

  # GKE Cluster
  cluster_name = "platform-cluster"
  node_pools = [
    {
      name         = "default-pool"
      machine_type = "e2-standard-4"
      min_count    = 2
      max_count    = 5
      disk_size_gb = 100
      disk_type    = "pd-ssd"
      preemptible  = false
      labels = {
        role = "general"
      }
      taints = []
    },
    {
      name         = "memory-pool"
      machine_type = "e2-highmem-4"
      min_count    = 0
      max_count    = 3
      disk_size_gb = 100
      disk_type    = "pd-ssd"
      preemptible  = true
      labels = {
        role = "memory-intensive"
      }
      taints = [
        {
          key    = "workload"
          value  = "memory"
          effect = "NO_SCHEDULE"
        }
      ]
    }
  ]

  # Cloud SQL
  enable_cloudsql        = true
  cloudsql_instance_name = "platform-db"
  cloudsql_version       = "POSTGRES_15"
  cloudsql_tier          = "db-custom-2-4096"
  cloudsql_disk_size     = 50
  cloudsql_databases     = ["app", "analytics"]

  # BigTable
  enable_bigtable        = true
  bigtable_instance_name = "platform-bt"
  bigtable_num_nodes     = 1
  bigtable_storage_type  = "SSD"
  bigtable_tables = [
    {
      name              = "events"
      column_family     = "cf1"
      gc_policy_mode    = "INTERSECTION"
      gc_policy_max_age = "168h" # 7 days
    }
  ]

  # BigQuery
  enable_bigquery = true
  bigquery_datasets = [
    {
      dataset_id  = "analytics"
      description = "Analytics data warehouse"
      location    = var.region
      labels = {
        team = "data"
      }
    }
  ]

  # IAM
  service_accounts = [
    {
      account_id   = "app-service"
      display_name = "Application Service Account"
      roles = [
        "roles/cloudsql.client",
        "roles/bigtable.user",
        "roles/bigquery.dataEditor"
      ]
    }
  ]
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

variable "zone" {
  description = "GCP Zone"
  type        = string
  default     = "us-central1-a"
}

output "cluster_name" {
  value = module.platform.cluster_name
}

output "cloudsql_connection" {
  value     = module.platform.cloudsql_connection_name
  sensitive = true
}

output "bigquery_datasets" {
  value = module.platform.bigquery_dataset_ids
}
