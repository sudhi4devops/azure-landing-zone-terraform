# Azure Landing Zone — Terraform (Hub & Spoke)

![terraform](https://github.com/sudhi4devops/azure-landing-zone-terraform/actions/workflows/terraform.yml/badge.svg)
![Terraform](https://img.shields.io/badge/Terraform-1.9-7B42BC?logo=terraform)
![Azure](https://img.shields.io/badge/Azure-azurerm%204.x-0078D4?logo=microsoftazure)

A modular, multi-environment Azure landing zone built with Terraform: a **hub-and-spoke network**, **NSGs with
default-deny**, and **central logging/alerting**, delivered through a **GitHub Actions pipeline with OIDC** (no
stored cloud secrets), remote state, linting and IaC security scanning.

## Architecture

```mermaid
flowchart LR
  subgraph HUB["Hub VNet 10.0.0.0/16"]
    FW[AzureFirewallSubnet]
    BAS[AzureBastionSubnet<br/>Bastion Standard, optional]
    SS[shared-services]
  end
  subgraph APP["Spoke: app 10.1.0.0/16"]
    WEB[web subnet<br/>NSG: 443 in, SSH from Bastion or admin CIDR]
    API[api subnet]
  end
  subgraph DATA["Spoke: data 10.2.0.0/16"]
    DB[db subnet<br/>NSG: 1433 from app spoke only]
  end
  HUB <-- peering --> APP
  HUB <-- peering --> DATA
  LAW[(Log Analytics)] --- AG[Action Group → email]
```

## What it shows

| Practice | Where |
|---|---|
| Reusable modules with typed variables and outputs | `modules/network`, `modules/nsg`, `modules/monitoring`, `modules/bastion` |
| Optional **Azure Bastion** (Standard) so VMs need no public IP; SSH is then allowed only from `AzureBastionSubnet` | `modules/bastion`, `enable_bastion` |
| Environment separation (dev / prod), same code, different tfvars | `environments/*` |
| Remote state in Azure Storage (versioning + soft delete) | `environments/*/backend.tf`, `scripts/bootstrap-state.sh` |
| Least-privilege network design: default-deny NSGs, SQL reachable only from the app spoke | `environments/*/main.tf` |
| Keyless CI/CD auth with **OIDC federated credentials** | `.github/workflows/terraform.yml` |
| Quality gates: `fmt`, `validate`, **tflint**, **checkov** | `.github/workflows/terraform.yml` |
| Plan on pull request, gated apply through GitHub **environments** (manual approval for prod) | `plan` / `apply` jobs |

## Repository layout

```
.
├── environments/
│   ├── dev/      # backend, provider, tfvars for dev
│   └── prod/     # same modules, prod-sized address space & retention
├── modules/
│   ├── network/     # hub VNet, spoke VNets, subnets, bi-directional peering
│   ├── nsg/         # NSG + rules + subnet association
│   ├── bastion/     # Azure Bastion (Standard SKU) + static public IP
│   └── monitoring/  # Log Analytics workspace + action group
├── scripts/bootstrap-state.sh
└── .github/workflows/terraform.yml
```

## Usage

```bash
# 1. One-time: create the remote-state storage account
az login
./scripts/bootstrap-state.sh

# 2. Deploy an environment
cd environments/dev
terraform init
terraform plan -out tfplan
terraform apply tfplan
```

### CI/CD setup (OIDC)

1. Create an Entra ID app registration with a **federated credential** for `repo:sudhi4devops/azure-landing-zone-terraform`.
2. Grant it `Contributor` on the target subscription and `Storage Blob Data Contributor` on the state account.
3. Add repository **variables** `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`.
4. Create GitHub environments `dev` and `prod`; add required reviewers to `prod`.

Without those variables the pipeline still runs every quality gate; the plan/apply jobs are skipped.

### Azure Bastion

Set `enable_bastion = true` in an environment's `terraform.tfvars` (off in dev to save cost, on in prod). This deploys
a Standard-SKU Bastion into the hub's `AzureBastionSubnet` with a static public IP, and swaps the web NSG's
`allow-ssh-from-admin` rule for `allow-ssh-from-bastion` so port 22 is reachable only through Bastion. Connect with
the portal or the native client:

```bash
az network bastion ssh --name lz-prod-bastion --resource-group rg-lz-prod-network \
  --target-resource-id <vm-id> --auth-type AAD
```

## Design decisions

- **Hub-and-spoke** keeps shared services (firewall, bastion) in one place and lets each workload spoke be isolated and peered only to the hub.
- **`for_each` over maps** instead of `count`, so adding or removing a subnet never re-indexes and destroys its neighbours.
- **Explicit deny rule at priority 4096** documents intent even though Azure has an implicit deny.
- **Separate state file per environment** limits the blast radius of a bad apply.

## License

MIT
