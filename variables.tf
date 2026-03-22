# Input Variables for GCP Platform

# Project Configuration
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

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

# Network Configuration
variable "network_name" {
  description = "Name of the VPC network"
  type        = string
  default     = "main-vpc"
}

variable "subnets" {
  description = "List of subnets to create"
  type = list(object({
    name          = string
    ip_cidr_range = string
    region        = string
  }))
  default = [
    {
      name          = "gke-subnet"
      ip_cidr_range = "10.0.0.0/20"
      region        = "us-central1"
    }
  ]
}

variable "secondary_ranges" {
  description = "Secondary IP ranges for GKE pods and services"
  type = map(list(object({
    range_name    = string
    ip_cidr_range = string
  })))
  default = {
    "gke-subnet" = [
      {
        range_name    = "pods"
        ip_cidr_range = "10.1.0.0/16"
      },
      {
        range_name    = "services"
        ip_cidr_range = "10.2.0.0/20"
      }
    ]
  }
}

variable "enable_cloud_nat" {
  description = "Enable Cloud NAT for private GKE nodes"
  type        = bool
  default     = true
}

# GKE Configuration
variable "cluster_name" {
  description = "Name of the GKE cluster"
  type        = string
  default     = "main-cluster"
}

variable "node_pools" {
  description = "List of node pools to create"
  type = list(object({
    name         = string
    machine_type = string
    min_count    = number
    max_count    = number
    disk_size_gb = number
    disk_type    = string
    preemptible  = bool
    labels       = map(string)
    taints = list(object({
      key    = string
      value  = string
      effect = string
    }))
  }))
  default = [
    {
      name         = "default-pool"
      machine_type = "e2-standard-4"
      min_count    = 1
      max_count    = 3
      disk_size_gb = 100
      disk_type    = "pd-standard"
      preemptible  = false
      labels       = {}
      taints       = []
    }
  ]
}

variable "enable_private_nodes" {
  description = "Enable private nodes for GKE"
  type        = bool
  default     = true
}

# Cloud SQL Configuration
variable "enable_cloudsql" {
  description = "Enable Cloud SQL deployment"
  type        = bool
  default     = false
}

variable "cloudsql_instance_name" {
  description = "Cloud SQL instance name"
  type        = string
  default     = "main-db"
}

variable "cloudsql_version" {
  description = "Cloud SQL database version"
  type        = string
  default     = "POSTGRES_15"
}

variable "cloudsql_tier" {
  description = "Cloud SQL machine tier"
  type        = string
  default     = "db-f1-micro"
}

variable "cloudsql_disk_size" {
  description = "Cloud SQL disk size in GB"
  type        = number
  default     = 10
}

variable "cloudsql_databases" {
  description = "List of databases to create"
  type        = list(string)
  default     = ["app"]
}

variable "cloudsql_users" {
  description = "List of database users"
  type = list(object({
    name     = string
    password = string
  }))
  default  = []
  sensitive = true
}

# BigTable Configuration
variable "enable_bigtable" {
  description = "Enable BigTable deployment"
  type        = bool
  default     = false
}

variable "bigtable_instance_name" {
  description = "BigTable instance name"
  type        = string
  default     = "main-bigtable"
}

variable "bigtable_num_nodes" {
  description = "Number of BigTable nodes"
  type        = number
  default     = 1
}

variable "bigtable_storage_type" {
  description = "BigTable storage type (SSD or HDD)"
  type        = string
  default     = "SSD"
}

variable "bigtable_tables" {
  description = "List of BigTable tables to create"
  type = list(object({
    name           = string
    column_family  = string
    gc_policy_mode = string
    gc_policy_max_age = string
  }))
  default = []
}

# BigQuery Configuration
variable "enable_bigquery" {
  description = "Enable BigQuery deployment"
  type        = bool
  default     = false
}

variable "bigquery_datasets" {
  description = "List of BigQuery datasets"
  type = list(object({
    dataset_id  = string
    description = string
    location    = string
    labels      = map(string)
  }))
  default = []
}

# IAM Configuration
variable "service_accounts" {
  description = "Service accounts to create"
  type = list(object({
    account_id   = string
    display_name = string
    roles        = list(string)
  }))
  default = []
}

variable "workload_identity_bindings" {
  description = "Workload Identity bindings for GKE service accounts"
  type = list(object({
    service_account_email = string
    namespace             = string
    k8s_service_account   = string
  }))
  default = []
}
