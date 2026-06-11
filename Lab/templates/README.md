# Lab Templates - README

This folder contains the deployment template and setup script used to provision Azure resources and prepare lab assets.

## What `setup.ps1` does

When you run `setup.ps1`, it:

1. Loads values from `.env`.
2. Resolves or creates an Azure Resource Group.
3. Deploys Azure infrastructure using `main_template.json`:
   - Storage Account (+ `returnpolicy` container)
   - Azure AI Search service
   - Cosmos DB account + SQL DB + container
   - Azure AI Foundry account + project
4. Downloads source files from blob URLs and uploads/loads them into target services:
   - Return policy document to Storage
   - Product catalog CSV into Cosmos DB
5. Creates AI Search index, datasource, and indexer.
6. Downloads notebooks and ontology files to local folders:
   - `C:\FabricIQLab\Notebooks`
   - `C:\FabricIQLab\Ontology`
7. Checks indexer status and prints a deployment summary.

## Prerequisites

- PowerShell 7+ (recommended)
- Azure CLI installed (`az`)
- Logged in to Azure CLI:

```powershell
az login
az account set --subscription "<your-subscription-id-or-name>"
```

- Permission to create resources in the target subscription/resource group

## Environment Configuration

The script reads `.env` from this folder (`Lab/templates/.env`).

### About `.env.example`

`.env.example` is the starter/reference file for developers.

- Copy `.env.example` to `.env` before running the script.
- Keep required `BLOB_*` values filled with your own valid blob URLs.
- Optional settings are also listed (with default values) so you can see and override behavior in one place.
- If you remove optional keys from `.env`, `setup.ps1` falls back to its built-in defaults.

### Required `.env` keys (must be set)

These are required blob URLs and do not have defaults:

- `BLOB_SOURCE_RETURN_POLICY_URL`
- `BLOB_SOURCE_PRODUCT_CATALOG_URL`
- `BLOB_NOTEBOOK_CREATE_ONTOLOGY_FROM_PACKAGE`
- `BLOB_NOTEBOOK_GENERATE_ONTOLOGY_DATA`
- `BLOB_ONTOLOGY_ACCELERATOR_WHL`
- `BLOB_ONTOLOGY_RETAIL_PACKAGE_ZIP`
- `BLOB_ONTOLOGY_ZAVA_RETURN_POLICY_DOCX`

### Optional `.env` keys (have defaults)

All other keys in `.env` are optional tuning/configuration values. If omitted, `setup.ps1` uses built-in defaults that match current behavior.

Common optional keys:

- `DEFAULT_RG_LOCATION`
- `ARM_AI_LOCATION`
- `ARM_COSMOS_LOCATION`
- `SEARCH_INDEX_NAME`
- `SEARCH_DATASOURCE_NAME`
- `SEARCH_INDEXER_NAME`
- `NOTEBOOK_LOCAL_PATH`
- `ONTOLOGY_LOCAL_PATH`

Use `.env.example` as the reference template.

## How to run

From this folder:

```powershell
cd Lab\templates
```

Run with automatic resource group selection/creation:

```powershell
.\setup.ps1
```

Run with explicit resource group and location:

```powershell
.\setup.ps1 -ResourceGroup "rg-my-fabriciq-lab" -RGLocation "eastus"
```

## Notes for developers

- `setup.ps1` expects `main_template.json` in this same folder by default.
- You can override template path with `ARM_TEMPLATE_PATH` in `.env`.
- Blob URL values are sourced only from `.env`.
- Re-running is supported; existing search resources/documents may be reused or skipped as duplicates.
