# Bicep for IT Administrators

A progressive Azure Bicep learning project with hands-on exercises — from basics to deploying a live website. Companion to the [Terraform project](https://github.com/arthurreira/NC-Academy-DevOps-for-IT-Administrators).

## Exercises

| # | Folder | Concept | What it deploys |
|---|--------|---------|-----------------|
| 1 | `01-basics/` | Resources, providers | A single Storage Account |
| 2 | `02-parameters/` | Parameters, decorators, `.bicepparam` | Customizable Storage Account with tags |
| 3 | `03-loops/` | `for` loops, arrays, index | Multiple Storage Accounts from an array |
| 4 | `04-outputs/` | Outputs, expressions | Same as 03 + prints endpoints & summary |
| 5 | `05-static-site/` | Deployment scripts, static hosting | **Live HTML website on a public URL** |

## Prerequisites

- [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli) (v2.50+, Bicep is bundled)
- An Azure subscription ([free tier](https://azure.microsoft.com/free/) works for all exercises)

### Installing Azure CLI

**Windows (winget):**
```bash
winget install Microsoft.AzureCLI
```

**Windows (MSI):**

Download from [https://aka.ms/installazurecliwindows](https://aka.ms/installazurecliwindows)

**macOS (Homebrew):**
```bash
brew install azure-cli
```

**Linux (curl):**
```bash
curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash
```

**Verify installation:**
```bash
az --version
az bicep version
```

## Getting Started

### 1. Login and set up

```bash
az login
az account set --subscription "<your-subscription-id>"
```

### 2. Create a resource group (one-time setup)

```bash
az group create --name rg-bicep-exercises --location northeurope
```

### 3. Run any exercise

```bash
cd 01-basics
az deployment group create \
  --resource-group rg-bicep-exercises \
  --template-file main.bicep
```

For exercises with parameter files:

```bash
cd 02-parameters
az deployment group create \
  --resource-group rg-bicep-exercises \
  --template-file main.bicep \
  --parameters main.bicepparam
```

### 4. Check outputs (exercises 04-05)

```bash
az deployment group show \
  --resource-group rg-bicep-exercises \
  --name main \
  --query properties.outputs
```

### 5. Exercise 05 — Live website!

After deploying `05-static-site`, the output will show a public URL:

```
https://<storageaccount>.z6.web.core.windows.net
```

Open it in your browser — your HTML pages are live on the internet!

### 6. Clean up (delete everything)

```bash
az group delete --name rg-bicep-exercises --yes --no-wait
```

## Project Structure

```
├── 01-basics/
│   └── main.bicep                  # Single resource
├── 02-parameters/
│   ├── main.bicep                  # Parameterized resource
│   └── main.bicepparam             # Parameter values
├── 03-loops/
│   ├── main.bicep                  # For loop over array
│   └── main.bicepparam
├── 04-outputs/
│   ├── main.bicep                  # Resources + output values
│   └── main.bicepparam
├── 05-static-site/
│   ├── main.bicep                  # Storage static website + deployment script
│   └── main.bicepparam
├── .gitignore
└── README.md
```

## Terraform vs Bicep Comparison

| Concept | Terraform | Bicep |
|---------|-----------|-------|
| Variables | `variable` + `terraform.tfvars` | `param` + `.bicepparam` |
| Loops | `for_each` | `for` |
| Outputs | `output` | `output` |
| State | Local `.tfstate` file | Managed by Azure |
| Destroy | `terraform destroy` | Delete resource group |
| Scope | Multi-cloud | Azure only |

## Notes

- All exercises use the **free tier** — no costs unless you leave resources running.
- Run `az group delete` when done to avoid charges.
- For team use, consider [Bicep modules](https://learn.microsoft.com/en-us/azure/azure-resource-manager/bicep/modules) and [template specs](https://learn.microsoft.com/en-us/azure/azure-resource-manager/templates/template-specs).
