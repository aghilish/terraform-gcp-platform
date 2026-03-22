# BigQuery Module Variables

variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "region" {
  description = "GCP Region"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "datasets" {
  description = "List of BigQuery datasets"
  type = list(object({
    dataset_id  = string
    description = string
    location    = string
    labels      = map(string)
  }))
  default = []
}

variable "default_table_expiration_ms" {
  description = "Default table expiration in milliseconds"
  type        = number
  default     = null
}

variable "default_partition_expiration_ms" {
  description = "Default partition expiration in milliseconds"
  type        = number
  default     = null
}
