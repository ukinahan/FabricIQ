# FabricIQ Templates - Developer README

This folder contains:

- `setup.ps1` (orchestrates Azure setup and data loading)
- `main_template.json` (ARM template for infrastructure)
- `.env.example` (reference config template)
- `.env` (your local runtime config)

## What `setup.ps1` does

`setup.ps1` performs the full lab setup flow:

1. Loads configuration from `.env`.
2. Resolves or creates an Azure resource group.
3. Deploys `main_template.json`.
4. Retrieves Storage/Cosmos/Search keys.
5. Uploads return policy document to Storage.
6. Loads product catalog CSV into Cosmos DB.
7. Creates AI Search index, datasource, and indexer.
8. Downloads notebook and ontology assets to local folders.
9. Verifies indexer status and prints a summary.

## `.env.example` vs `.env`

- `.env.example` is the template file committed to source control.
- `.env` is the file actually read by `setup.ps1` at runtime.
- Copy and edit:

```powershell
cd Lab\templates
Copy-Item .env.example .env
```

- Required values: all `BLOB_*` keys must be set.
- Optional values: all `ARM_*` and runtime keys have defaults and can be changed.
- By default, `setup.ps1` expects `.env` in this same folder (`Lab/templates/.env`).

## Required `.env` keys

- `BLOB_SOURCE_RETURN_POLICY_URL`
- `BLOB_SOURCE_PRODUCT_CATALOG_URL`
- `BLOB_NOTEBOOK_GENERATE_LAKEHOUSE_DATA`
- `BLOB_ONTOLOGY_ACCELERATOR_WHL`
- `BLOB_ONTOLOGY_RETAIL_PACKAGE_ZIP`
- `BLOB_ONTOLOGY_ZAVA_RETURN_POLICY_DOCX`

## Run the script

```powershell
cd Lab\templates
.\setup.ps1
```

Optional CLI override:

```powershell
.\setup.ps1 -ResourceGroup "rg-my-fabriciq-lab" -RGLocation "eastus"
```

## Notes

- `main_template.json` is used by default from this folder.
- You can override it with `ARM_TEMPLATE_PATH` in `.env`.
- Blob URLs are fully user-controlled through `.env`.
