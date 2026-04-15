# Exercise 1: Provision the Work IQ

**Time:** 30-45 minutes

**Goal:** Install and configure Work IQ to connect with Fabric IQ and Foundry IQ, then use Copilot to analyze real-time inventory data and identify products at risk of stockout.

---

## Business Context

Work IQ serves as the execution bridge between AI intelligence and real-world business actions. By provisioning Work IQ, you enable:

- **Context-aware AI** that understands organizational roles and responsibilities
- **Natural language queries** that connect to trusted business data
- **Seamless integration** between Microsoft 365 and enterprise intelligence
- **Real-time operational awareness** without manual system switching

This exercise establishes the foundation for intelligent, automated workflows that will be built in subsequent exercises.

---

## What You'll Do

Ashley (Store Manager) logs into Microsoft 365 Copilot and asks:

> "Which products are at risk of stockout, and how can we avoid shortages?"

Copilot, powered by **Work IQ** and grounded in **Fabric IQ**, will:
- Connect to the Fabric IQ Ontology
- Analyze inventory levels, sales velocity, and supplier lead times
- Identify high-demand products at risk
- Flag customer orders that may be impacted

By the end, Ashley has **real-time visibility** into inventory risks — without writing SQL or switching between systems.

---

## Architecture for This Exercise

```
Ashley (Store Manager)
         ↓
    Copilot Chat
         ↓
    Work IQ Context Layer
    (Identifies Ashley, finds relevant M365 data)
         ↓
    Fabric IQ Ontology Query
    (Inventory, Sales, Supplier data)
         ↓
    Foundry IQ Agent
    (Analyzes risk, prepares insights)
         ↓
    Result: Risk Report with At-Risk Products
```

---

## Prerequisites for This Exercise

Before starting, ensure you have:

✅ **Fabric IQ Setup** from Lab 1
- Ontology created with Stores, Products, Inventory entities
- Data Agent connected to Ontology
- Real-time inventory data flowing into Eventhouse

✅ **Foundry IQ Setup** from Lab 2
- Foundry Hub and Project provisioned
- LLM models deployed (gpt-4o-mini)
- Supervisor Agent created

✅ **System Requirements**
- Windows 10/11, macOS, or Linux with administrator access
- Microsoft 365 account with Outlook and Teams access

---

## Task 1.1: Install and Configure Work IQ

**Objective:** Install Work IQ plugin and verify the development environment is properly configured.

### Step 1: Verify Node.js Installation

**Why this matters:** Work IQ requires Node.js 18 or higher to run. This step ensures your environment meets the minimum requirements.

Open a terminal (Command Prompt on Windows, Terminal on macOS/Linux) and run:

```bash
node --version
npm --version
```

**Expected Output:**
```
v18.0.0 (or higher)
9.0.0 (or higher)
```

**Screenshot guidance:** Take a screenshot showing the terminal with version numbers displayed.

