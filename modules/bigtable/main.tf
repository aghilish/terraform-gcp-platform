# BigTable Module - Instance, Clusters, and Tables

# BigTable Instance
resource "google_bigtable_instance" "instance" {
  name    = "${var.instance_name}-${var.environment}"
  project = var.project_id

  cluster {
    cluster_id   = "${var.instance_name}-${var.environment}-cluster"
    zone         = var.zone
    num_nodes    = var.num_nodes
    storage_type = var.storage_type
  }

  deletion_protection = var.deletion_protection

  labels = {
    environment = var.environment
    managed_by  = "terraform"
  }
}

# BigTable Tables
resource "google_bigtable_table" "tables" {
  for_each = { for t in var.tables : t.name => t }

  name          = each.value.name
  instance_name = google_bigtable_instance.instance.name
  project       = var.project_id

  column_family {
    family = each.value.column_family
  }

  lifecycle {
    prevent_destroy = false
  }
}

# Garbage Collection Policies
resource "google_bigtable_gc_policy" "gc_policies" {
  for_each = { for t in var.tables : t.name => t if t.gc_policy_mode != "" }

  instance_name = google_bigtable_instance.instance.name
  table         = google_bigtable_table.tables[each.key].name
  column_family = each.value.column_family
  project       = var.project_id

  mode = each.value.gc_policy_mode

  dynamic "max_age" {
    for_each = each.value.gc_policy_max_age != "" ? [1] : []
    content {
      duration = each.value.gc_policy_max_age
    }
  }
}
