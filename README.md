# Terraform GCP Platform

Modular Terraform configuration for provisioning GCP infrastructure including GKE, Cloud SQL, BigTable, and BigQuery.

## Features

- **GKE Cluster** - Private cluster with multiple node pools, autoscaling, and Workload Identity
- **Cloud SQL** - PostgreSQL with private networking and automatic backups
- **BigTable** - NoSQL database with configurable tables and GC policies
- **BigQuery** - Data warehouse with dataset management
- **VPC Networking** - Custom VPC with subnets, Cloud NAT, and firewall rules
- **IAM** - Service accounts with Workload Identity bindings

## Architecture

```
┌────────────────────────────────────────────────────┐
│                    VPC Network                      │
│  ┌─────────────────┐    ┌─────────────────┐        │
│  │   GKE Subnet    │    │   Data Subnet   │        │
│  │   + Pod CIDR    │    │                 │        │
│  │   + Svc CIDR    │    │                 │        │
│  └────────┬────────┘    └────────┬────────┘        │
│           │                      │                  │
│           ▼                      ▼                  │
│  ┌─────────────────┐    ┌─────────────────┐        │
│  │   GKE Cluster   │    │   Cloud SQL     │        │
│  │   (Private)     │    │   (PostgreSQL)  │        │
│  └─────────────────┘    └─────────────────┘        │
│                                                     │
│  ┌─────────────────┐    ┌─────────────────┐        │
│  │    BigTable     │    │    BigQuery     │        │
│  └─────────────────┘    └─────────────────┘        │
└────────────────────────────────────────────────────┘
```

## Quick Start

### Prerequisites

- Terraform >= 1.5.0
- GCP Project with billing enabled
- `gcloud` CLI authenticated

### Basic Usage

```hcl
module "platform" {
  source = "github.com/aghilish/terraform-gcp-platform"

  project_id  = "my-project"
  region      = "us-central1"
  environment = "dev"

  # Network
  network_name = "main-vpc"

  # GKE
  cluster_name = "main-cluster"
  node_pools = [
    {
      name         = "default-pool"
      machine_type = "e2-standard-4"
      min_count    = 1
      max_count    = 5
      disk_size_gb = 100
      disk_type    = "pd-ssd"
      preemptible  = false
      labels       = {}
      taints       = []
    }
  ]
}
```

### Deploy

```bash
# Initialize
terraform init

# Plan
terraform plan -var="project_id=my-project"

# Apply
terraform apply -var="project_id=my-project"

# Get kubectl credentials
$(terraform output -raw get_credentials_command)
```

## Module Reference

### Inputs

| Variable | Description | Type | Default |
|----------|-------------|------|---------|
| `project_id` | GCP Project ID | string | - |
| `region` | GCP Region | string | `us-central1` |
| `environment` | Environment name | string | `dev` |
| `cluster_name` | GKE cluster name | string | `main-cluster` |
| `enable_cloudsql` | Deploy Cloud SQL | bool | `false` |
| `enable_bigtable` | Deploy BigTable | bool | `false` |
| `enable_bigquery` | Deploy BigQuery | bool | `false` |

See [variables.tf](variables.tf) for complete list.

### Outputs

| Output | Description |
|--------|-------------|
| `cluster_name` | GKE cluster name |
| `cluster_endpoint` | GKE API endpoint |
| `cloudsql_connection_name` | Cloud SQL connection string |
| `get_credentials_command` | gcloud command for kubectl |

## Examples

### Minimal (GKE Only)

```bash
cd examples/minimal
terraform init
terraform apply -var="project_id=my-project"
```

### Full Platform

```bash
cd examples/full-platform
terraform init
terraform apply -var="project_id=my-project"
```

## Module Structure

```
modules/
├── network/     # VPC, Subnets, Cloud NAT, Firewall
├── gke/         # GKE Cluster, Node Pools
├── cloudsql/    # Cloud SQL PostgreSQL
├── bigtable/    # BigTable Instance, Tables
├── bigquery/    # BigQuery Datasets
└── iam/         # Service Accounts, Workload Identity
```

## Security Best Practices

- **Private GKE nodes** - No public IPs, egress via Cloud NAT
- **Workload Identity** - Secure GCP API access from pods
- **Shielded nodes** - Secure Boot and integrity monitoring
- **Network policies** - Calico for pod-level firewall rules
- **Private Cloud SQL** - No public IP, VPC-only access

## License

MIT License - See [LICENSE](LICENSE) for details.
