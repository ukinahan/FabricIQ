# FabricIQ Templates - Guide

This folder contains the `setup.ps1` script and environment files used to download FabricIQ notebook and ontology assets from blob storage.

## What `setup.ps1` does (brief)

1. Loads values from `.env`.
2. Validates required blob URL variables.
3. Downloads notebook files into the notebook destination folder.
4. Downloads ontology files into the ontology destination folder.

## `.env` and `.env.example`

- `.env.example` is a starter template for developers.
- Copy `.env.example` to `.env`, then fill required values.
- `.env` is read by default from this same folder (`Lab/templates/.env`).

### Required `.env` variables

These must be provided by the user:

- `BLOB_NOTEBOOK_CREATE_ONTOLOGY_FROM_PACKAGE`
- `BLOB_NOTEBOOK_GENERATE_ONTOLOGY_DATA`
- `BLOB_ONTOLOGY_ACCELERATOR_WHL`
- `BLOB_ONTOLOGY_RETAIL_PACKAGE_ZIP`
- `BLOB_ONTOLOGY_ZAVA_RETURN_POLICY_DOCX`

### Optional `.env` variables (defaults shown in `.env.example`)

- `NOTEBOOK_BLOB_PATTERN` (default: `Notebook/*`)
- `ONTOLOGY_BLOB_PATTERN` (default: `Ontology/*`)
- `NOTEBOOK_LOCAL_PATH` (default: `C:\FabricIQLab\Notebooks`)
- `ONTOLOGY_LOCAL_PATH` (default: `C:\FabricIQLab\Ontology`)

If optional keys are removed, `setup.ps1` falls back to built-in defaults.

## Prerequisites

- PowerShell
- Azure CLI (`az`) installed
- Access to the provided blob URLs

## How to run

From repo root:

```powershell
cd Lab\templates
.\setup.ps1
```

Optional CLI overrides:

```powershell
.\setup.ps1 -EnvFilePath ".env" -NotebookPath "C:\MyLab\Notebooks" -OntologyPath "C:\MyLab\Ontology"
```
