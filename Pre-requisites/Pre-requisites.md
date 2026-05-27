# Prerequisites for Building Intelligent Solutions with Microsoft Work IQ – Hands-on Lab

## ✅ Access Requirements
- Contributor-level permission on the Azure Resource Group or Subscription.

## ✅ Licenses/Capacity
- Microsoft Fabric Capacity (**F8 or F16 SKU**) for individual lab profiles.
- Microsoft 365 Copilot Business
- Exchange Online Kiosk
- Microsoft Teams Essentials
- One Drive for Business
- Power BI Pro (**Optional**)
 

## ✅ Required Azure Resources  
The following Azure services will be deployed using an **ARM Template**:

- Microsoft AI Foundry
  - AI Foundry Hub
  - AI Foundry Project
- Azure OpenAI Service  
  - Model: `gpt-4o`  

## AAD Users Hierarchy Setup

Please ensure the following prerequisite configurations are completed in lab tenant environment.

### 1. Create Required Entra ID (Azure AD) Users

Create the following users in your Microsoft Entra ID tenant with the specified hierarchy:

```text
Ashley (Store Manager)
├── Robin (Store Associate)
└── Ryan (Store Associate)

```


### Required Hierarchy

- Ashley should be configured as the **manager**
- Robin and Ryan should **report to Ashley**

This hierarchy is required because the agent leverages organizational reporting structure and user-role relationships during retail workflow interactions.

---

### 2. Assign Required Licenses and Access

Assign the following licenses and application access to the created users:

| User   | Required Access                                 |
| ------ | ----------------------------------------------- |
| Ashley | Microsoft 365 Copilot, Microsoft Teams, Outlook |
| Ryan   | Microsoft Teams, Outlook, OneDrive              |
| Robin  | Microsoft Teams, Outlook, OneDrive              |

---

### 3. Configure Orders Data in Fabric Data Agent

The orders dataset connected with the Fabric Data Agent must contain orders mapped to the created users.

### Example Orders Mapping

| Order ID | Assigned User |
| -------- | ------------- |
| ORD-1001 | Robin         |
| ORD-1002 | Ryan          |
| ORD-1003 | Ashley        |

This mapping enables the agent to:

* Retrieve user-specific orders

---

### 4. Lab User Login Instructions

Each lab participant should:

1. Sign in using the `Ashley` account created for their lab profile.
2. Access the `Microsoft-IQ-Workflow` chat experience.
3. Start interacting with the agent using the provided retail scenario prompts and follow-up questions.

The Ashley account acts as the Store Manager persona for the lab workflow demonstrations.

---

### Important Notes

### Unique Users Required Per Lab

The following three AAD users are required for every lab profile:

* Ashley
* Robin
* Ryan

Since all labs will use a shared tenant, ensure that user accounts are unique for each lab instance.

---
### Recommended Naming Convention

It is recommended to use a suffix for each lab profile to avoid conflicts.

### Example

```text id="0mtc5w"
Ashley_Lab01
Robin_Lab01
Ryan_Lab01
```

Similarly:

```text id="l6d9pq"
Ashley_Lab02
Robin_Lab02
Ryan_Lab02
```

 
---

### Automation Support

A **PowerShell script** is available to:

- Create the three AAD users automatically  
- Assign the correct **manager hierarchy**  
- Ensure consistency across all lab environments  

This helps simplify setup and avoids manual configuration errors.


---
## Need to enable items in Fabric tenant

1. **XMLA endpoints**, and **Data agent item types (preview)** enabled on the tenant.

2. Navigate to [Fabric](app.powerbi.com). Click on **Settings** and select **Admin portal**.

   ![](/Lab/media/pre-1.png)

<!--
3. In the **tenant settings**, enable **Ontology item (preview)**.

    ![](/Lab/media/pre-2.png)

4. Enable **Graph (preview)**.

    ![](/Lab/media/pre-3.png)

 -->

3. Enable **XMLA endpoints**.

   ![](/Lab/media/pre-4.png)

4. Enable **Data agent item types (preview)**.

    ![](/Lab/media/pre-5.png)

---

<!--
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
-->

## Lab : Work IQ - Additional Prerequisites

**Time to Setup:** 20-30 minutes


<!--

### ✅ Prerequisites from Previous Labs

Lab 3 builds directly on **Lab 1 (Fabric IQ)** and **Lab 2 (Foundry IQ)**. You must have completed both previous labs before starting Lab 3.

**From Lab 1: Fabric IQ**
- ✅ **Workspace** — Fabric workspace created and capacity allocated (F8 or F16 SKU)
- ✅ **Lakehouse** — Data loaded with Stores, Products, Inventory, Campaigns tables
- ✅ **Semantic Model** — Power BI semantic model with relationships
- ✅ **Ontology** — Business ontology created from semantic model
- ✅ **Eventhouse** — Real-time data flowing (inventory signals)
- ✅ **Data Agent** — Fabric Data Agent connected to Ontology

**From Lab 2: Foundry IQ**
- ✅ **Foundry Hub & Project** — Provisioned in Microsoft Foundry
- ✅ **LLM Models** — Deployed (gpt-4o-mini for chat, text-embedding-ada-002 for embeddings)
- ✅ **Foundry Agents** — Supervisor Agent and at least one specialist agent created
- ✅ **Tool Calling** — Agents can call Fabric Data Agents for structured data
- ✅ **Knowledge Sources** — Enterprise documents integrated (policies, procedures)

