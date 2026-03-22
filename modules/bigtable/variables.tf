# BigTable Module Variables

variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "zone" {
  description = "GCP Zone"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "instance_name" {
  description = "BigTable instance name"
  type        = string
}

variable "num_nodes" {
  description = "Number of nodes"
  type        = number
  default     = 1
}

variable "storage_type" {
  description = "Storage type (SSD or HDD)"
  type        = string
  default     = "SSD"
}

variable "deletion_protection" {
  description = "Enable deletion protection"
  type        = bool
  default     = true
}

variable "tables" {
  description = "List of tables to create"
  type = list(object({
    name              = string
    column_family     = string
    gc_policy_mode    = string
    gc_policy_max_age = string
  }))
  default = []
}
