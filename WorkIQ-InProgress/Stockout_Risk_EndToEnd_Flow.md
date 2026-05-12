## **Stock-Out Scenario**

### **Step 1: Identify At-Risk Products**

**👤 User:** "Which products are at risk of stockout, and how can we optimize inventory to avoid shortages?"

```
Flow:
  ↓
🟣 [Foundry Orchestrator] Routes to Data Agent
  ↓
🟢 [Data Agent] Queries inventory database
  ├─ Analyzes current stock levels
  ├─ Calculates daily demand rates
  ├─ Identifies products below reorder point
  └─ Returns at-risk products list
```

**Result:** User now knows WHAT products are at risk (Data Agent's job ✅)

---

### **Step 2: Identify Responsible Stakeholders**

**👤 User:** "Who is responsible for managing these products? Who should I notify about this?"

```
Flow:
  ↓
🟣 [Foundry Orchestrator] Routes to WorkIQ Agent
  ↓
🔵 [WorkIQ Agent] Identifies stakeholders
  ├─ Analyzes products: Paint (2) + Wood Stain (1)
  ├─ Maps to departments:
  │   ├─ Paint products → Paint Department
  │   └─ Wood Stain → Hardware Department
  │
  ├─ Current: Uses predefined stakeholder mapping
  │   ├─ Paint Department → Sarah Chen (Purchasing Lead)
  │   ├─ Paint Department → Robin Chen (Paint Specialist)
  │   └─ Hardware Department → Spencer Wilson (Hardware Manager)
  │
  └─ Future: Will query Organization Hierarchy dynamically
      └─ Filter by location, department, product ownership
```

**Result:** User now knows WHO is responsible (WorkIQ's job ✅)

---

### **Step 3: Notify Responsible Teams via Email**

**👤 User:** "Please notify the responsible stakeholders about these stockout risks via email/Teams Notification."

```
Flow:
  ↓
🔵 [WorkIQ Agent] Prepares notifications
  ├─ Groups stakeholders by department
  │   ├─ Paint Department: Sarah + Robin (send 1 email/Teams Notification)
  │   └─ Hardware Department: Spencer (send 1 email/Teams Notification)
  │
  ├─ Generates email content:
  │   ├─ Subject: Urgent stockout alert
  │   ├─ At-risk products list
  │   ├─ Business impact ?
  │   ├─ Recommended actions ?
  │   └─ Call-to-action ?
  │
  └─ Sends emails using Work IQ Mail tool
  └─ Sends Notification using Work IQ Teams tool
```

**Result:** All stakeholders notified with context (WorkIQ's job ✅)

---

### **Step 4: Schedule a Meeting**

**👤 User:** "Schedule a 30-minute meeting with these stakeholders tomorrow at 10:00 AM to discuss the stockout situation."

```
Flow:
  ↓
🔵 [WorkIQ Agent] Meeting coordination
  ├─ Stakeholders: Sarah, Robin, Spencer + User (Inventory Manager)
  │
  ├─ Check availability using Work IQ Calendar:
  │   ├─ sarah.chen@zavaretail.com - Available ✅
  │   ├─ robin.chen@zavaretail.com - Available ✅
  │   └─ spencer.wilson@zavaretail.com - Available ✅
  │
  ├─ Create meeting:
  │   ├─ Date: May 12, 2026
  │   ├─ Time: 10:00 AM - 10:30 AM
  │   ├─ Duration: 30 minutes
  │   └─ Location: Teams Meeting (virtual)
  │
  └─ Send calendar invites to all participants
```

**Result:** Meeting scheduled with all stakeholders (WorkIQ's job ✅)

---

### **Step 5: Generate and Share Meeting Minutes (MOM)** ?

**👤 User (after meeting ends):** "Generate the minutes of meeting and send them to all participants."

```
Flow:
  ↓
🔵 [WorkIQ Agent] MOM generation
  ├─ Access meeting recording/transcript (Teams)
  ├─ Analyze discussion using AI:
  │   ├─ Extract topics discussed
  │   ├─ Identify decisions made
  │   ├─ Capture action items
  │   └─ Assign ownership
  │
  ├─ Generate formatted MOM document
  └─ Send via Work IQ Mail to all participants
```

**Result:** Complete meeting documentation with action tracking (WorkIQ's job ✅)

---

### **Step 6: Generate Action Summary Document**

**👤 User:** "Create a DOCX file containing a summary of the actions performed."

```
Flow:
  ↓
🔵 [WorkIQ Agent] Document generation and storage
  ├─ Generate action summary document using Work IQ Word:
  │   ├─ Compile all actions taken during the flow
  │   ├─ List stakeholders identified and contacted
  │   ├─ Include meeting details and schedules
  │   ├─ Add email and notification summaries
  │   └─ Create formatted DOCX file
  │
  └─ Auto-upload document using Work IQ OneDrive:
      ├─ Upload to specified OneDrive location
      ├─ Set file permissions for stakeholders
      └─ Generate shareable link
```

**Result:** Complete action summary document created and stored in OneDrive (WorkIQ's job ✅)

---

## **WorkIQ's Specific Role Summary**

| Step | WorkIQ Actions | Tools Used | Why WorkIQ? |
|------|----------------|------------|-------------|
| **1. Product Risk** | ❌ Not involved | N/A | Data Agent handles data queries |
| **2. Stakeholder ID** | ✅ Identifies who's responsible | People database | WorkIQ knows organizational structure |
| **3. Email Notification** | ✅ Sends targeted emails by department | Work IQ Mail | WorkIQ coordinates communication |
| **4. Meeting Scheduling** | ✅ Checks availability, creates meeting | Work IQ Calendar | WorkIQ manages schedules |
| **5. MOM Generation** | ✅ Analyzes meeting, sends summary | Work IQ Mail | WorkIQ documents outcomes |
| **6. Action Summary** | ✅ Creates document and uploads to OneDrive | Work IQ Word + OneDrive | WorkIQ documents and stores workflow |

---

### **What WorkIQ Does NOT Do:**
- ❌ **Data Analysis:** That's Data Agent (Fabric IQ)
- ❌ **Inventory Calculations:** That's Data Agent
- ❌ **Business Rules:** That's Foundry Orchestrator

---

## **WorkIQ Tools Overview**

| **Tool Name** | **POC Status** | **Used For** | **Capabilities** | **Limitations (Preview)** |
|---------------|----------------|--------------|------------------|---------------------------|
| **Work IQ Mail** | ✅ Implemented | • Sending stockout alert emails to stakeholders<br>• Notifying responsible teams about inventory risks<br>• Sharing meeting minutes (MOM) with participants | • Send individual and bulk emails<br>• Draft emails with AI-generated content<br>• Send formatted HTML emails<br>• Track email delivery status | |
| **Work IQ Teams** | ✅ Implemented | • Sending urgent stockout notifications<br>• Alerting stakeholders via Teams channels<br>• Creating groups for team collaboration<br>• Tagging members in messages for visibility | • Send channel messages<br>• Send direct messages to individuals<br>• Create groups and tag members| |
| **Work IQ Calendar** | ✅ Implemented | • Checking stakeholder availability<br>• Scheduling stockout discussion meetings<br>• Coordinating meetings with multiple participants<br>• Creating Teams meeting invites | • Check availability of participants<br>• Schedule meetings with multiple attendees<br>• Send calendar invites<br>• Block time slots<br>• Update or cancel meetings | • Breaks when calling multiple functions simultaneously (e.g., checking availability and creating meeting at the same time)<br>• Does not support automatic meeting recording and transcription when meeting starts |
| **Work IQ Word** | ✅ Implemented | • Creating action summary documents<br>• Documenting workflow actions<br>• Compiling stakeholder and meeting information | • Generate formatted DOCX documents<br>• Template-based document generation<br>• Auto-format with headings and lists<br>• Read and update the docs | • Cannot directly access Word documents without OneDrive/SharePoint link<br>• Requires explicit document path/URL to retrieve content<br>• Must be used with Work IQ OneDrive for reliable document retrieval |
| **Work IQ OneDrive** | ✅ Implemented | • Auto-uploading generated documents<br>• Storing action summary files<br>• Organizing documents in specified locations<br>• Sharing files with stakeholders | • Upload files to OneDrive automatically<br>• Store files in specified folder locations<br>• Share files with stakeholders<br>• Manage file permissions | • Provides document paths/references but cannot read document content directly<br>• More reliable when used together with Work IQ Word tool |
| **Work IQ SharePoint** | ⏸️ Not Used Yet |  |  | |

---

## **Future Enhancement: Dynamic Stakeholder Lookup**

**Current State:**
```
🔵 WorkIQ uses predefined mappings:
Paint Department → Sarah Chen, Robin Chen
Hardware Department → Spencer Wilson
```

**Future State (With Dataverse Connector):**
```
🔵 WorkIQ queries Teams Hierarchy dynamically:


#### V1.0 as of 11 May, 2026 
