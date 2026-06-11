# FabricIQ Templates - Developer README

This folder contains:

- `setup.ps1` - full Azure setup + data loading workflow
- `main_template.json` - ARM template for infrastructure resources
- `.env.example` - reference config template
- `.env` - runtime config consumed by `setup.ps1`

## `.env` and `.env.example`

- `.env.example` is the baseline template committed to source control.
- `.env` is your local runtime file read by `setup.ps1`.
- Create and edit `.env` in this same folder:

```powershell
cd Lab\templates
Copy-Item .env.example .env
```

- Keep blob/source values (`SOURCE_BLOB_BASE_URL`, `BLOB_*`) set for your environment.
- All other keys are optional overrides with defaults.

## What `setup.ps1` does

`setup.ps1` runs end-to-end setup:

1. Loads `.env`.
2. Resolves/creates resource group.
3. Deploys `main_template.json`.
4. Reads Storage/Cosmos/Search details and keys.
5. Uploads CSV files to blob container.
6. Uploads return policy doc.
7. Loads product catalog into Cosmos DB.
8. Creates AI Search index, datasource, and indexer.
9. Pushes notebooks to VM via Run Command.
10. Checks indexer status and prints summary.

## Running

```powershell
cd Lab\templates
.\setup.ps1
```

Optional:

```powershell
.\setup.ps1 -ResourceGroup "<rg-name>" -RGLocation "eastus"
```

## Notes

- Blob URL behavior is unchanged; it still comes from `.env`.
- `ARM_*` keys map to `main_template.json` parameters.
- By default, `setup.ps1` expects `.env` and `main_template.json` in this folder.
