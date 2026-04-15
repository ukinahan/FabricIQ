# Exercise 1: Identify Stockout Risks with AI Agents + Fabric IQ

**Time:** 30-45 minutes

**Goal:** Set up Copilot to analyze real-time inventory data and identify products at risk of stockout.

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

## Prerequisites

Before starting, ensure you have:

✅ **Fabric IQ Setup** from Lab 1
- Ontology created with Stores, Products, Inventory entities
- Data Agent connected to Ontology
- Real-time inventory data flowing into Eventhouse

✅ **Foundry IQ Setup** from Lab 2
- Foundry Hub and Project provisioned
- LLM models deployed (gpt-4o-mini)
- Supervisor Agent created

✅ **Work IQ Setup**
- GitHub Copilot CLI installed with Work IQ plugin (or VS Code with MCP server)
- Node.js 18+ installed
- Microsoft 365 access (Outlook, Teams)

✅ **Administrative Consent**
- Tenant administrator has granted Work IQ consent to access Microsoft 365 data

---

## Task 1.1: Install and Configure Work IQ

### Step 1: Verify Node.js Installation

Open a terminal and confirm Node.js is installed:

```bash
node --version
npm --version
```

**Expected Output:**
```
v18.0.0 (or higher)
9.0.0 (or higher)
```

If Node.js is not installed, [download from nodejs.org](https://nodejs.org/).

---

### Step 2: Install Work IQ Plugin (GitHub Copilot CLI)

If using **GitHub Copilot CLI**, add the Work IQ plugin marketplace:

```bash
copilot

/plugin marketplace add microsoft/work-iq

/plugin install workiq@work-iq
```

**Alternatively, install as MCP Server (VS Code):**

```bash
npx -y @microsoft/workiq mcp
```

---

### Step 3: Accept EULA

On first use, accept the End User License Agreement:

```bash
workiq accept-eula
```

You'll be prompted with:
```
Do you accept the EULA? (Y/n): Y
```

---

## Task 1.2: Connect Copilot to Fabric IQ Ontology

### Step 1: Identify Your Fabric IQ Data Agent

From **Lab 1, Exercise 6**, you created a **Fabric Data Agent** connected to your Ontology.

Find this agent's details:

1. Go to **Power BI** → your Fabric workspace
2. Click on your **Data Agent**
3. Note the agent's **URL** and **Configuration**

**Example:**
```
Data Agent Name: Zava Inventory Agent
URL: https://fabric.powerbi.com/...agents/zava-inventory-agent
```

---

### Step 2: Configure Work IQ to Query the Agent

Work IQ needs to know how to reach your Fabric IQ data agent.

Create a configuration file: `workiq-config.json`

```json
{
  "fabric-agent": {
    "name": "Zava Inventory Agent",
    "type": "fabric-data-agent",
    "endpoint": "https://fabric.powerbi.com/api/data-agents/zava-inventory-agent",
    "auth": "azure-oauth"
  },
  "foundry-agent": {
    "name": "Supervisor Agent",
    "type": "foundry-agent",
    "endpoint": "https://foundry.azure.com/api/agents/supervisor",
    "auth": "azure-oauth"
  }
}
```

Save this in your project directory.

---

### Step 3: Test Connection to Fabric IQ

Run a test query to confirm Work IQ can reach your Fabric IQ ontology:

```bash
workiq ask -q "What is the current inventory level for premium paint kits?"
```

**Expected Output:**
```
Work IQ Agent
Querying Fabric IQ Ontology...
Result:
- Premium Paint Kit: 45 units in stock
- Demand (Last 24h): 12 units/day
- Days to Stockout: ~3.75 days
```

If this succeeds, **Work IQ is connected to Fabric IQ** ✅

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
