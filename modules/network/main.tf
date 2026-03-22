# Network Module - VPC, Subnets, Cloud NAT

# VPC Network
resource "google_compute_network" "vpc" {
  name                            = "${var.network_name}-${var.environment}"
  project                         = var.project_id
  auto_create_subnetworks         = false
  routing_mode                    = "REGIONAL"
  delete_default_routes_on_create = false
}

# Subnets
resource "google_compute_subnetwork" "subnets" {
  for_each = { for s in var.subnets : s.name => s }

  name          = "${each.value.name}-${var.environment}"
  project       = var.project_id
  region        = each.value.region
  network       = google_compute_network.vpc.id
  ip_cidr_range = each.value.ip_cidr_range

  # Secondary IP ranges for GKE
  dynamic "secondary_ip_range" {
    for_each = lookup(var.secondary_ranges, each.value.name, [])
    content {
      range_name    = secondary_ip_range.value.range_name
      ip_cidr_range = secondary_ip_range.value.ip_cidr_range
    }
  }

  private_ip_google_access = true
}

# Cloud Router (required for Cloud NAT)
resource "google_compute_router" "router" {
  count = var.enable_cloud_nat ? 1 : 0

  name    = "${var.network_name}-router-${var.environment}"
  project = var.project_id
  region  = var.region
  network = google_compute_network.vpc.id
}

# Cloud NAT for private GKE nodes
resource "google_compute_router_nat" "nat" {
  count = var.enable_cloud_nat ? 1 : 0

  name                               = "${var.network_name}-nat-${var.environment}"
  project                            = var.project_id
  router                             = google_compute_router.router[0].name
  region                             = var.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}

# Firewall rule for internal communication
resource "google_compute_firewall" "internal" {
  name    = "${var.network_name}-allow-internal-${var.environment}"
  project = var.project_id
  network = google_compute_network.vpc.name

  allow {
    protocol = "icmp"
  }

  allow {
    protocol = "tcp"
    ports    = ["0-65535"]
  }

  allow {
    protocol = "udp"
    ports    = ["0-65535"]
  }

  source_ranges = [for s in var.subnets : s.ip_cidr_range]
}

# Firewall rule for health checks
resource "google_compute_firewall" "health_checks" {
  name    = "${var.network_name}-allow-health-checks-${var.environment}"
  project = var.project_id
  network = google_compute_network.vpc.name

  allow {
    protocol = "tcp"
  }

  # Google health check ranges
  source_ranges = ["35.191.0.0/16", "130.211.0.0/22"]
}