**If Node.js is not installed:**
1. Navigate to [nodejs.org](https://nodejs.org/)
2. Download the LTS (Long Term Support) version
3. Run the installer and follow the installation wizard
4. Restart your terminal and verify installation again

---

### Step 2: Install Work IQ Plugin (GitHub Copilot CLI)

**Why this matters:** The Work IQ plugin enables Copilot to interact with Microsoft 365 and enterprise data sources.

**Option 1: Using GitHub Copilot CLI (Recommended)**

If you have GitHub Copilot CLI installed:

```bash
copilot

/plugin marketplace add microsoft/work-iq

/plugin install workiq@work-iq
```

**Screenshot guidance:** Capture the terminal showing successful plugin installation with confirmation message.

---

**Option 2: Standalone MCP Server (VS Code)**

If you use VS Code with MCP server support:

```bash
npx -y @microsoft/workiq mcp
```

**Navigation steps:**
1. Open VS Code
2. Press `Ctrl+Shift+P` (Windows/Linux) or `Cmd+Shift+P` (macOS)
3. Type "Preferences: Open Settings (JSON)"
4. Add the mcpServers configuration
5. Save the file
6. Restart VS Code

---

### Step 3: Accept EULA and Configure Authentication

**Why this matters:** The End User License Agreement must be accepted before using Work IQ. Authentication setup enables secure access to Microsoft 365 and enterprise data.

On first use, accept the End User License Agreement:

```bash
workiq accept-eula
```

You'll be prompted with:
```
Do you accept the EULA? (Y/n): Y
```

**Screenshot guidance:** Capture the EULA acceptance confirmation message.

---

## Task 1.2: Connect Copilot to Fabric IQ Ontology

**Objective:** Configure Work IQ to query your Fabric IQ Data Agent and establish the connection between Work IQ and Foundry IQ agents.

### Step 1: Identify Your Fabric IQ Data Agent

**Why this matters:** The Data Agent provides the connection to your business ontology, enabling natural language queries over trusted enterprise data.

From **Lab 1, Exercise 4**, you created a **Fabric Data Agent** connected to your Ontology.

**Navigation steps to find your Data Agent:**

1. Open your web browser and navigate to [Power BI](https://app.powerbi.com)
2. Sign in with your Microsoft 365 credentials
3. In the left navigation pane, locate and click on your Fabric workspace (created in Lab 1)
4. Look for the **Data Agents** section in the workspace
5. Click on your Data Agent (e.g., "Zava Inventory Agent")
6. In the Data Agent details page, locate the **Settings** or **Properties** section
7. Copy the **Agent URL** and **Agent ID**

**Screenshot guidance:** Capture the Data Agent details page showing the agent name, URL, and configuration.

**Example values to note:**
```
Data Agent Name: Zava Inventory Agent
Agent ID: <agent-id-guid>
URL: https://fabric.powerbi.com/...agents/zava-inventory-agent
Workspace: Zava Retail
```

---

### Step 2: Configure Work IQ to Query the Agent

**Why this matters:** This configuration file tells Work IQ how to connect to both your Fabric IQ Data Agent and Foundry IQ agents, enabling the complete 3 IQ integration.

Work IQ needs to know how to reach your Fabric IQ data agent and Foundry IQ agents.

**Navigation steps:**

1. Create a new directory for your Work IQ configuration:
   ```bash
   mkdir -p ~/.workiq
   cd ~/.workiq
   ```

2. Create a configuration file named `config.json`:
   ```bash
   # On Windows (Command Prompt):
   notepad config.json
   
   # On macOS/Linux:
   nano config.json
   # or
   vim config.json
   ```

3. Add the following configuration (replace placeholders with your actual values):

```json
{
  "tenant": {
    "tenantId": "YOUR_TENANT_ID",
    "domain": "your-company.com"
  },
  "fabric": {
    "workspace": "Zava Retail",
    "dataAgent": "Zava Inventory Agent",
    "dataAgentUrl": "https://fabric.powerbi.com/api/data-agents/YOUR_AGENT_ID",
    "lakehouse": "zava_retail_lakehouse"
  },
  "foundry": {
    "hub": "zava-foundry-hub",
    "project": "zava-retail-agents",
    "supervisorAgent": "Inventory Supervisor",
    "agentEndpoint": "https://foundry.azure.com/api/agents/YOUR_AGENT_ID"
  },
  "m365": {
    "notificationChannel": "teams",
    "defaultApprover": "ashley.rodriguez@zava.com"
  }
}
```

4. Save the file:
   - In Notepad: File → Save
   - In nano: Press `Ctrl+X`, then `Y`, then `Enter`
   - In vim: Press `Esc`, type `:wq`, press `Enter`

**How to find your Tenant ID:**

**Option 1: From Azure Portal**
1. Navigate to [portal.azure.com](https://portal.azure.com)
2. Search for "Azure Active Directory" or "Microsoft Entra ID"
3. Click on "Properties" in the left menu
4. Copy the "Tenant ID" value

**Option 2: From Microsoft 365 Admin Center**
1. Navigate to [admin.microsoft.com](https://admin.microsoft.com)
2. Go to Settings → Org Settings → Organization profile
3. Find and copy the "Tenant ID"

**Screenshot guidance:** Capture the config.json file with your configuration (mask sensitive IDs if sharing).

---

### Step 3: Test Connection to Fabric IQ

**Why this matters:** This verification step confirms that Work IQ can successfully communicate with your Fabric IQ ontology and retrieve business data.

Run a test query to confirm Work IQ can reach your Fabric IQ ontology:

```bash
workiq ask -q "What is the current inventory level for premium paint kits?"
```

**Expected Output:**
```
Work IQ Agent
Querying Fabric IQ Ontology...
Connected to: Zava Inventory Agent
Workspace: Zava Retail

Result:
- Premium Paint Kit: 45 units in stock
- Location: Holiday Mall Store
- Demand (Last 24h): 12 units/day
- Days to Stockout: ~3.75 days
- Status: ⚠️ MEDIUM RISK
```

**Screenshot guidance:** Capture the terminal showing the successful query and results.

**If this succeeds:** ✅ Work IQ is connected to Fabric IQ

**Troubleshooting if connection fails:**

1. **Error: "Cannot find Data Agent"**
   - Verify the dataAgentUrl in config.json is correct
   - Ensure the Data Agent is published (not in draft mode) in Power BI
   - Check that you have read access to the Fabric workspace

2. **Error: "Authentication failed"**
   - Run `workiq auth login` again
   - Verify your Microsoft 365 account has access to the workspace
   - Check that tenant admin consent has been granted

3. **Error: "No data returned"**
   - Verify the Ontology includes Products and Inventory entities
   - Check that data is loaded in the Lakehouse (from Lab 1)
   - Ensure Eventhouse is receiving real-time data

---

## Task 1.3: Identify Stockout Risks

### Step 1: Query for At-Risk Products

Ashley asks Copilot for a risk analysis. Run this query:

```bash
workiq ask -q "Which products are at risk of stockout in the next 48 hours? Include current inventory, daily sales velocity, and supplier lead time."
```

**Expected Output:**
```
STOCKOUT RISK ANALYSIS
═════════════════════

HIGH RISK (0-24 hours):
• Premium Paint Kit
  - Current Stock: 45 units
  - Daily Velocity: 18 units/day
  - Hours to Stockout: ~20 hours
  - Supplier Lead Time: 3 days
  - Action: URGENT — expedite supplier order

• Eco-Friendly Brush Set
  - Current Stock: 22 units
  - Daily Velocity: 9 units/day
  - Hours to Stockout: ~58 hours
  - Supplier Lead Time: 2 days
  - Action: Consider transfer from nearby store

MEDIUM RISK (24-48 hours):
• Specialty Primer
  - Current Stock: 15 units
  - Daily Velocity: 5 units/day
  - Days to Stockout: ~3 days
  - Supplier Lead Time: 4 days
  - Action: Monitor closely

CUSTOMER IMPACT:
• Joe's Order (High Priority)
  - Requested: Premium Paint Kit (5 units)
  - Current Status: At Risk (may not ship within 24h)
  - Recommended Action: Flag for approval workflow
```

---

### Step 2: Understand the Risk Data

Breaking down the analysis:

| Field | Meaning | Why It Matters |
|-------|---------|---------------|
| **Current Stock** | Units available now | Baseline for calculation |
| **Daily Velocity** | Units sold per day | Shows demand rate |
| **Hours to Stockout** | Time until zero inventory | Shows urgency |
| **Supplier Lead Time** | Days to receive new stock | Determines if reorder is feasible |
| **Action** | Recommended next step | Prevents guessing |

---

### Step 3: Query Specific Product Risks

For deeper analysis, ask targeted questions:

```bash
workiq ask -q "For Premium Paint Kit, what is the forecast for the next 7 days? Consider sales velocity and any upcoming promotions."
```

**Expected Output:**
```
PREMIUM PAINT KIT — 7-DAY FORECAST
═════════════════════════════════

Current Inventory: 45 units
Daily Demand: 18 units/day
Holiday Promotion: Active (ends in 3 days)

DAY 1: 45 → 27 units (Demand: 18)
DAY 2: 27 → 9 units  (Demand: 18)
DAY 3: 9 → STOCKOUT  (Demand: 18)
DAY 4-7: OUT OF STOCK (Demand: ongoing)

RISK LEVEL: 🔴 CRITICAL
Stockout in 3 days. Promotion accelerates demand.
Supplier can deliver in 3 days — timing is tight.
```

---

## Task 1.4: Identify Customer Impact

### Step 1: Query Customer Orders at Risk

```bash
workiq ask -q "Which high-priority customer orders are at risk due to current inventory levels?"
```

**Expected Output:**
```
AT-RISK CUSTOMER ORDERS
═════════════════════

🔴 HIGH PRIORITY - Joe's Order (Order #45821)
   Items Requested: Premium Paint Kit (5 units)
   Expected Ship Date: Today
   Current Inventory: 45 units (but predicted to reach 9 by EOD)
   Risk: May not fulfill within 24 hours
   Status: NEEDS ESCALATION

🟡 MEDIUM PRIORITY - Sarah's Order (Order #45812)
   Items Requested: Eco-Friendly Brush Set (3 units)
   Expected Ship Date: Tomorrow
   Current Inventory: 22 units
   Risk: Borderline — depends on day's sales
   Status: MONITOR

Customer Satisfaction Impact:
- If Joe's order is delayed: Potential negative review (high-value customer)
- If Sarah's order is delayed: May trigger refund request
```

---

### Step 2: Understand Customer Impact Context

These insights show:
- **Who is affected** (Joe, Sarah)
- **When they're affected** (order fulfillment deadline)
- **Business impact** (satisfaction, churn risk)

This is where **Work IQ's Microsoft 365 context** becomes critical — in the next exercise, Copilot will find Joe's contact info, identify who approves orders, and assign tasks automatically.

---

## Summary: What You've Accomplished

✅ **Connected Work IQ** to your Fabric IQ Ontology  
✅ **Identified at-risk products** in real time  
✅ **Analyzed inventory forecasts** without writing SQL  
✅ **Discovered customer impact** of potential stockouts  
✅ **Generated actionable recommendations** (expedite, transfer, monitor)  

---

## Expected Outcomes

By the end of this exercise:

| Artifact | What It Shows |
|----------|--------------|
| **Risk Report** | Products at risk, timing, and urgency |
| **Forecast** | 7-day inventory projection |
| **Customer Orders** | Who is impacted, fulfillment deadlines |

---

## Troubleshooting

### Issue: "Work IQ cannot connect to Fabric IQ"

**Solution:**
- Verify Fabric Data Agent is deployed and running
- Check that `workiq-config.json` has correct endpoint URL
- Confirm you have read access to the Fabric workspace

### Issue: "No inventory data returned"

**Solution:**
- Ensure Eventhouse is receiving real-time data
- Check that Ontology includes Products and Inventory entities
- Run a simple test query: `workiq ask -q "What stores exist?"`

### Issue: "Permission denied" when querying Microsoft 365

**Solution:**
- Tenant administrator must grant admin consent to Work IQ
- See [ADMIN-INSTRUCTIONS.md](../../ADMIN-INSTRUCTIONS.md) for consent URL
- Clear auth cache: `workiq clear-cache`

---

## Next Exercise

Now that Ashley has **visibility into risks**, she needs to **recommend and approve actions**.

Move to **Exercise 2: Recommend & Approve Inventory Actions** →