---

### ✅ Work IQ Specific Requirements

**A. System Requirements**

**Operating System:**
- Windows 10/11, macOS, or Linux
- Administrator access (for npm package installation)

**Development Tools:**
- **Node.js 18+** ([Download](https://nodejs.org/))
- **npm** (comes with Node.js)
- **Git** (optional, for cloning repositories)

**Verify Installation:**
```bash
node --version    # Should show v18.0.0 or higher
npm --version     # Should show 9.0.0 or higher
```

---

**B. Microsoft 365 Access**

**Required Accounts:**
- Microsoft 365 account with access to:
  - ✅ **Outlook** — Email access (for sending/receiving notifications)
  - ✅ **Microsoft Teams** — For task assignments and notifications
  - ✅ **SharePoint/OneDrive** — For document updates and tracking
  - ✅ **Microsoft 365 Admin Center** — For granting consent (admin only)

**Required Permissions:**
- Mail.Read, Mail.Send
- Calendars.Read, Calendars.Write
- Files.Read, Files.Write
- Teams.Create, TeamsAppInstallation.Manage
- Directory.Read.All (requires admin consent)

---

**C. Work IQ Installation**

**Option 1: GitHub Copilot CLI (Recommended)**

If you have GitHub Copilot CLI installed:

```bash
copilot

/plugin marketplace add microsoft/work-iq
/plugin install workiq@work-iq
```

**Verify:** 
```bash
copilot
workiq ask -q "What is my name?"
```

You should be prompted to authenticate and then get a response with your name.

---

**Option 2: Standalone MCP Server (VS Code)**

If you use VS Code with MCP server support:

```bash
npm install -g @microsoft/workiq
# Or use npx without installing:
npx -y @microsoft/workiq mcp
```

Add to VS Code `settings.json`:
```json
{
  "mcpServers": {
    "workiq": {
      "command": "npx",
      "args": ["-y", "@microsoft/workiq@latest", "mcp"]
    }
  }
}
```

**Verify:**
```bash
workiq version
```

---

**D. Microsoft 365 Admin Consent (Required)**

Work IQ needs permission to access your Microsoft 365 data. This requires **tenant administrator consent**.

**If you are the tenant admin:**

1. Go to this one-click consent URL:
   ```
   https://login.microsoftonline.com/common/oauth2/v2.0/authorize?
   client_id=YOUR_CLIENT_ID&
   scope=Mail.Read%20Calendars.Read%20Files.Read%20Directory.Read.All&
   redirect_uri=http://localhost:3000&
   response_type=code
   ```

2. Click "Accept" when prompted
3. Grant admin consent for your organization

**If you are NOT the tenant admin:**
- Contact your Microsoft 365 administrator
- Ask them to grant admin consent for the Work IQ application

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
- **Model Deployment IDs** (gpt-4o-mini and embeddings)

**Example:**
```
Hub: "zava-foundry-hub"
Project: "zava-retail-agents"
Supervisor Agent: "Inventory Supervisor"
```

**C. Work IQ Configuration**

Create or update: `~/.workiq/config.json`

```json
{
  "tenant": {
    "tenantId": "YOUR_TENANT_ID",
    "domain": "zava.com"
  },
  "fabric": {
    "workspace": "Zava Retail",
    "dataAgent": "Zava Inventory Agent",
    "lakehouse": "zava_retail_lakehouse"
  },
  "foundry": {
    "hub": "zava-foundry-hub",
    "project": "zava-retail-agents",
    "supervisorAgent": "Inventory Supervisor"
  },
  "m365": {
    "notificationChannel": "teams",
    "defaultApprover": "ashley.rodriguez@zava.com"
  }
}
```

**Find Your Tenant ID:**
```bash
# Option 1: From Azure Portal
# Settings → Properties → Tenant ID

# Option 2: From PowerShell
Connect-MgGraph
(Get-MgOrganization).Id

# Option 3: From M365 Admin Center
# Settings → Org Settings → Organization profile
```

---

### ✅ Ready Check for Lab 3

Before starting Lab 3, verify all of these:

| Item | Status | How to Verify |
|------|--------|--------------|
| Node.js 18+ installed | ✅ | `node --version` |
| npm installed | ✅ | `npm --version` |
| Work IQ installed | ✅ | `workiq version` |
| Work IQ can access M365 | ✅ | `workiq ask -q "Who am I?"` |
| Fabric workspace exists | ✅ | Go to app.powerbi.com, see workspace |
| Ontology created | ✅ | Can query: "Show me inventory levels" |
| Foundry Hub exists | ✅ | Go to Microsoft Foundry portal |
| Supervisor Agent created | ✅ | Can ask it a question |
| Data Agent working | ✅ | Fabric IQ returns results |
| Tenant admin consent granted | ✅ | No "Permission denied" errors |
| Config file created | ✅ | File: `~/.workiq/config.json` |

---

### Estimated Setup Time for Lab 3

- **If everything is already installed:** 5 minutes (just verify)
- **If you need to install Node.js:** 15 minutes
- **If you need admin consent:** 20-30 minutes (depends on approval)
- **If you need to reconfigure from scratch:** 45 minutes

-->

**Total:** 5-45 minutes depending on starting point
