## **Workforce Management Scenario — Sick Leave Coverage & Auto-Assignment Policy**

> **Scenario Overview:**
> This workflow demonstrates how the **Supervisor Agent** coordinates with the **Work-IQ-Orchestrator-Agent**, which orchestrates multiple specialized sub-agents:
> - **Hierarchy Agent** → WorkIQ Users tools (organizational structure)
> - **Communication Agent** → Mail, Teams, Calendar tools (availability & notifications)
> - **Inventory Agent** → Fabric Data Agent (business impact analysis)
> - **Summarizer Agent** → Comprehensive response compilation
> - **SOP Agent** → Work IQ Word, Work IQ OneDrive tools (SOP document creation & management)

---

### **Organizational Context**

**User:** Ashley (Store Manager)  
**Team Structure:**
```json
{
  "hierarchy": {
    "name": "Ashley",
    "email": "Ashley@TechEnablementExperiences.onmicrosoft.com",
    "role": "Store Manager",
    "subordinates": [
      {
        "name": "Robin",
        "email": "Robin@TechEnablementExperiences.onmicrosoft.com",
        "role": "Store Associate"
      },
      {
        "name": "Ryan",
        "email": "Ryan@TechEnablementExperiences.onmicrosoft.com",
        "role": "Store Associate"
      }
    ]
  }
}
```

This hierarchy is dynamically retrieved by the **Hierarchy Agent** using Work IQ Users tools at the start of each priority check to ensure context-aware responses.

---

### **Step 1: Identify Today's Priorities & Staffing Disruptions**

**👤 User:** "What are my priorities for today?"

```
Flow:
  ↓
🔵 [Supervisor-Agent] Routes to WorkIQ Orchestrator
  ↓
🟡 [Work-IQ-Orchestrator-Agent] Analyzes priority request
  └─ Routes to Hierarchy-Agent to understand reporting structure
  ↓
👥 [Hierarchy-Agent] Retrieves organizational hierarchy
  ├─ Tool used: Work IQ Users
  ├─ Identifies user: Ashley (Store Manager)
  ├─ Retrieves subordinates:
  │   ├─ Robin (Store Associate)
  │   └─ Ryan (Store Associate)
  │
  └─ Routes to Communication Agent for availability and notifications check
  ↓
📨 [Communication Agent] Checks availability and communications
  ├─ Tools used: Work IQ Mail + Work IQ Teams + Work IQ Calendar
  ├─ Scans email for sick leave notifications (finds Robin's email)
  ├─ Checks Teams messages for absence alerts (finds Robin's chat)
  ├─ Retrieves today's calendar schedule:
  │   ├─ 6:00–7:00 AM: Shipment Closure Meeting (organized by Ryan)
  │   ├─ 7:30–8:30 AM: Daily Order Intake Review (organized by Ryan)
  │   ├─ 9:00–9:30 AM: Meeting 2 (initiated by Robin)
  │   └─ 11:00–11:30 AM: Meeting 1 (initiated by Robin)
  │
  └─ Routes to Summarizer Agent for final response
  ↓
📊 [Summarizer-Agent] Compiles comprehensive priority summary
  ├─ Synthesizes staffing status (Robin absent, Ryan available)
  ├─ Highlights schedule conflicts (Robin's meetings need reassessment)
  └─ Provides actionable recommendations
```

**Workflow Response:**

*Robin is out on sick leave today and has already informed you via email and chat, so their tasks may need reassessment. Ryan is available to assist. Additionally, you have a busy schedule with several meetings planned:*

*6:00–7:00 AM: A "Shipment Closure Meeting" on your calendar, organized by Ryan.*  
*7:30–8:30 AM: A "Daily Order Intake Review" also from Ryan.*  
*9:00–9:30 AM: "Meeting 2" initiated by Robin.*  
*11:00–11:30 AM: "Meeting 1" also with Robin.*

*Given Robin's absence, it might be worth reassessing plans for the meetings they initiated, along with reassigning their responsibilities for the day.*

*Would you like me to review Robin's tasks for reassignment or notify the team of their absence?*

**Result:** User receives comprehensive priority overview including staffing status, detailed schedule, and proactive recommendations for handling the disruption (Multi-agent coordination ✅)

---

### **Step 2: Assess Impact of Robin's Leave**

**👤 User:** "What is the impact of Robin on leave?"

