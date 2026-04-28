# 📘 Lab Virtual Proctor – Azure Function App
 
## 🧩 Overview
 
This project is an Azure Function App–based RAG (Retrieval-Augmented Generation) system designed to assist users in completing hands-on labs.
 
It combines:
 
- Azure AI Search → retrieves relevant lab instructions  
- Azure OpenAI (Azure AI Foundry) → generates responses  
- Image understanding (optional) → helps debug screenshots  
- Azure Blob Storage → stores uploaded assets  
 
---
 
## ⚙️ How It Works
 
### 🔹 With Image
 
1. User sends query + screenshot  
2. GPT model analyzes image and generates a detailed description  
3. Query + description → sent to Azure AI Search  
4. Retrieved chunks + description → used to generate final answer  
 
### 🔹 Without Image
 
1. Query → Azure AI Search  
2. Retrieved chunks → passed to LLM  
3. LLM generates answer  
 
---
 
## 📡 API Endpoints
 
### ▶️ POST `/api/labproctor_api`
 
#### JSON Request
 
```json
{
  "query": "How to fix deployment error?",
  "lab_id": "optional"
}
```
 
#### Multipart Request
 
- `query` (required)  
- `lab_id` (optional)  
- `file` (optional image)  
 
#### Response
 
```json
{
  "answer": "Step-by-step resolution..."
}
```
 
---
 
### ▶️ POST `/api/add_image_blob`
 
Uploads files to Blob Storage.
 
#### Request
 
- `file`: binary  
 
#### Response
 
```json
{
  "blob_url": "https://<storage>.blob.core.windows.net/..."
}
```
 
---
 
## ☁️ Azure Resources Required
 
### 1. Azure Function App
 
- Runtime: Python 3.10/3.11  
- Hosting: Consumption / Premium Plan  
- Used for hosting API endpoints  
 
---
 
### 2. Azure Storage Account
 
- Required by Function App  
- Also used for:
  - Blob container (image uploads)  
 
---
 
### 3. Azure AI Search
 
- Used for RAG retrieval  
- Must contain:
  - `content` (text)  
  - `content_vector` (vector embeddings)  
  - `lab_file` (metadata filter)  
 
---
 
### 4. Azure OpenAI (via Azure AI Foundry)
 
Deploy the following models:
 
#### 🔹 Chat Model
 
- Recommended: `gpt-4o-mini`  
- Used for:
  - Image understanding  
  - Final answer generation  
 
#### 🔹 Embedding Model
 
- Recommended: `text-embedding-ada-002`  
- Used for:
  - Vector search queries  
 
---
 
### 5. Azure AI Foundry Project (Optional but Recommended)
 
- Central place to manage:
  - Model deployments  
  - Connections  
  - Keys & endpoints  
 
---
 
## 🔐 Environment Variables
 
Configure in **Function App → Configuration**:
 
```env
AZURE_OPENAI_ENDPOINT=
AZURE_OPENAI_KEY=
CHAT_DEPLOYMENT=
GITHUB_REPO_OWNER=
GITHUB_REPO_NAME=
GITHUB_REPO_REF=main
GITHUB_REPO_PATH=
GITHUB_TOKEN=
GITHUB_MAX_MARKDOWN_FILES=100
GITHUB_MAX_TOTAL_CHARS=120000
GITHUB_CACHE_TTL_SECONDS=300

STORAGE_CONNECTION_STRING=
STORAGE_ACCOUNT_NAME=
STORAGE_ACCOUNT_KEY=
BLOB_CONTAINER_NAME=
```
 
---
 
## 📦 Project Structure
 
```
.
├── function_app.py
├── requirements.txt
├── host.json
├── local.settings.json
└── .env (for local dev)
```
 
---
 
## 📋 Requirements
 
### requirements.txt
 
```
azure-functions
azure-storage-blob
openai
python-dotenv
```
 
---
 
## 💻 Local Development
 
### 1. Install Azure Functions Core Tools
 
```bash
npm install -g azure-functions-core-tools@4 --unsafe-perm true
```
 
### 2. Install Dependencies
 
```bash
pip install -r requirements.txt
```
 
### 3. Setup Local Config
 
Create `local.settings.json`:
 
```json
{
  "IsEncrypted": false,
  "Values": {
    "AzureWebJobsStorage": "",
    "FUNCTIONS_WORKER_RUNTIME": "python"
  }
}
```
 
### 4. Run Locally
 
```bash
func start
```
 
---
 
## 🚀 Deployment Steps
 
### Step 1: Create Resource Group
 
```bash
az group create --name <rg-name> --location <region>
```
 
---
 
### Step 2: Create Storage Account
 
```bash
az storage account create \
  --name <storage-name> \
  --resource-group <rg-name> \
  --location <region> \
  --sku Standard_LRS
```
 
---
 
### Step 3: Create Function App
 
```bash
az functionapp create \
  --resource-group <rg-name> \
  --consumption-plan-location <region> \
  --runtime python \
  --runtime-version 3.11 \
  --functions-version 4 \
  --name <app-name> \
  --storage-account <storage-name>
```
 
---
 
### Step 4: Configure App Settings
 
Go to:
 
**Function App → Configuration → Application Settings**
 
Add all environment variables.
 
---
 
### Step 5: Deploy Code
 
#### Option A — VS Code
 
- Install Azure Functions Extension  
- Right-click project → Deploy  
 
#### Option B — CLI
 
```bash
func azure functionapp publish <app-name>
```
 
---
 
### Step 6: Setup Azure AI Search Index
 
Ensure index has:
 
- Vector field (`content_vector`)  
- Searchable field (`content`)  
- Filter field (`lab_file`)  
 
---
 
### Step 7: Verify API
 
```
https://<app-name>.azurewebsites.net/api/labproctor_api
```
 
---
 
## 🔍 Key Features
 
- ✅ Hybrid Search (Vector + Keyword)  
- ✅ Image-based troubleshooting  
- ✅ Lab-specific filtering  
- ✅ Stateless scalable API  
- ✅ Blob storage integration  
 
---
 
## ⚠️ Important Notes
 
- Embedding model must match indexing model  
- Ensure proper CORS settings if calling from frontend  
- Optimize image size before upload  
- Increase timeout for large responses if needed  
 
---
 
## ✅ Summary
 
This solution provides a production-ready AI assistant for lab environments that:
 
- Understands user queries  
- Uses documentation as ground truth  
- Diagnoses issues from screenshots  
- Provides accurate, step-by-step guidance  
 
---
