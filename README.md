# InfraWatch — 3-Tier OCI Cloud Platform & DevOps Portfolio

A containerized Node.js & Express infrastructure status dashboard (`InfraWatch`) deployed onto a secure, **3-tier Oracle Cloud Infrastructure (OCI)** production stack using **Terraform**, **Docker Compose**, **GitHub Actions**, and **Cloudflare DNS**—validated with an end-to-end **Destroy → Recreate → Recover** disaster recovery drill.

## Key Capabilities

- **Live Multi-Database Health Monitoring:** Real-time `/health` endpoint verifying live connectivity across **MySQL 8.4**, **PostgreSQL 16**, and **MongoDB 7**, plus host telemetry via `/api/system`.
- **3-Tier Private Cloud Architecture (IaC):** 31 Terraform-managed OCI resources (`ap-singapore-1`) isolating compute and data layers inside private subnets with zero public IPs.
- **Least-Privilege Network Security:** Zero-ingress default Security List with chained OCI Network Security Groups (NSGs) enforcing strict tier-to-tier traffic rules.
- **Multi-Environment CI/CD Pipeline:** Single GitHub Actions workflow deploying to both single-VM `dev` and 3-tier private `prod` via Bastion `ProxyJump`, protected by isolated Environment secrets and a manual production approval gate.
- **Verified Disaster Recovery:** Proven full-stack teardown (`terraform destroy`) and rebuild (`terraform apply`) with credential rotation and database backup restoration across all three database engines.

---

## Production Architecture (3-Tier OCI)

```mermaid
flowchart TB
    Internet(["Internet / Users"])
    CF["Cloudflare DNS<br/>prod.nazher.xyz"]
    Admin(["DevOps Engineer / GitHub Actions"])

    subgraph VCN["OCI Production VCN (10.1.0.0/16)"]
        IGW["Internet Gateway"]
        NAT["NAT Gateway<br/>(Outbound Updates & Docker Pulls)"]

        subgraph PubSub["Public Subnet (10.1.1.0/24)"]
            LB["OCI Flexible Load Balancer<br/>10 Mbps · /health Check<br/>(LB NSG: 80/443)"]
            Bastion["Bastion Jump Host<br/>infrawatch-prod-bastion<br/>(Bastion NSG: 22)"]
        end

        subgraph AppSub["Private App Subnet (10.1.2.0/24) — No Public IP"]
            App["App Server VM<br/>infrawatch-prod-app<br/>Node.js Container :3000<br/>(App NSG)"]
        end

        subgraph DataSub["Private Data Subnet (10.1.3.0/24) — No Public IP"]
            Data["Data Server VM<br/>infrawatch-prod-data<br/>MySQL 8.4 · Postgres 16 · MongoDB 7<br/>(Data NSG)"]
        end
    end

    Internet --> CF --> IGW --> LB
    LB -- "TCP 3000" --> App
    App -- "TCP 3306 / 5432 / 27017" --> Data
    Admin -- "SSH TCP 22" --> IGW --> Bastion
    Bastion -. "SSH ProxyJump :22" .-> App
    Bastion -. "SSH ProxyJump :22" .-> Data
    App -. "Outbound Only" .-> NAT
    Data -. "Outbound Only" .-> NAT
```

### Network Isolation Matrix (NSG Chaining)

All subnets use a zero-ingress Security List; traffic is explicitly permitted only between chained NSGs:

| Source | Destination | Port(s) | Purpose |
| :--- | :--- | :--- | :--- |
| Internet (`0.0.0.0/0`) | `LB NSG` | `80`, `443` | Public HTTP/HTTPS ingress |
| `LB NSG` | `App NSG` | `3000` | Load-balanced traffic & `/health` checks |
| `App NSG` | `Data NSG` | `3306`, `5432`, `27017` | MySQL, PostgreSQL, and MongoDB queries |
| Admin / CI Runner | `Bastion NSG` | `22` | Jump-host SSH entry |
| `Bastion NSG` | `App NSG`, `Data NSG` | `22` | Private-subnet SSH via `ProxyJump` |
| Private Subnets | NAT Gateway | Outbound | `cloud-init` packages & Docker Hub image pulls |

---

## Repository Structure

