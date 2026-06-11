# FoundryIQ Lab Setup Walkthrough (`setup.ps1`)

This guide explains how to run `setup.ps1` from scratch in two scenarios:
1. Running from your **local shell** (Windows PowerShell).
2. Running from **Azure Cloud Shell**.

## What `setup.ps1` does?

When you run `setup.ps1`, it automates the full FoundryIQ lab setup:

1. Verifies that `main_template.json` is present next to the script.
2. Uses an existing Azure Resource Group or creates one.
3. Deploys Azure infrastructure from the ARM template.
4. Uploads return policy document into Blob Storage container `returnpolicy`.
5. Loads product catalog CSV rows into Cosmos DB container.
6. Creates Azure AI Search index, datasource, and indexer.
7. Downloads lab notebook and ontology files to local `C:\FabricIQLab\...`.
8. Checks indexer status and prints a summary.

## `.env` and `.env.example`

- `.env.example` is the template/reference file committed in source control.
- `.env` is the runtime configuration file used by `setup.ps1`.
- By default, `setup.ps1` expects `.env` in this same folder (`Lab/templates/.env`).

Create `.env` from template:

```powershell
Copy-Item .env.example .env
```

Then set required `BLOB_*` values.
All other keys in `.env` are optional tuning parameters with defaults (paths, names, API versions, etc.).

### Azure resources created/configured by the script

- Azure Resource Group (new or existing one selected)
- Storage Account (with `returnpolicy` container usage)
- Cosmos DB account, database, and container (with product catalog data)
- Azure AI Search service with:
  - `product-catalog-index`
  - `product-catalog-datasource`
  - `product-catalog-indexer`
- AI Foundry resource (from template output)

### Files written to local `C:` by the script

The script creates these local folders and downloads files:

- `C:\FabricIQLab\Notebooks`
  - `Generate Lakehouse Data.ipynb`
- `C:\FabricIQLab\Ontology`
  - `fabriciq_ontology_accelerator-0.1.0-py3-none-any.whl`
  - `retail_ontology_package.iq.zip`
  - `Zava Black Friday Return Policy.docx`

---

## Option 1: Run from Local Shell (Windows)

### Prerequisites (Local Shell)

- Windows machine with **PowerShell 7+ (`pwsh`)**.
- Verify PowerShell version:
  - `pwsh -v`
- **Azure CLI** installed and available in PATH.
- **Git** installed.
- You are logged in to Azure:
  - `az login`
- Your account has permission to create/update resources in the target subscription/resource group.
- This repo is cloned locally and contains:
  - `setup.ps1`
  - `main_template.json`

### Steps (Local Shell)

1. Open PowerShell (Run as Administrator).
  ![alt text](image.png)

2. Clone the repo:

```powershell
git clone --branch FoundryIQ-Automation --single-branch https://github.com/TechExperiences/Microsoft-Fabric-and-Foundry-IQ-v2.git
cd Microsoft-Fabric-and-Foundry-IQ-v2\Lab\templates
```
!![alt text](image-4.png)

3. (Optional) Set subscription:

```powershell
az account set --subscription "<subscription-id-or-name>"
```

4. Run script with default behavior (auto-select/create resource group) using `pwsh`:

```powershell
pwsh -File .\setup.ps1
```
![alt text](image-2.png)
![alt text](image-5.png)

5. Or run with explicit resource group/location:

```powershell
pwsh -File .\setup.ps1 -ResourceGroup "rg name" -RGLocation "location-name"
```

6. Verify local file output:

```powershell
Get-ChildItem C:\FabricIQLab\Notebooks
Get-ChildItem C:\FabricIQLab\Ontology
```

### What happens when you clone and run locally

- Repo files are stored on your local disk.
- Script deploys/configures Azure resources.
- Notebook and ontology files are successfully downloaded to `C:\FabricIQLab\...`.

## Option 2: Run from Azure Cloud Shell

### Prerequisites (Cloud Shell)

- Access to Azure Portal and Azure Cloud Shell.
- Use **PowerShell** in Cloud Shell.
- Subscription permission to create/update resources.
- **Important (must-read):**  
  If you want the script to succeed fully (including file download step), you must run it on a **Windows VM** that has `C:` drive access.  
  In Cloud Shell, the `C:\FabricIQLab\...` file download step will fail because Cloud Shell is not a Windows VM with a local `C:` drive.
- Git available in Cloud Shell (usually preinstalled).
- A mounted Cloud Shell storage (Azure Files share), or create a new one as shown below.

### Mount a new storage account in Cloud Shell (if prompted)

When Cloud Shell starts first time or storage is missing:

1. Open Azure Portal > Cloud Shell.
   ![alt text](image-6.png)

2. Select PowerShell environment.
   ![alt text](image-9.png)

3. Choose **Create storage**.
  ![alt text](image-1.png)

4. Select:
   - Subscription
   - Resource group
   - Storage account (new or existing)
   - File share
   ![alt text](image-3.png)
   ![alt text](image-7.png)

5. Finish setup. Cloud Shell home path is then persisted.

### Clone repo manually in Cloud Shell

```powershell
cd $HOME
git clone --branch FoundryIQ-Automation --single-branch https://github.com/TechExperiences/Microsoft-Fabric-and-Foundry-IQ-v2.git
cd Microsoft-Fabric-and-Foundry-IQ-v2/Lab/templates
```
`![alt text](image-8.png)

### Run script in Cloud Shell

```powershell
.\setup.ps1
```

Or:

```powershell
.\setup.ps1 -ResourceGroup "rg-foundryiq-lab" -RGLocation "eastus"
```
![alt text](image-10.png)
![alt text](image-11.png)
![alt text](image-12.png)

### What happens when run in Cloud Shell

- ARM deployment and Azure resource configuration steps can complete.
- Cosmos data load and AI Search setup can complete.
- **Notebook/Ontology download step to `C:\FabricIQLab\...` will fail in Cloud Shell** unless you execute the script inside a Windows VM.
