# Templates Setup (Developer Guide)

This folder contains the deployment template and setup automation for provisioning FabricIQ lab resources and loading sample data.

## Files

- `setup.ps1`: end-to-end setup script that deploys infra, uploads seed files, loads Cosmos DB, configures Azure AI Search, and downloads notebooks/ontology assets.
- `main_template.json`: ARM template used by `setup.ps1` to create Azure resources.
- `.env`: developer-specific runtime configuration used by `setup.ps1`.
- `.env.example`: reference file listing all supported environment keys and defaults.

## What `setup.ps1` does (brief)

1. Loads `.env` values.
2. Resolves/creates the target resource group.
3. Deploys `main_template.json` with `ARM_*` parameters.
4. Retrieves storage and Cosmos keys.
5. Uploads the return-policy document to storage.
6. Loads product-catalog CSV rows into Cosmos DB.
7. Creates Azure AI Search index, datasource, and indexer.
8. Downloads notebook and ontology assets locally.
9. Checks indexer status and prints a summary.

## `.env` vs `.env.example`

- `.env.example` is the template of supported variables.
- `.env` is your working file with actual values for your environment.
- Keep blob URLs and endpoint templates valid, or the setup steps that consume them will fail.

## Required values in `.env`

- `BLOB_SOURCE_RETURN_POLICY_URL`
- `BLOB_SOURCE_PRODUCT_CATALOG_URL`
- `BLOB_NOTEBOOK_CREATE_ONTOLOGY_FROM_PACKAGE`
- `BLOB_NOTEBOOK_GENERATE_ONTOLOGY_DATA`
- `BLOB_ONTOLOGY_ACCELERATOR_WHL`
- `BLOB_ONTOLOGY_RETAIL_PACKAGE_ZIP`
- `BLOB_ONTOLOGY_ZAVA_RETURN_POLICY_DOCX`
- `COSMOS_ACCOUNT_ENDPOINT_TEMPLATE`
- `SEARCH_SERVICE_ENDPOINT_TEMPLATE`
- `AZURE_SEARCH_API_VERSION`

All other keys in `.env.example` are optional overrides with safe defaults.

## How to run

From this folder (`Lab/templates`):

```powershell
pwsh -ExecutionPolicy Bypass -File .\setup.ps1
```

Optional explicit resource group/location:

```powershell
pwsh -ExecutionPolicy Bypass -File .\setup.ps1 -ResourceGroup "rg-my-lab" -RGLocation "eastus"
```

## Notes

- `ARM_*` keys in `.env` map directly to ARM template parameters in `main_template.json`.
- Runtime keys (search/indexer names, local paths, temp names, etc.) are also read from `.env`.
- By default, `.env` is expected in this same `Lab/templates` folder (alongside `setup.ps1`).
