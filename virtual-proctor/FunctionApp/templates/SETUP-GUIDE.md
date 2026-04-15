# Setup Guide — `setup.ps1`

The script automates the complete setup of all required Azure services for this lab in a single run using Azure CLI.  
It eliminates the need for manual configuration in the Azure Portal by provisioning and connecting everything programmatically.  

The script creates a Storage Account and uploads markdown files as the data source.  
It provisions an Azure OpenAI resource and deploys both a chat model (e.g., gpt-4o) and an embedding model.  
It also creates an Azure AI Search service and configures the datasource, index, skillset, and indexer.  

The script is interactive, allowing you to choose the Azure region and LLM model.  
It is resilient and automatically retries if any service or region fails due to availability or quota issues.  
It also handles real-world issues like model deployment failures and DNS propagation delays.  

At completion, it outputs all required endpoints and environment variables for easy integration into your application.  
This reduces manual effort, avoids configuration errors, and ensures a fully working AI-powered search setup.

---

## Prerequisites

- Azure CLI installed → [https://aka.ms/installazurecli](https://aka.ms/installazurecli)
- An existing Azure Resource Group
- The 12 lab markdown files (`.md`) ready to upload
- PowerShell 5.1+ or PowerShell Core

---

## Step 1 — Upload Your 12 Markdown Files to Cloud Shell

Before running the script, your markdown files need to be inside a `Markdown-Files` folder sitting **next to** `setup.ps1`.

1. Open **Azure Cloud Shell** (bash or PowerShell) from the Azure Portal top bar
2. Click the **Upload** button (the file icon in the Cloud Shell toolbar)
3. Upload all **12 `.md` files** one by one or zip them — Cloud Shell accepts individual files
4. Once uploaded, create the folder and move the files:

```bash
mkdir -p ~/Markdown-Files
mv *.md ~/Markdown-Files/
```

5. Upload `setup.ps1` the same way, then confirm everything looks right:

```bash
ls ~/
ls ~/Markdown-Files/
```

You should see `setup.ps1` and a `Markdown-Files/` folder with 12 `.md` files inside it.

---

## Step 2 — Run the Script

Switch to PowerShell in Cloud Shell if you aren't already, then run:

```powershell
.\setup.ps1 -RG "your-resource-group-name"
```

Replace `your-resource-group-name` with the actual name of your Azure Resource Group. For example:

```powershell
.\setup.ps1 -RG "rg-lab-demo"
```

> **Note:** The script will error out immediately if the resource group doesn't exist, so double-check the name before running.

---

## Step 3 — Choose a Region

After you run the command, the script will prompt you to pick an Azure region for your resources:

```
Select ORIGINAL Azure Region:
[0] eastus        [1] eastus2       [2] westus        [3] westus2
[4] westus3       [5] northcentralus [6] southcentralus [7] canadacentral
[8] canadaeast    [9] brazilsouth   [10] northeurope   [11] westeurope
[12] uksouth      [13] francecentral [14] swedencentral [15] japaneast
[16] koreacentral [17] uaenorth

Enter the number (default is eastus):
```

Type the number next to your preferred region and press Enter. Just pressing Enter without typing anything defaults to `eastus`.

---

## Step 4 — Choose a Chat Model

Next you'll be prompted to select a vision-capable GPT model:

```
Select Vision-Capable LLM Chat Model:
[0] gpt-4o          [1] gpt-4o-mini     [2] gpt-4-turbo
[3] gpt-4           [4] gpt-4-vision-preview

Enter the number (default is gpt-4o):
```

`gpt-4o` is recommended. Press Enter to accept it as the default.

---

## What Happens Next (Automatic)

Once you've made your selections, the script runs fully automatically:

| Step | What it does |
|------|--------------|
| Storage | Creates a storage account and uploads all 12 markdown files |
| Azure OpenAI | Creates the OpenAI resource and deploys your chosen model + `text-embedding-ada-002` |
| AI Search | Creates the search service, index, datasource, skillset, and indexer |

The whole process typically takes **5–10 minutes**.

---

## How Fallback Works (If Something Fails)

The script never exits on a failure — it loops and asks you to pick a different region instead. Here's how each section handles it:

### Storage Fails
If the storage account can't be created (quota issues, region capacity, timeout), you'll see:

```
[FAIL]
Storage creation failed. Pick a different region:
```

Choose a different region number. The script retries with a new storage account name in that region.

### Azure OpenAI Fails
If the OpenAI resource creation fails, same thing — you'll be prompted for a different region.

If the **model deployment** specifically fails (some regions don't support all models), the script first asks you to try a different model:

```
gpt-4o failed. Try a different model:
```

If the second model also fails, it assumes the region doesn't support any of them and asks you to pick a **new region and model together**.

### AI Search Fails
If the search service can't be created, you'll be prompted for a different region. If the index, datasource, skillset, or indexer fail individually, each one prompts separately so you aren't forced to redo everything from scratch.

### DNS Warmup Delays
Right after the search service is created, Azure DNS sometimes takes a moment to catch up. The script handles this automatically — it retries up to 5 times with a 15-second wait between each attempt:

```
DNS still warming up, waiting 15s (1/5)...
```

No action needed from you during this.

---

## Final Output

When everything completes you'll see a summary like this:

```
All done.

Resources in rg-lab-demo :
  Storage : stlabdemoab1c2 (eastus)
  Search  : srch-labdemo-ab1c2 (eastus)
  OpenAI  : oai-labdemo-ab1c2 (eastus)
  Models  : gpt-4o, text-embedding-ada-002
  Portal  : https://oai.azure.com/portal/

App settings to plug in:
  AZURE_SEARCH_ENDPOINT   = https://srch-labdemo-ab1c2.search.windows.net
  AZURE_SEARCH_INDEX_NAME = lab-proctor-index
  AZURE_OPENAI_ENDPOINT   = https://oai-labdemo-ab1c2.openai.azure.com
  AZURE_OPENAI_KEY        = <your-key>
  CHAT_DEPLOYMENT         = gpt-4o
  EMBEDDING_DEPLOYMENT    = text-embedding-ada-002
```

Copy the **App settings** block and paste them into your Function App's Application Settings in the Azure Portal.

---

## Optional — Skip the Prompts

If you already know the region and model you want, you can pass them directly and skip the interactive prompts entirely:

```powershell
.\setup.ps1 -RG "rg-lab-demo" -Location "eastus" -ChatModel "gpt-4o"
```

---

## Common Issues

| Problem | Fix |
|---------|-----|
| `Azure CLI isn't installed` | Install from [https://aka.ms/installazurecli](https://aka.ms/installazurecli) |
| `Can't find resource group` | Check spelling — it's case-sensitive |
| `No Markdown-Files folder` | Make sure the folder is in the same directory as the script |
| `X file(s) didn't make it` | Usually a transient upload error — re-run the script, existing resources will be skipped |
| Model deployment keeps failing | Try `eastus` or `swedencentral` — they have the broadest model availability |
