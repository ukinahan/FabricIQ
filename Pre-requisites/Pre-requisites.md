# Prerequisites for Building Intelligent Solutions with Microsoft Fabric IQ & Foundry IQ – Hands-on Lab

### ✅ Access Requirements
- Contributor-level permission on the Azure Resource Group or Subscription.

### ✅ Licenses/Capacity
- Microsoft Fabric Capacity (**F8 or F16 SKU**) for individual lab profiles.
- Microsoft 365 Access:
  - Outlook
  - Microsoft Teams
  - Power Automate (Trial License)
 

### ✅ Required Azure Resources  
The following Azure services will be deployed using an **ARM Template**:

- Azure Data Lake Storage Gen2 (ADLS)
- Azure Cosmos DB
- Azure AI Search
- Microsoft Foundry
- Azure OpenAI Service  
  - Model: `gpt-4o`  
  - Embedding Model: `text-embedding-ada-002`

---
### Need to enable Ontology in Fabric tenant

1. **Ontology item (preview)**, **Graph (preview)**, **XMLA endpoints**, and **Data agent item types (preview)** enabled on the tenant.

2. Navigate to [Fabric](app.powerbi.com). Click on **Settings** and select **Admin portal**.

   ![](https://github.com/TechEnablementExperiences/Microsoft-Fabric-and-Foundry-IQ/blob/main/Lab/media/pre-3.png)

3. In the **tenant settings**, enable **Ontology item (preview)**.

    ![](https://github.com/TechEnablementExperiences/Microsoft-Fabric-and-Foundry-IQ/blob/main/Lab/media/pre-2.png)

4. Enable **Graph (preview)**.

    ![](https://github.com/TechEnablementExperiences/Microsoft-Fabric-and-Foundry-IQ/blob/main/Lab/media/pre-3.png)

5. Enable **XMLA endpoints**.

   ![](https://github.com/TechEnablementExperiences/Microsoft-Fabric-and-Foundry-IQ/blob/main/Lab/media/pre-4.png)

6. Enable **Data agent item types (preview)**.

    ![](https://github.com/TechEnablementExperiences/Microsoft-Fabric-and-Foundry-IQ/blob/main/Lab/media/pre-5.png)

---

### ✅ Integration Configuration

**A. Fabric IQ Configuration**

You need to know your:
- **Fabric Workspace Name** (where your Ontology lives)
- **Data Agent Name** (created in Lab 1, Exercise 4)
- **Data Agent URL** (from Fabric admin portal)
- **Lakehouse Name** (where batch data is stored)

**Example:**
```
Workspace: "Zava Retail"
Data Agent: "Zava Inventory Agent"
Lakehouse: "zava_retail_lakehouse"
```

**B. Foundry IQ Configuration**

You need to know your:
- **Foundry Hub ID** (created in Lab 2, Exercise 1)
- **Foundry Project Name** (where agents live)
- **Supervisor Agent Name** (created in Lab 2, Exercise 3)
- **Model Deployment IDs** (gpt-4o for chat and text-embedding-ada-002 for embeddings)

**Example:**
```
Hub: "zava-foundry-hub"
Project: "zava-retail-agents"
Supervisor Agent: "Inventory Supervisor"
```
---