# BigQuery Module - Datasets and Tables

# BigQuery Datasets
resource "google_bigquery_dataset" "datasets" {
  for_each = { for d in var.datasets : d.dataset_id => d }

  dataset_id  = "${each.value.dataset_id}_${var.environment}"
  project     = var.project_id
  location    = each.value.location
  description = each.value.description

  default_table_expiration_ms     = var.default_table_expiration_ms
  default_partition_expiration_ms = var.default_partition_expiration_ms

  labels = merge(
    {
      environment = var.environment
      managed_by  = "terraform"
    },
    each.value.labels
  )

  access {
    role          = "OWNER"
    special_group = "projectOwners"
  }

  access {
    role          = "READER"
    special_group = "projectReaders"
  }

  access {
    role          = "WRITER"
    special_group = "projectWriters"
  }
}
