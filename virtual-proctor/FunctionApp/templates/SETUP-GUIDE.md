# Setup Guide — `setup.ps1`

This script provisions all required Azure resources for the Virtual Proctor and wires them together automatically:

- Azure Storage account + container
- Azure OpenAI resource + chat and embedding deployments
- Azure AI Search service + index, datasource, skillset, and indexer

It now pulls markdown files directly from a **public GitHub repository URL** you provide, then lets you select which `.md` files to sync.

---

## Prerequisites

- Azure CLI installed: [https://aka.ms/installazurecli](https://aka.ms/installazurecli)
- PowerShell 5.1+ or PowerShell 7+
- An existing Azure Resource Group
- A **public GitHub repository** containing the lab markdown files
- Azure login completed (`az login`)

The script auto-installs the Azure CLI `ml` extension if missing.

---

## Run the Script

Minimum required input:

```powershell
.\setup.ps1 -RG "your-resource-group-name"
```

You can also pass all inputs up front:

```powershell
.\setup.ps1 -RG "rg-lab-demo" -RepoUrl "https://github.com/owner/repo" -Location "eastus" -ChatModel "gpt-4o"
```

Parameters:

- `-RG` (required): existing resource group name
- `-RepoUrl` (optional): public GitHub repo URL; if omitted, the script prompts
- `-Location` (optional): initial region; if omitted, the script prompts
- `-ChatModel` (optional): chat model deployment name; if omitted, the script prompts

---

## Interactive Prompts

If values are not supplied as parameters, the script prompts for:

1. Azure region (default: `eastus`)
2. Vision-capable chat model (default: `gpt-4o`)
3. Public GitHub repository URL
4. Markdown file selection from the discovered `.md` files

File selection supports:

- `all` (or blank input) for every markdown file
- comma-separated values like `1,3,5`
- range syntax like `1-5`

Selected files are downloaded to a temp folder, renamed with ordered prefixes (for example `001__...md`), uploaded to storage, and indexed in that same order.

---

## What the Script Does

1. Validates Azure CLI and resource group.
2. Reads repo metadata using GitHub API and lists `.md` files from the default branch.
3. Creates Azure Storage and uploads selected markdown files to container `fabric-foundry-md`.
4. Creates Azure OpenAI and deploys:
   - selected chat model (`gpt-4o`, `gpt-4o-mini`, `gpt-4-turbo`, `gpt-4`, or `gpt-4-vision-preview`)
   - `text-embedding-ada-002` (dimensions `1536`)
5. Creates Azure AI Search and configures:
   - index `lab-proctor-index`
   - datasource `lab-proctor-datasource`
   - skillset `lab-proctor-skillset`
   - indexer `lab-proctor-indexer`
6. Runs initial indexer execution and validates indexer status.

---

## Retry and Fallback Behavior

The script is resilient and retries by prompting for alternate regions/models when needed:

- Storage creation/key retrieval failures: prompts for a different Storage region
- OpenAI creation/key failures: prompts for a different OpenAI region
- Chat model deployment failure: prompts for a different model; after repeated failure, prompts for a different region + model
- Embedding deployment failure: prompts for a different OpenAI region
- Search provisioning or data-plane/indexing failures: prompts for a different Search region
- Search DNS warm-up delays: automatic timed retries

Failed partially-created resources are cleaned up before retrying.

---

## Final Output

At completion, the script prints created resource names/regions and the Function App settings to copy:

- `AZURE_SEARCH_ENDPOINT`
- `AZURE_SEARCH_INDEX_NAME`
- `AZURE_OPENAI_ENDPOINT`
- `AZURE_OPENAI_KEY`
- `CHAT_DEPLOYMENT`
- `EMBEDDING_DEPLOYMENT`
- `AZURE_STORAGE_CONNECTION_STRING`

Use these values in your Function App configuration.

---

## Common Issues

| Problem | Fix |
|---------|-----|
| Azure CLI missing | Install from [https://aka.ms/installazurecli](https://aka.ms/installazurecli) |
| Resource group not found | Verify exact resource group name |
| Invalid GitHub URL format | Use `https://github.com/<owner>/<repo>` (public repo) |
| No markdown files found | Ensure the repo default branch contains `.md` files |
| GitHub API fetch fails | Check internet connectivity and repository visibility |
| Model deployment fails | Select another model or region when prompted |