```
Flow:
  ↓
🔵 [Supervisor-Agent] Routes to Inventory-Agent
  ↓
📦 [Inventory-Agent] Analyzes business impact of staffing disruption
  ├─ Tool used: Fabric Data Agent
  ├─ Queries orders assigned to Robin across all statuses
  ├─ Calculates financial risk:
  │   ├─ Total assigned orders: 655
  │   ├─ Revenue at risk: $14,440.08
  │   └─ Status breakdown: open, in-progress, unfulfilled orders
  │
  └─ Routes to Summarizer Agent for impact summary
  ↓
📊 [Summarizer-Agent] Compiles business impact analysis
  ├─ Synthesizes order impact (655 orders affected)
  ├─ Highlights financial risk ($14,440.08 in revenue)
  └─ Provides actionable recommendation for task reassignment
```

**Workflow Response:**

*Robin's leave impacts 655 total assigned orders across all statuses, with $14,440.08 in revenue at risk from open, in-progress, or unfulfilled orders. These tasks may require reassignment or delay management to avoid fulfillment risks.*

*Would you like me to notify Ryan to cover some of Robin's responsibilities?*

**Result:** User receives quantified business impact analysis with clear financial and operational metrics for informed decision-making (Multi-agent coordination ✅)

---

### **Step 3: Block Calendar & Notify Ryan**

**👤 User:** "Block the calendar Ryan for the day and notify him regarding this blockage."

```
Flow:
  ↓
🔵 [Supervisor-Agent] Routes to Work-IQ-Orchestrator
  ↓
🟡 [Work-IQ-Orchestrator-Agent] Analyzes calendar management request
  └─ Routes to Hierarchy-Agent for team context
  ↓
👥 [Hierarchy-Agent] Validates team member context
  ├─ Tool used: Work IQ Users
  ├─ Confirms Ryan as subordinate of Ashley
  └─ Routes to Communication Agent for calendar and notification
  ↓
📨 [Communication Agent] Handles calendar blocking and notification preparation
  ├─ Tools used: Work IQ Calendar
  ├─ Checks Ryan's current calendar schedule
  ├─ Identifies meetings and commitments for the day
  ├─ Prepares calendar blockage and notification details
  └─ Routes to Summarizer Agent for response
  ↓
📊 [Summarizer-Agent] Compiles confirmation request
  ├─ Synthesizes calendar availability information
  └─ Provides confirmation prompt for user approval
```

**Workflow Response:**

*Ryan's calendar can be blocked for the day, and I can notify him accordingly regarding this adjustment. Would you like me to proceed with both these actions now?*

---

**👤 User:** "Yes, go ahead and notify him via mail."

```
Flow:
  ↓
🔵 [Supervisor-Agent] Routes to Work-IQ-Orchestrator
  ↓
🟡 [Work-IQ-Orchestrator-Agent] Executes approved calendar and notification action
  └─ Routes to Communication Agent for execution
  ↓
📨 [Communication Agent] — Step 1: Block Calendar
  ├─ Tool used: Work IQ Calendar
  ├─ Blocks Ryan's calendar for the entire day
  └─ Marks time as unavailable for new meetings
  ↓
📨 [Communication Agent] — Step 2: Send Email Notification
  ├─ Tool used: Work IQ Mail
  ├─ Composes email notification about calendar blockage
  ├─ Includes details about reason (covering Robin's responsibilities)
  ├─ Sends email to Ryan
  └─ Routes to Summarizer Agent for confirmation
  ↓
📊 [Summarizer-Agent] Compiles action confirmation
  └─ Confirms successful completion of calendar block and notification
```

**Workflow Response:**

*Ryan has been notified via mail regarding the calendar blockage, and the required information has been sent successfully. Let me know if further action is needed!*


**Result:** Calendar management and notification completed with user approval workflow (Multi-agent coordination ✅)

---

### **Step 5: Create Standard Operating Procedure (SOP) Document**

**👤 User:** "Now, create a Standard Operating Procedure SOP. If more than 20 orders are impacted, approval is required; if 20 or fewer orders are impacted, the orders can be auto-assigned."

