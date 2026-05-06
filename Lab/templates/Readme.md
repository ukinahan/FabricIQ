# Run Guide: `setup.ps1` (Local PC + Azure Cloud Shell)

This guide is generic and can be used by anyone on the team.

## What this script does

`setup.ps1` will:

1. Use your signed-in Azure subscription
2. Help you select or create a Resource Group
3. Help you select or create a Fabric capacity
4. Download lab assets to your machine

## 1) Clone the repository

```bash
git clone <your-repo-url>
cd <repo-folder>
```

Example:

```bash
git clone https://github.com/<org>/<repo>.git
cd <repo>
```

## 2) Run on Local PC

### Prerequisites

- PowerShell 7+ (`pwsh`) recommended
- Azure CLI installed
- Azure account with permission to create resources

### Steps

```powershell
az login
cd Lab/templates
./setup.ps1
```

If script execution is blocked on Windows:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
./setup.ps1
```

### Optional parameters

```powershell
./setup.ps1 -DefaultLocation eastus -DefaultSku F2
```

## 3) Run in Azure Cloud Shell

### Steps

1. Open Azure Portal -> Cloud Shell
2. Choose **PowerShell**
3. Clone repo in Cloud Shell:

```powershell
git clone <your-repo-url>
cd <repo>/Lab/templates
./setup.ps1
```

Cloud Shell is typically already authenticated, so `az login` is usually not needed.

## 4) Prompts you will see

- Select existing RG or create new RG
- Select existing Fabric capacity or create new Fabric capacity

When creating new Fabric capacity:

- Default SKU is `F2`
- First attempt location is `eastus2`
- If quota/region fails, script asks for fallback location
- Capacity name is auto-generated and globally unique

## 5) Where files are downloaded

On Windows:

- `C:\FabricIQLab\Notebooks`
- `C:\FabricIQLab\Ontology`

On Linux/macOS PowerShell:

- The script currently uses Windows-style target paths. If needed, update target paths in `setup.ps1` for your OS.

## 6) Common issues

### Permission errors

Examples: `AuthorizationFailed`, `PermissionDenied`

Fix: get `Contributor` or `Owner` access on the target subscription/resource group.

### Fabric quota/support errors

Example includes `RegionalQuota: 0`

Fix:

- Provide another region when prompted
- If all regions fail, ask Azure admin to enable/upgrade Fabric quota for your subscription

### Subscription issues

List subscriptions:

```powershell
az account list -o table
```

Set active subscription:

```powershell
az account set --subscription "<subscription-id-or-name>"
```

## 7) Quick verify

Check Fabric capacities:

```powershell
az resource list --resource-type Microsoft.Fabric/capacities -o table
```

Check downloaded files (Windows):

```powershell
Get-ChildItem C:\FabricIQLab\Notebooks
Get-ChildItem C:\FabricIQLab\Ontology
```

