# Cloud SQL Module - PostgreSQL Instance

resource "random_id" "db_name_suffix" {
  byte_length = 4
}

# Cloud SQL Instance
resource "google_sql_database_instance" "instance" {
  name             = "${var.instance_name}-${var.environment}-${random_id.db_name_suffix.hex}"
  project          = var.project_id
  region           = var.region
  database_version = var.database_version

  settings {
    tier              = var.tier
    availability_type = var.availability_type
    disk_size         = var.disk_size
    disk_type         = var.disk_type
    disk_autoresize   = var.disk_autoresize

    # Backup configuration
    backup_configuration {
      enabled                        = true
      start_time                     = "03:00"
      point_in_time_recovery_enabled = var.point_in_time_recovery
      backup_retention_settings {
        retained_backups = var.backup_retention_days
      }
    }

    # IP configuration
    ip_configuration {
      ipv4_enabled    = false
      private_network = var.network
      require_ssl     = var.require_ssl
    }

    # Maintenance window
    maintenance_window {
      day          = 7  # Sunday
      hour         = 3
      update_track = "stable"
    }

    # Insights
    insights_config {
      query_insights_enabled  = true
      query_plans_per_minute  = 5
      query_string_length     = 1024
      record_application_tags = true
      record_client_address   = true
    }

    # Database flags
    dynamic "database_flags" {
      for_each = var.database_flags
      content {
        name  = database_flags.value.name
        value = database_flags.value.value
      }
    }

    user_labels = {
      environment = var.environment
      managed_by  = "terraform"
    }
  }

  deletion_protection = var.deletion_protection

  lifecycle {
    prevent_destroy = false
  }
}

# Databases
resource "google_sql_database" "databases" {
  for_each = toset(var.databases)

  name     = each.value
  project  = var.project_id
  instance = google_sql_database_instance.instance.name
}

# Users
resource "google_sql_user" "users" {
  for_each = { for u in var.users : u.name => u }

  name     = each.value.name
  password = each.value.password
  project  = var.project_id
  instance = google_sql_database_instance.instance.name
}