```
Flow:
  ↓
� [Supervisor-Agent] Routes to Work-IQ-Orchestrator
  ↓
🟡 [Work-IQ-Orchestrator-Agent] Identifies SOP document creation request
  └─ Routes to SOP Agent for document creation
  ↓
📋 [SOP-Agent] Creates formal SOP document
  ├─ Tools used: Work IQ Word + Work IQ OneDrive
  ├─ Creates new Word document: "Standard Operating Procedure(25-05-2026).docx"
  ├─ Documents threshold-based approval rules:
  │   ├─ > 20 impacted orders → Manager approval required
  │   └─ ≤ 20 impacted orders → Auto-assign qualified backup
  │
  ├─ Includes:
  │   ├─ Policy overview and purpose
  │   ├─ Approval workflow criteria
  │   ├─ Auto-assignment conditions
  │   ├─ Implementation date (25 May 2026)
  │
  ├─ Saves document to using Work IQ OneDrive tool
  ├─ Generates shareable document link
  └─ Routes to Summarizer Agent for confirmation
  ↓
📊 [Summarizer-Agent] Compiles SOP creation confirmation
  ├─ Confirms document creation with title and conditions
  └─ Provides access link to document
```

**Workflow Response:**

*The Standard Operating Procedure (SOP) titled "Standard Operating Procedure(25-05-2026).docx" has already been created with the specific condition:*

- *If more than 20 orders are impacted, approval is required.*
- *If 20 or fewer orders are impacted, the orders can be auto-assigned without further approval.*

*You can access and modify the document as needed via this link: [Standard Operating Procedure Document](link). Let me know if you need any further assistance!*

**Result:** Formal SOP document created and accessible for team-wide policy enforcement (SOP Agent's job ✅)

---

## **Complete Workflow Summary — Agent & Sub-Agent Routing**

| Step | User Query | Routed To | Sub-Agent | Tool(s) Used | Action Performed |
|------|------------|-----------|-----------|--------------|------------------|
| **1a** | What are my priorities today? | 🔵 Supervisor Agent → 🟡 Work-IQ-Orchestrator | Hierarchy | Work IQ Users | Retrieve organizational hierarchy (Ashley, Robin, Ryan) |
| **1b** | (continued) | 📨 Communication Agent (via Work-IQ Orch) | Communication | Work IQ Mail + Teams + Calendar | Check email/Teams for sick leave notifications, retrieve today's schedule |
| **1c** | (continued) | 📊 Summarizer Agent (via Work-IQ Orch) | Summarizer | N/A | Compile priority summary with staffing status, schedule, and recommendations |
| **2a** | What is impact of Robin on leave? | 🔵 Supervisor Agent → 📦 Inventory Agent | Inventory | Fabric Data Agent | Query Robin's assigned orders, calculate financial risk (655 orders, $14,440.08) |
| **2b** | (continued) | 📊 Summarizer Agent (via Inventory Agent) | Summarizer | N/A | Compile business impact analysis with operational and financial metrics |
| **3a** | Block Ryan's calendar for the day | 🔵 Supervisor Agent → 🟡 Work-IQ-Orchestrator | Hierarchy + Communication | Work IQ Users + Calendar | Check Ryan's calendar, prepare blockage details, provide confirmation prompt |
| **3b** | (User approves via mail) | 📨 Communication Agent (via Work-IQ Orch) | Communication | Work IQ Calendar | Block Ryan's calendar for entire day |
| **3c** | (continued) | 📨 Communication Agent (via Work-IQ Orch) | Communication | Work IQ Mail | Send email notification to Ryan about calendar blockage |
| **4a** | Block calendar for Paint Dept | 🟠 Operations Agent | N/A | Staffing System | Create reassignment record, assign Ryan to Paint Dept |
| **4b** | (continued) | 📨 Communication Agent (via Work-IQ Orch) | Communication | Work IQ Calendar | Block calendar, add to Robin's meetings, deprioritize conflicts |
| **4c** | (continued) | 📨 Communication Agent (via Work-IQ Orch) | Communication | Work IQ Mail + Teams | Notify Ryan, Paint team, affected order stakeholders |
| **4d** | (continued) | 📁 Files Agent (via Work-IQ Orch) | Files | Work IQ SharePoint | Document assignment per SOP (Version 1) |
| **5a** | Create SOP document | 🔵 Supervisor Agent → 🟡 Work-IQ-Orchestrator | SOP | Work IQ Word + OneDrive | Create "Standard Operating Procedure(25-05-2026).docx" with approval thresholds |
| **5b** | (continued) | 📊 Summarizer Agent (via Work-IQ Orch) | Summarizer | N/A | Compile SOP creation confirmation with document link |

