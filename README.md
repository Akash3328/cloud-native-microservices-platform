# Cloud Native Microservices Platform

<div align="center">

[![AWS EKS](https://img.shields.io/badge/AWS-EKS-FF9900?style=for-the-badge&logo=amazon-aws&logoColor=white)](https://aws.amazon.com/eks/)
[![Terraform](https://img.shields.io/badge/Terraform-IaC-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Docker](https://img.shields.io/badge/Docker-Containers-2496ED?style=for-the-badge&logo=docker&logoColor=white)](https://www.docker.com/)
[![Kubernetes](https://img.shields.io/badge/Kubernetes-Orchestration-326CE5?style=for-the-badge&logo=kubernetes&logoColor=white)](https://kubernetes.io/)
[![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-CI-2088FF?style=for-the-badge&logo=github-actions&logoColor=white)](https://github.com/features/actions)
[![ArgoCD](https://img.shields.io/badge/ArgoCD-GitOps-EF7B4D?style=for-the-badge&logo=argo&logoColor=white)](https://argoproj.github.io/cd/)

**End-to-end DevOps implementation for a polyglot microservices platform on AWS EKS.**  
Terraform · Docker · Kubernetes · GitHub Actions · ArgoCD

</div>

---

## Architecture

![Architecture](docs/architecture.svg)

> Full pipeline: Developer pushes code → GitHub Actions runs CI → Docker images pushed to ECR → ArgoCD detects Git changes → Syncs to EKS cluster

---

## What This Project Demonstrates

This is a **platform engineering project** — it shows how a DevOps engineer provisions, secures, and automates a production-grade Kubernetes workload on AWS from infrastructure to deployment.

| Discipline | Implementation |
|---|---|
| **Infrastructure as Code** | Terraform modules for VPC, EKS, ECR, S3 backend, DynamoDB locking |
| **Containerization** | Multi-stage Dockerfiles for Go, Java, Python services |
| **Container Orchestration** | Kubernetes Deployments, Services, Ingress, Namespaces |
| **CI Pipeline** | GitHub Actions — Terraform validate/plan on PR, Docker build + ECR push on merge |
| **CD / GitOps** | ArgoCD pull-based delivery — desired state tracked in Git |
| **Networking** | VPC with public/private subnets, NAT Gateway, ALB Ingress, Route53 |
| **State Management** | Terraform remote state in S3 with DynamoDB atomic locking |
| **Security** | IAM IRSA, no hardcoded credentials, private subnets for EKS nodes |

---

## Repository Structure

```
cloud-native-microservices-platform/
│
├── infrastructure/                  # Terraform IaC — all AWS resources
│   ├── bootstrap/
│   │   └── s3-backend/              # S3 bucket + DynamoDB for remote state
│   │       ├── main.tf
│   │       ├── variables.tf
│   │       └── outputs.tf
│   ├── modules/
│   │   ├── vpc/                     # VPC, public/private subnets, NAT, IGW
│   │   │   ├── main.tf
│   │   │   ├── variables.tf
│   │   │   └── outputs.tf
│   │   ├── eks/                     # EKS cluster, node groups, IAM roles
│   │   │   ├── main.tf
│   │   │   ├── variables.tf
│   │   │   └── outputs.tf
│   │   └── ecr/                     # ECR repositories per service
│   │       ├── main.tf
│   │       └── variables.tf
│   └── environments/
│       └── dev/                     # Dev environment — wires all modules
│           ├── main.tf
│           ├── backend.tf           # Remote state config
│           ├── variables.tf
│           └── terraform.tfvars.example
│
├── dockerfiles/                     # Custom Dockerfiles per service
│   ├── product-catalog/             # Go — multi-stage, ~20MB final image
│   ├── ad-service/                  # Java — Gradle + JRE runtime
│   ├── recommendation-service/      # Python — slim, layer-cached
│   └── frontend/
│
├── kubernetes/                      # Kubernetes manifests
│   ├── namespaces/                  # Namespace definitions
│   ├── deployments/                 # Service deployments
│   ├── services/                    # ClusterIP/LoadBalancer services
│   ├── ingress/                     # ALB Ingress with annotations
│   └── configmaps/
│
├── gitops/                          # ArgoCD GitOps definitions
│   └── argocd/
│       ├── projects/                # AppProject CRD
│       └── applications/            # Application CRDs pointing to kubernetes/
│
├── .github/
│   └── workflows/
│       ├── terraform-plan.yml       # CI: validate + plan on PR
│       ├── terraform-apply.yml      # CD: apply on merge to main
│       └── docker-build-push.yml    # CI: build + push to ECR
│
├── scripts/
│   ├── bootstrap-cluster.sh         # ArgoCD install + initial setup
│   ├── ecr-login.sh                 # ECR authentication helper
│   └── update-kubeconfig.sh         # EKS kubeconfig setup
│
└── docs/
    ├── architecture.svg             # Full pipeline diagram
    ├── setup-guide.md               # Environment setup + tool versions
    ├── decisions.md                 # Design decisions and trade-off reasoning
    └── decisions/
        ├── ADR-001-two-repo-strategy.md
        ├── ADR-002-argocd-vs-flux.md
        └── ADR-003-eks-vs-ecs.md
```

---

## Application

The platform deploys the **OpenTelemetry Astronomy Shop** — a production-grade, polyglot microservices application maintained by the [OpenTelemetry Authors](https://github.com/open-telemetry/opentelemetry-demo) (Apache 2.0).

It was selected specifically because it mirrors real enterprise environments:
- **Multiple languages** in one system (Go, Java, Python, TypeScript, Rust, C++, .NET, Ruby, PHP, Kotlin, Elixir)
- **Multiple communication protocols** (gRPC, HTTP, Kafka events)
- **26 services** with real inter-service dependencies — not a toy app

> The DevOps work in this repository — Terraform, Dockerfiles, Kubernetes manifests, CI/CD pipelines, and GitOps configuration — is entirely original.

### Core Services

| Service | Language | Protocol | Purpose |
|---|---|---|---|
| `frontend` | TypeScript / Next.js | HTTP | Web storefront UI |
| `frontend-proxy` | Envoy | HTTP | Reverse proxy, traffic routing |
| `product-catalog` | Go | gRPC | Product listings and search |
| `ad-service` | Java | gRPC | Contextual advertisement serving |
| `recommendation` | Python | gRPC | Product recommendation engine |
| `cart` | .NET | gRPC | Shopping cart (backed by Valkey) |
| `checkout` | Go | gRPC | Checkout orchestration workflow |
| `payment` | TypeScript | gRPC | Payment processing |
| `shipping` | Rust | gRPC | Shipping cost calculation |
| `email` | Ruby | HTTP | Order notification emails |
| `currency` | C++ | gRPC | Real-time currency conversion |
| `kafka` | Java | Kafka | Event streaming backbone |
| `fraud-detection` | Kotlin | Kafka | Fraudulent order detection |
| `accounting` | .NET | Kafka | Order accounting consumer |

---

## Infrastructure Deep Dive

### Two-Repository Strategy

This project uses a **two-repo GitOps model**:

| Repository | Owns | Why Separate |
|---|---|---|
| `cloud-native-microservices-platform` *(this repo)* | Terraform, K8s manifests, ArgoCD config | Platform team — different access controls, approval process |
| `opentelemetry-demo` *(application fork)* | Source code, Dockerfiles, app-level CI | Application team — different release cadence |

**Why this matters:** ArgoCD watches the platform repo for K8s manifest changes. If application source code and deployment manifests lived in the same repo, every code commit would trigger an unnecessary ArgoCD sync evaluation. The separation also ensures Terraform state and cluster credentials are never co-located with application code.

---

### Terraform Remote State

```
Developer A          Developer B
     │                    │
     ▼                    ▼
terraform apply      terraform apply
     │                    │
     ▼                    ▼
  S3 Bucket ◄──── DynamoDB Lock Table
  (state file)     (atomic locking)

  One apply wins. The other waits.
```

**Without DynamoDB locking:** Two simultaneous `terraform apply` operations would both read the same state file, make different changes, and write back — corrupting the state. DynamoDB provides an atomic lock that blocks the second apply until the first completes.

**S3 versioning** is enabled — if a bad apply corrupts the state file, any previous version can be recovered instantly.

---

### VPC and Networking Design

```
                    Internet
                       │
              Internet Gateway
                       │
          ┌────────────┴────────────┐
          │      Public Subnets      │
          │   10.0.1.0/24  (AZ-a)   │
          │   10.0.2.0/24  (AZ-b)   │
          │   ALB · NAT Gateway      │
          └────────────┬────────────┘
                       │  (NAT for outbound egress)
          ┌────────────┴────────────┐
          │      Private Subnets     │
          │  10.0.10.0/24  (AZ-a)   │
          │  10.0.11.0/24  (AZ-b)   │
          │    EKS Node Groups       │
          │    All microservice pods │
          └─────────────────────────┘
```

**Key decisions:**
- EKS nodes run in **private subnets** — no direct inbound internet access
- One **NAT Gateway per AZ** — if one AZ fails, nodes in the other AZ still reach the internet
- Public subnets tagged `kubernetes.io/role/elb=1` — required for the ALB Ingress Controller to discover and provision load balancers automatically
- Private subnets tagged `kubernetes.io/role/internal-elb=1` — for internal load balancers

---

### Why ALB Ingress Over Individual LoadBalancers

| Approach | Monthly Cost | Management overhead |
|---|---|---|
| 1 `LoadBalancer` Service per microservice | ~$18 × 14 = **$252/month** | 14 separate load balancers |
| 1 ALB with Ingress routing rules | **~$18/month total** | 1 load balancer, routing rules in YAML |

The ALB Ingress Controller reads Kubernetes `Ingress` resources and configures a single AWS Application Load Balancer with path-based and host-based routing — one resource for all services.

---

### Why ArgoCD Over Jenkins for Continuous Delivery

| | Jenkins (Push-based) | ArgoCD (Pull-based) |
|---|---|---|
| **Cluster access** | Jenkins needs cluster credentials stored externally | ArgoCD runs inside the cluster |
| **Security** | Credentials live in Jenkins — another system to secure | Credentials never leave the cluster boundary |
| **Drift detection** | Manual or scripted checks | Automatic — detects and auto-corrects drift |
| **Rollback** | Re-trigger pipeline with old image tag | `git revert` → ArgoCD syncs automatically |
| **Audit trail** | Jenkins build logs | Git commit history is the audit trail |

---

## CI/CD Pipeline

```
Developer pushes code
        │
        ▼
  Pull Request opened
        │
        ▼
  GitHub Actions CI
  ├── terraform fmt --check
  ├── terraform validate
  ├── terraform plan (dry run, no apply)
  └── docker build (smoke test)
        │
        ▼
  PR approved + merged to main
        │
        ▼
  GitHub Actions CD
  ├── docker build (multi-stage)
  ├── docker push → ECR
  └── update image tag in kubernetes/
        │
        ▼
  ArgoCD detects Git change
        │
        ▼
  ArgoCD syncs to EKS cluster
  ├── kubectl apply deployments/
  ├── kubectl apply services/
  └── kubectl apply ingress/
        │
        ▼
  Application live · ALB → Route53 → Users
```

---

## Multi-Stage Docker Builds

Build tools (Go compiler, Gradle, pip) are only needed at build time — not runtime. Multi-stage builds exclude them from the final image entirely.

| Service | Language | Single-stage | Multi-stage | Reduction |
|---|---|---|---|---|
| `product-catalog` | Go | ~800MB | ~20MB | **97.5%** |
| `ad-service` | Java | ~600MB | ~180MB | **70%** |
| `recommendation` | Python | ~1GB | ~130MB | **87%** |

### Layer Caching Strategy

Dependency files are copied before source code in every Dockerfile:

```dockerfile
# Correct order — dependencies cached separately from source
COPY go.mod go.sum ./
RUN go mod download        # cached if go.mod unchanged

COPY . .
RUN go build               # only re-runs when source changes
```

On a code change with no dependency change, build time drops from ~3 minutes to ~15 seconds.

---

## Setup Guide

See [`docs/setup-guide.md`](docs/setup-guide.md) for the complete environment setup.

### Prerequisites

| Tool | Version | Purpose |
|---|---|---|
| AWS CLI | 2.x | AWS authentication |
| Terraform | ≥ 1.7.0 | Infrastructure provisioning |
| kubectl | ≥ 1.29 | Kubernetes CLI |
| Docker | 24.x | Container builds |
| Helm | 3.x | Kubernetes package manager |

### Quick Start

```bash
# 1. Bootstrap remote state (run once)
cd infrastructure/bootstrap/s3-backend
terraform init
terraform apply

# 2. Provision VPC + EKS
cd infrastructure/environments/dev
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values
terraform init
terraform plan
terraform apply

# 3. Configure kubectl
aws eks update-kubeconfig --name otel-demo-dev --region us-east-1

# 4. Install ArgoCD
kubectl create namespace argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# 5. Apply GitOps manifests — ArgoCD syncs everything from here
kubectl apply -f gitops/argocd/projects/
kubectl apply -f gitops/argocd/applications/
```

> `terraform.tfvars` is in `.gitignore` — never commit AWS credentials or account IDs.

---

## Design Decisions

Full reasoning in [`docs/decisions.md`](docs/decisions.md) and Architecture Decision Records in [`docs/decisions/`](docs/decisions/).

| Decision | Choice | Alternative | Reason |
|---|---|---|---|
| Cluster | EKS | ECS | Kubernetes API is portable; ECS is AWS-proprietary |
| CD tool | ArgoCD | Jenkins CD | Pull-based; cluster creds never leave the cluster |
| State backend | S3 + DynamoDB | Local state | Prevents race conditions; enables team collaboration |
| Load balancing | ALB Ingress | Per-service LB | ~$18/month vs ~$252/month for 14 services |
| Docker builds | Multi-stage | Single-stage | Up to 97% smaller images; reduced attack surface |
| Networking | Public/private split | All public | EKS nodes have no direct internet exposure |
| Registry | ECR | Docker Hub | No egress cost pulling to EKS; IAM-native auth |

---

## Security

- AWS credentials are **never hardcoded** — configured via `aws configure` or GitHub Actions secrets
- `terraform.tfvars` and `*.pem` files excluded via `.gitignore`
- EKS nodes run in **private subnets** — no direct inbound internet exposure
- **IAM IRSA** (Roles for Service Accounts) gives pods granular AWS permissions without node-level IAM keys
- Two-repo strategy ensures Terraform state is never co-located with application source code

---

## License

The OpenTelemetry Demo application used as the workload is licensed under [Apache 2.0](https://github.com/open-telemetry/opentelemetry-demo/blob/main/LICENSE) by the OpenTelemetry Authors.

The DevOps platform code in this repository (Terraform, Kubernetes manifests, CI/CD workflows, GitOps configuration) is original work.

---

<div align="center">

Built by [Akash](https://github.com/Akash3328) · AWS Community Builder · DevOps Engineer

</div>