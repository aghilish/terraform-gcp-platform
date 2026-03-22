# Architecture

## Module Structure

```
terraform-gcp-platform/
├── main.tf              # Root module (composes all modules)
├── variables.tf         # Input variables
├── outputs.tf           # Output values
├── providers.tf         # Provider requirements
├── modules/
│   ├── network/         # VPC, Subnets, Cloud NAT
│   ├── gke/             # GKE Cluster and Node Pools
│   ├── cloudsql/        # Cloud SQL (PostgreSQL)
│   ├── bigtable/        # BigTable
│   ├── bigquery/        # BigQuery
│   └── iam/             # Service Accounts, Workload Identity
└── examples/
    ├── minimal/         # GKE only
    └── full-platform/   # All services
```

## Infrastructure Diagram

```
┌─────────────────────────────────────────────────────────────────────────┐
│                              GCP Project                                 │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  ┌────────────────────────────────────────────────────────────────────┐ │
│  │                         VPC Network                                 │ │
│  │                                                                     │ │
│  │  ┌──────────────────┐    ┌──────────────────┐                      │ │
│  │  │   GKE Subnet     │    │   Data Subnet    │                      │ │
│  │  │   10.0.0.0/20    │    │   10.1.0.0/20    │                      │ │
│  │  │                  │    │                  │                      │ │
│  │  │  Secondary:      │    │                  │                      │ │
│  │  │  - pods          │    │                  │                      │ │
│  │  │  - services      │    │                  │                      │ │
│  │  └────────┬─────────┘    └────────┬─────────┘                      │ │
│  │           │                       │                                 │ │
│  └───────────┼───────────────────────┼─────────────────────────────────┘ │
│              │                       │                                   │
│              ▼                       ▼                                   │
│  ┌──────────────────────┐  ┌──────────────────────┐                     │
│  │    GKE Cluster       │  │     Cloud SQL        │                     │
│  │  ┌────────────────┐  │  │    PostgreSQL        │                     │
│  │  │  Node Pool 1   │  │  │                      │                     │
│  │  │  (general)     │  │  └──────────────────────┘                     │
│  │  └────────────────┘  │                                               │
│  │  ┌────────────────┐  │  ┌──────────────────────┐                     │
│  │  │  Node Pool 2   │  │  │     BigTable         │                     │
│  │  │  (specialized) │  │  │                      │                     │
│  │  └────────────────┘  │  └──────────────────────┘                     │
│  └──────────────────────┘                                               │
│                            ┌──────────────────────┐                     │
│  ┌──────────────────────┐  │     BigQuery         │                     │
│  │    Cloud NAT         │  │     (Analytics)      │                     │
│  │  (egress for GKE)    │  └──────────────────────┘                     │
│  └──────────────────────┘                                               │
│                                                                          │
└─────────────────────────────────────────────────────────────────────────┘
```

## Module Dependencies

```
                    ┌─────────┐
                    │   IAM   │
                    └────┬────┘
                         │
         ┌───────────────┼───────────────┐
         │               │               │
         ▼               ▼               ▼
    ┌─────────┐    ┌─────────┐    ┌─────────┐
    │ Network │    │BigQuery │    │ (other) │
    └────┬────┘    └─────────┘    └─────────┘
         │
    ┌────┴────┬──────────────┐
    │         │              │
    ▼         ▼              ▼
┌─────────┐ ┌─────────┐ ┌─────────┐
│   GKE   │ │CloudSQL │ │BigTable │
└─────────┘ └─────────┘ └─────────┘
```

## Key Design Decisions

### Private GKE Cluster

- Nodes have no public IPs
- Cloud NAT provides egress connectivity
- Master authorized networks restrict API access
- Workload Identity for secure GCP API access

### VPC Design

- Separate subnets for compute and data workloads
- Secondary IP ranges for GKE pods/services
- Private Google Access enabled
- Cloud NAT for outbound internet access

### Security

- Workload Identity instead of node service accounts
- Private Service Connect for managed services
- Shielded nodes with Secure Boot
- Network policies with Calico