```text
.
├── .github/workflows/
│   └── deploy.yml                # Build, push, Bastion ProxyJump deploy & LB health checks
├── public/                       # Dashboard frontend (HTML, CSS, JS)
├── terraform/
│   ├── *.tf, cloud-init.sh       # Dev environment (single-VM stack + Cloudflare DNS)
│   └── prod/                     # Prod 3-tier IaC (31 resources)
│       ├── network.tf            # VCN, Public/App/Data subnets, IGW, NAT GW, route tables
│       ├── security.tf           # Zero-ingress Security List + 4 chained NSGs
│       ├── compute.tf            # Bastion, Private App & Private Data VMs + drift guards
│       ├── load_balancer.tf      # OCI Flexible LB, listener & /health backend set
│       ├── dns.tf                # Terraform-managed Cloudflare DNS record
│       ├── cloud-init-app.sh     # Automated Docker bootstrap for App VM
│       └── cloud-init-data.sh    # Automated Docker bootstrap for Data VM
├── Dockerfile                    # Multi-stage/slim Node.js container image
├── docker-compose.yml            # Local & Dev all-in-one stack
├── docker-compose.prod.yml       # Production App tier (Private App VM)
├── docker-compose.data.yml       # Production Data tier (Private Data VM)
├── server.js                     # Express server (/health & /api/system)
├── .env.example                  # Required environment variables template
└── .gitattributes                # Enforces LF line endings for shell, YAML & Terraform files
```

---

## API & Health Verification

| Endpoint | Description |
| :--- | :--- |
| `GET /` | Live InfraWatch status dashboard UI |
| `GET /health` | Live connectivity check against MySQL, PostgreSQL, and MongoDB (used by OCI LB & CI/CD) |
| `GET /api/system` | Hostname, OS platform, uptime, Node.js version, and timestamp |
| `GET /api/profile` | Secured JSON DevOps profile (requires `x-api-key` header; returns `401`/`403` on missing/invalid keys) |

Verified production response through the OCI Flexible Load Balancer:

```json
{"status":"UP","services":{"mysql":"UP","postgresql":"UP","mongodb":"UP"}}
```

---

## CI/CD Pipeline (`.github/workflows/deploy.yml`)

1. **Build & Push:** Builds the Docker image from `Dockerfile` and publishes it to Docker Hub.
2. **Environment Selection & Approval:** Supports manual dispatch to `dev` or `prod`. Production deployments pause at a **GitHub Environment manual approval gate** with isolated environment secrets (`SERVER_HOST`, `BASTION_HOST`, `DATA_HOST`, `LB_PUBLIC_IP`, and DB credentials).
3. **Private Deployment via Bastion:** Uses native SSH `ProxyJump` through the Bastion host to reach the Private App VM, generates the runtime `.env` securely, pulls the latest container image, and restarts `docker-compose.prod.yml`.
4. **Fail-Fast Verification:** Polls `/health` locally on the App VM and externally through the public OCI Load Balancer using `--connect-timeout 5 --max-time 10`.

---

## Disaster Recovery Runbook (Proven Drill)

> *"Infrastructure is disposable. Data is not."*

This stack was validated with a complete **Backup → Destroy → Recreate → Restore** drill:

1. **Seed & Backup:** Inserted checkpoint records across MySQL, PostgreSQL, and MongoDB, then exported verified off-host dumps via Bastion (`mysqldump --single-transaction`, `pg_dump`, and `mongodump --archive --gzip`).
2. **Simulate Disaster (`terraform destroy`):** Cleanly tore down all **31 OCI resources** (VCN, subnets, NAT/IGW, NSGs, Load Balancer, and all 3 VMs).
3. **Rebuild Infrastructure (`terraform apply`):** Recreated all 31 resources from scratch onto brand-new public and private IPs with automated `cloud-init` Docker installation via the NAT Gateway.
4. **Rotate Credentials & Restore Data:** Booted fresh database containers on the new Private Data VM with rotated credentials, imported all three dumps, and confirmed the pre-destroy checkpoint records survived across every engine.
5. **Automated Redeploy & Verify:** Updated `prod` Environment secrets with the new IPs, approved the GitHub Actions production run, and confirmed live `HTTP 200` on `/health` through the new Load Balancer.

---

## Quick Start

### Run Locally (Docker Compose)

```bash
cp .env.example .env
docker compose up -d --build
curl -sS http://localhost:3000/health
```

### Provision 3-Tier Production Stack (OCI)

```bash
cd terraform/prod
cp terraform.tfvars.example terraform.tfvars   # Fill in OCI & Cloudflare values
terraform init
terraform plan
terraform apply
```

---

## Engineering & Hardening Highlights

- **VM Drift Protection:** Added `lifecycle { ignore_changes = [source_details, metadata] }` on OCI compute instances so newly released Canonical Ubuntu 24.04 images do not trigger unintended production VM replacements during `terraform plan`.
- **Fail-Fast CI Health Checks:** Hardened `curl` probes in GitHub Actions with `--connect-timeout 5 --max-time 10` so network misconfigurations surface in seconds instead of hanging for 20+ minutes.
- **Cross-Platform Line-Ending Safety:** Added `.gitattributes` enforcing `eol=lf` on `.sh`, `.yml`, and `.tf` files to prevent Windows CRLF checkouts from breaking Linux `cloud-init` scripts or causing spurious Terraform diffs.
- **Pipeline Debugging:** Resolved GitHub Actions workflow validation errors by moving secret-presence checks from step `if:` expressions into bash runtime guards inside `run:`.
