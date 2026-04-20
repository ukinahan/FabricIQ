# Prerequisites for Building Intelligent Solutions with Virtual Proctor – Hands-on Lab

##  Lab Virtual Proctor – Prerequisites Guide

This outlines the required Azure services, configurations, and setup needed before deploying and using the **Lab Virtual Proctor (RAG-based assistant)**.

---
### 1. Azure Subscription
- Active Azure subscription  
- Contributor (or higher) access  
---
### 2. Azure Function App
- Python 3.10 / 3.11  
- Consumption or Premium plan  
- HTTP trigger enabled  

---
### 3. Azure Storage Account
- Blob storage enabled  
- Container for image uploads (e.g., `lab-images`)  

---
### 4. Azure AI Search
- Vector search enabled  

---
### 5. Azure OpenAI (Microsoft Foundry)
- Chat model: `gpt-4o-mini`  
- Embedding model: `text-embedding-ada-002` 

---
### 6. (Optional) Microsoft Foundry Project
- Centralized model and key management  

---

### ✅ Ready Check
- Function App created  
- Storage configured  
- Search index ready  
- Models deployed  


