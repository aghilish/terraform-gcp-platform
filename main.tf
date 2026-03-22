# Terraform GCP Platform
# Root module that composes all infrastructure modules

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
    google-beta = {
      source  = "hashicorp/google-beta"
      version = "~> 5.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.25"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.12"
    }
  }

  # Uncomment for remote state storage
  # backend "gcs" {
  #   bucket = "my-terraform-state"
  #   prefix = "terraform/state"
  # }
}

# Configure the Google Provider
provider "google" {
  project = var.project_id
  region  = var.region
}

provider "google-beta" {
  project = var.project_id
  region  = var.region
}

# VPC Network
module "network" {
  source = "./modules/network"

  project_id   = var.project_id
  region       = var.region
  environment  = var.environment
  network_name = var.network_name

  # Subnet configuration
  subnets = var.subnets

  # Secondary ranges for GKE
  secondary_ranges = var.secondary_ranges

  # Enable Cloud NAT for private GKE nodes
  enable_cloud_nat = var.enable_cloud_nat
}

# GKE Cluster
module "gke" {
  source = "./modules/gke"

  project_id   = var.project_id
  region       = var.region
  environment  = var.environment
  cluster_name = var.cluster_name

  # Network configuration
  network    = module.network.network_name
  subnetwork = module.network.subnet_names[0]

  # Pod and service IP ranges
  pods_range_name     = "pods"
  services_range_name = "services"

  # Node pool configuration
  node_pools = var.node_pools

  # Cluster features
  enable_private_nodes    = var.enable_private_nodes
  enable_workload_identity = true

  depends_on = [module.network]
}

# Cloud SQL (PostgreSQL)
module "cloudsql" {
  source = "./modules/cloudsql"
  count  = var.enable_cloudsql ? 1 : 0

  project_id    = var.project_id
  region        = var.region
  environment   = var.environment
  instance_name = var.cloudsql_instance_name

  # Database configuration
  database_version = var.cloudsql_version
  tier             = var.cloudsql_tier
  disk_size        = var.cloudsql_disk_size

  # Network
  network = module.network.network_id

  # Databases and users
  databases = var.cloudsql_databases
  users     = var.cloudsql_users

  depends_on = [module.network]
}

# BigTable
module "bigtable" {
  source = "./modules/bigtable"
  count  = var.enable_bigtable ? 1 : 0

  project_id    = var.project_id
  zone          = var.zone
  environment   = var.environment
  instance_name = var.bigtable_instance_name

  # Cluster configuration
  num_nodes    = var.bigtable_num_nodes
  storage_type = var.bigtable_storage_type

  # Tables
  tables = var.bigtable_tables
}

# BigQuery
module "bigquery" {
  source = "./modules/bigquery"
  count  = var.enable_bigquery ? 1 : 0

  project_id  = var.project_id
  region      = var.region
  environment = var.environment

  # Datasets
  datasets = var.bigquery_datasets
}

# IAM
module "iam" {
  source = "./modules/iam"

  project_id  = var.project_id
  environment = var.environment

  # Service accounts
  service_accounts = var.service_accounts

  # Workload Identity bindings for GKE
  workload_identity_bindings = var.workload_identity_bindings
}

# Kubernetes provider configuration (for Helm deployments)
data "google_client_config" "default" {}

provider "kubernetes" {
  host                   = "https://${module.gke.cluster_endpoint}"
  token                  = data.google_client_config.default.access_token
  cluster_ca_certificate = base64decode(module.gke.cluster_ca_certificate)
}

provider "helm" {
  kubernetes {
    host                   = "https://${module.gke.cluster_endpoint}"
    token                  = data.google_client_config.default.access_token
    cluster_ca_certificate = base64decode(module.gke.cluster_ca_certificate)
  }
}
