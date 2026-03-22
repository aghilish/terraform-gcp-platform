# IAM Module Variables

variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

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
  description = "Workload Identity bindings"
  type = list(object({
    service_account_email = string
    namespace             = string
    k8s_service_account   = string
  }))
  default = []
}
