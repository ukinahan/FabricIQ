# Prerequisites for Lab 3: Building Work IQ

**Time to Setup:** 20-30 minutes

---

## What You Need Before Starting

Lab 3 builds directly on **Lab 1 (Fabric IQ)** and **Lab 2 (Foundry IQ)**. You'll need all prerequisites from those labs, plus Work IQ-specific requirements.

---

## ✅ From Previous Labs

### From Lab 1: Fabric IQ
You must have completed:
- ✅ **Workspace** — Fabric workspace created and capacity allocated (F8 or F16 SKU)
- ✅ **Lakehouse** — Data loaded with Stores, Products, Inventory, Campaigns tables
- ✅ **Semantic Model** — Power BI semantic model with relationships
- ✅ **Ontology** — Business ontology created from semantic model
- ✅ **Eventhouse** — Real-time data flowing (inventory signals)
- ✅ **Data Agent** — Fabric Data Agent connected to Ontology

**How to verify:** You should have a working query like:
```
"Which products are at risk of stockout?"
```
And get back real inventory data.

---

### From Lab 2: Foundry IQ
You must have completed:
- ✅ **Foundry Hub & Project** — Provisioned in Microsoft Foundry
- ✅ **LLM Models** — Deployed (gpt-4o-mini for chat, text-embedding-ada-002 for embeddings)
- ✅ **Foundry Agents** — Supervisor Agent and at least one specialist agent created
- ✅ **Tool Calling** — Agents can call Fabric Data Agents for structured data
- ✅ **Knowledge Sources** — Enterprise documents integrated (policies, procedures)

**How to verify:** You should be able to ask an agent:
```
"Which stores have stockout risks and what actions do you recommend?"
```
And get back intelligent reasoning based on Fabric IQ data.

---

## ✅ New: Work IQ Requirements

### A. System Requirements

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

### B. Microsoft 365 Access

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

**How to verify:** You can send an email from your account and access Teams.

---

### C. Work IQ Installation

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

### D. Microsoft 365 Admin Consent (Required)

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
- Provide them with: [Tenant Administrator Enablement Guide](../../ADMIN-INSTRUCTIONS.md)

**How to verify:** After consent is granted, running a Work IQ command should not show permission errors:
```bash
workiq ask -q "Show my upcoming meetings"
```

---

## ✅ Integration Configuration

### A. Fabric IQ Configuration

You need to know your:
- **Fabric Workspace Name** (where your Ontology lives)
- **Data Agent Name** (created in Lab 1, Exercise 6)
- **Data Agent URL** (from Fabric admin portal)
- **Lakehouse Name** (where batch data is stored)

**Example:**
```
Workspace: "Zava Retail"
Data Agent: "Zava Inventory Agent"
Lakehouse: "zava_retail_lakehouse"
```

### B. Foundry IQ Configuration

You need to know your:
- **Foundry Hub ID** (created in Lab 2, Exercise 1)
- **Foundry Project Name** (where agents live)
- **Supervisor Agent Name** (created in Lab 2, Exercise 2)
- **Model Deployment IDs** (gpt-4o-mini and embeddings)

**Example:**
```
Hub: "zava-foundry-hub"
Project: "zava-retail-agents"
Supervisor Agent: "Inventory Supervisor"
```

### C. Work IQ Configuration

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

## ✅ Ready Check Checklist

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

## Troubleshooting Setup Issues

### Issue: "Node.js not found"
**Solution:**
1. Install Node.js from nodejs.org
2. Restart your terminal
3. Verify: `node --version`

### Issue: "Work IQ installation fails"
**Solution:**
```bash
# Clear npm cache
npm cache clean --force

# Try again
npm install -g @microsoft/workiq

# Or use npx directly (no install needed)
npx -y @microsoft/workiq mcp
```

### Issue: "Permission denied when accessing Microsoft 365"
**Solution:**
1. Verify tenant admin consent was granted
2. Check with your Microsoft 365 administrator
3. Provide them with: [ADMIN-INSTRUCTIONS.md](../../ADMIN-INSTRUCTIONS.md)
4. Clear Work IQ auth cache: `workiq clear-cache`

### Issue: "Cannot find Fabric Data Agent"
**Solution:**
1. Go to Power BI workspace
2. Look for "Data Agents" section
3. Verify the agent is published (not draft)
4. Copy the exact URL and update `config.json`

### Issue: "Foundry agent not responding"
**Solution:**
1. Go to Microsoft Foundry portal
2. Check agent deployment status
3. Verify LLM models are deployed
4. Check agent logs for errors

---

## Next Steps

Once all prerequisites are verified:

1. Go to **Lab 3 Overview** → [Lab 3 Overview.md](Lab%203%20Overview.md)
2. Start with **Exercise 1** → [Exercise 1 - Identify Stockout Risks](Exercise%201%20-%20Identify%20Stockout%20Risks/Exercise%201%20-%20Identify%20Stockout%20Risks%20with%20AI%20Agents.md)

---

## Support

If you get stuck:

1. **Work IQ Help:**
   - Docs: https://github.com/microsoft/work-iq
   - Issues: https://github.com/microsoft/work-iq/issues

2. **Fabric IQ Help:**
   - Go back to Lab 1 and verify Ontology is working

3. **Foundry IQ Help:**
   - Go back to Lab 2 and verify agents are deployed

4. **Microsoft 365 Help:**
   - Contact your tenant administrator
   - Check Microsoft 365 health dashboard

---

## Estimated Setup Time

- **If everything is already installed:** 5 minutes (just verify)
- **If you need to install Node.js:** 15 minutes
- **If you need admin consent:** 20-30 minutes (depends on approval)
- **If you need to reconfigure from scratch:** 45 minutes

**Total:** 5-45 minutes depending on starting point

---

You're almost ready! Verify the checklist above, then proceed to Lab 3.
