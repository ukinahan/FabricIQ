## Dynamics 365 + Dataverse + Foundry IQ Integration Flow

### Architecture Overview

```
┌─────────────────────────────────────────────────────────────────────────┐
│                        Microsoft Ecosystem Integration                  │
└─────────────────────────────────────────────────────────────────────────┘

┌──────────────────┐         ┌──────────────────┐         ┌──────────────────┐
│  Dynamics 365    │◄────────│  Microsoft 365   │────────►│  Foundry Agent   │
│  Copilot Chat    │         │  Copilot         │         │  (WorkIQ)        │
│                  │         │  (Teams, Outlook)│         │                  │
└────────┬─────────┘         └──────────────────┘         └────────┬─────────┘
         │                                                         │
         │ Tag & Access                  Publish Agent             │ Query Data
         │ M365 Agents                   via Azure Bot             │ via MCP
         │                                                         │
         └─────────────────────────────────────────────────────────┘
                                       │
                                       ▼
                         ┌─────────────────────────┐
                         │   Microsoft Dataverse   │
                         │  (Common Data Service)  │
                         └─────────────────────────┘
```

---

### Integration Flow: Step-by-Step

#### **Phase 1: Foundry Agent → Dataverse Connection** *IN PROGRESS*

**Location:** Foundry Agent → Tools → Microsoft Dataverse (Preview)

**Requirements:**
- ⏳ **Pending:** `DataverseMCPServerID` (requested from Praveen)
- ✅ Environment URL
- ✅ OAuth Configuration (Microsoft-managed or custom)
- ✅ Audience ID: `userInfo.3a22-a3v9-b96e-23a5c796e1`

**Configuration Screenshot:**

![Dataverse MCP Configuration](Dataverse_MCP_Cofiguration.png)

**Facing issue while calling Dataverse MCP tools, does not route the request to MCP tool**
![Dataverse MCP Issue](DataverseMCP_Issue.png)

---

#### **Phase 2: Foundry Agent → Microsoft 365 Publishing** 🔄 *IN PROGRESS*

**Location:** Foundry Agent → Build → Publish → Teams and Microsoft 365 Copilot

**Requirements Completed:**
- ✅ **Principal ID:** `9fe04a74-caf6-4c26-8f21-ab76e2a526b7`
- ✅ **Tenant ID:** `d1aaa7aa-ce18-49a3-a49b-6ba5142fdd7b`
- ✅ **Azure Bot Service:** `work-iq-agenttesting-ekansh85542`
- ✅ **Agent Name:** Work-IQ-AgentTesting-Ekansh
- ✅ **Version:** 1.0.0

**Requirements Pending:**
- ⏳ Full description (agent responsibilities and actions)
- ⏳ Developer name/organization
- ⏳ Website URL
- ⏳ Terms of use URL
- ⏳ Privacy statement URL

**Configuration Screenshot:**

![Publish Foundry Agent to M365](Publish_Foundry_Agent.png)

![Dynamics 365 Copilot Chat](D365_Copilot.png)

---

### **Authentication & Security**

| Layer | Method | Details |
|-------|--------|---------|
| **Foundry ↔ Dataverse** | OAuth 2.0 | Microsoft-managed token exchange (built-in) |
| **Foundry ↔ M365** | Azure Bot Service | Principal ID-based authentication |
| **Dynamics ↔ M365** | SSO | Single sign-on via Microsoft Entra ID |


#### V1.0 as of 11 May, 2026 