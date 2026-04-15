# Exercise 2: Recommend and Approve Inventory Actions

**Time:** 30-45 minutes

**Goal:** Configure Copilot to recommend actions based on risks and enable Ashley to approve with one click.

---

## What You'll Do

Copilot now moves beyond **reporting risks** to **recommending actions**.

When Ashley asks "What should we do?", Copilot will:
1. Analyze at-risk products from Exercise 1
2. Evaluate available options (transfer stock, expedite orders, notify customers)
3. Recommend the best action for each product
4. Present a simple **Approve/Reject** workflow
5. Pass approved actions to Work IQ for execution

---

## Architecture for This Exercise

```
Ashley Reviews Risk Report (Exercise 1)
         ↓
    Copilot Recommends Actions
    (Transfer stock? Expedite? Notify?)
         ↓
    Work IQ Integrates Microsoft 365 Context
    (Finds warehouse contact, order system, supplier email)
         ↓
    Ashley Reviews Recommendations
         ↓
    Ashley Clicks "Approve"
         ↓
    Actions Ready for Execution (Exercise 3)
```

---

## Prerequisites

Before starting, ensure you have completed:

✅ **Exercise 1:** Stockout risk identification  
✅ **Foundry IQ Exercise 2:** Intelligent agents with tool calling  
✅ **Work IQ Configuration:** From Exercise 1, Task 1.2

---

## Task 2.1: Define Action Logic for Stockout Scenarios

### Step 1: Understand Available Actions

For each at-risk product, Copilot can recommend:

| Action | When to Use | Impact | Approval |
|--------|------------|--------|----------|
| **Stock Transfer** | Safe inventory in nearby stores | Fast fulfillment (1-2 hours) | Store Manager (Ashley) |
| **Expedite Supplier** | Low inventory, fast supplier | Arrives in 1-3 days | Inventory Manager |
| **Customer Notification** | Likely stockout | Manage expectations | Warehouse Manager |
| **Backorder** | No alternative | Revenue retention | Sales Manager |

---

### Step 2: Create Action Rules Configuration

Create a file: `action-rules.json`

```json
{
  "actions": {
    "stockTransfer": {
      "name": "Transfer Stock from Nearby Store",
      "condition": "dayToStockout < 1 AND nearbyStoreHasStock == true",
      "approver": "StoreManager",
      "executionTime": "immediate",
      "impact": "High (solves problem within hours)",
      "risk": "Low (within system)"
    },
    "expediteSupplier": {
      "name": "Request Expedited Delivery",
      "condition": "dayToStockout < 3 AND supplierLeadTime <= 3",
      "approver": "InventoryManager",
      "executionTime": "1-3 days",
      "impact": "Medium (solves problem in days)",
      "risk": "Medium (cost + supplier commitment)"
    },
    "customerNotification": {
      "name": "Notify At-Risk Customers",
      "condition": "dayToStockout < 2",
      "approver": "WarehouseManager",
      "executionTime": "immediate",
      "impact": "Medium (manages expectations)",
      "risk": "Low (transparency)"
    },
    "backorder": {
      "name": "Offer Backorder Option",
      "condition": "noAlternativeActions",
      "approver": "SalesManager",
      "executionTime": "automatic",
      "impact": "Low (revenue risk)",
      "risk": "High (customer satisfaction)"
    }
  }
}
```

---

## Task 2.2: Integrate Work IQ with Agents for Recommendations

### Step 1: Query Copilot for Recommendations

Ask Copilot to generate recommendations for the at-risk products from Exercise 1:

```bash
workiq ask -q "Based on the Premium Paint Kit and Eco-Friendly Brush Set at-risk status, what are the recommended actions? For each, tell me: (1) Action name, (2) Who approves it, (3) Impact, (4) Risk level"
```

**Expected Output:**
```
RECOMMENDED ACTIONS FOR AT-RISK PRODUCTS
════════════════════════════════════════

🎯 PREMIUM PAINT KIT (CRITICAL — 20 hours to stockout)

ACTION 1: STOCK TRANSFER
- Source: Downtown Store (has 60 units)
- Destination: Holiday Mall Store (current: 45 units)
- Transfer Quantity: 20 units
- Estimated Arrival: 1-2 hours
- Approver: Ashley (Store Manager)
- Impact: ✅ Prevents stockout completely
- Risk: ⚠️ Low (within inventory system)
- Customer Orders Saved: Joe's order + 2 others

ACTION 2: EXPEDITE SUPPLIER ORDER
- Supplier: Paint Supply Co.
- Current Order: Scheduled for day 3
- Expedited Delivery: Day 1 (Premium Shipping)
- Cost Impact: +$150 (shipping fee)
- Approver: Rupesh (Inventory Manager)
- Impact: ⚠️ Medium (backup to transfer)
- Risk: ⚠️ Medium (additional cost)

RECOMMENDED PRIORITY: Stock Transfer (lower cost, faster) → Expedite as backup

───────────────────────────────────────

🎯 ECO-FRIENDLY BRUSH SET (MEDIUM — 58 hours to stockout)

ACTION 1: STOCK TRANSFER
- Source: Riverside Store (has 35 units)
- Destination: Holiday Mall Store (current: 22 units)
- Transfer Quantity: 15 units
- Estimated Arrival: 2 hours
- Approver: Ashley (Store Manager)
- Impact: ✅ Extends runway to 5+ days
- Risk: ✅ Low

ACTION 2: MONITOR
- Reason: Medium risk, natural depletion possible
- Approver: None needed
- Impact: Wait and see approach
- Risk: ✅ Low (but stockout possible)

RECOMMENDED PRIORITY: Stock Transfer (takes pressure off)

───────────────────────────────────────

⚠️ CUSTOMER NOTIFICATIONS

Product: Premium Paint Kit
At-Risk Order: Joe's Order #45821
Recommended Action: Notify Joe of potential delay options
- Option 1: Wait for transfer (will arrive within 2 hours)
- Option 2: Backorder and receive discount
- Option 3: Substitute with standard kit + upgrade discount
Approver: WarehouseManager
Impact: Manages expectations, retains customer
Risk: Low (proactive communication)
```

---

### Step 2: Understand the Recommendations

Key insights from the output:

| Product | Recommended Action | Why | Approver |
|---------|-------------------|-----|----------|
| Paint Kit | Transfer stock | Fastest, no cost | Ashley ✅ |
| Paint Kit | Expedite supplier | Backup option | Inventory Manager |
| Brush Set | Transfer stock | Extends runway | Ashley ✅ |
| Joe's Order | Notify customer | Prevent dissatisfaction | Warehouse Manager |

---

## Task 2.3: Add Human-in-the-Loop Approval Flow

### Step 1: Query for Approvers Using Work IQ Context

Copilot needs to find **who approves** each action. Work IQ uses Microsoft 365 data to identify the right person:

```bash
workiq ask -q "For the recommended stock transfer and supplier expedite actions, who should approve each? Show me their Microsoft 365 contact info (email, Teams)."
```

**Expected Output:**
```
APPROVERS AND CONTACTS
═════════════════════

✅ STOCK TRANSFER APPROVAL
Approver: Ashley Rodriguez (Store Manager)
- Email: ashley.rodriguez@zava.com
- Teams: @ashley.rodriguez
- Manager: Regional Director
- Approval Time: Immediate (online now)
- Preferred Channel: Teams chat

✅ SUPPLIER EXPEDITE APPROVAL
Approver: Rupesh Patel (Chief Data Officer)
- Email: rupesh.patel@zava.com
- Teams: @rupesh.patel
- Approval Time: 30 minutes (in meeting until 2 PM)
- Preferred Channel: Email with confirmation link

✅ CUSTOMER NOTIFICATION APPROVAL
Approver: Marcus Green (Warehouse Manager)
- Email: marcus.green@zava.com
- Teams: @marcus.green
- Approval Time: Immediate (on warehouse floor)
- Preferred Channel: Teams chat
```

This is **Work IQ Context** in action — it finds the right person based on their role and availability.

---

### Step 2: Create Approval Workflow Configuration

Create a file: `approval-workflow.json`

```json
{
  "approvalWorkflow": {
    "stockTransfer": {
      "title": "Approve Stock Transfer: Premium Paint Kit",
      "description": "Transfer 20 units from Downtown to Holiday Mall",
      "approver": "StoreManager",
      "approverEmail": "ashley.rodriguez@zava.com",
      "approverTeams": "@ashley.rodriguez",
      "requiredApprovals": 1,
      "autoEscalate": false,
      "escalationTime": "30 minutes",
      "escalateTo": "RegionalDirector",
      "actions": [
        {
          "label": "Approve Transfer",
          "action": "execute_transfer",
          "icon": "✅"
        },
        {
          "label": "Reject (provide reason)",
          "action": "request_modification",
          "icon": "❌"
        },
        {
          "label": "Ask Questions",
          "action": "request_clarification",
          "icon": "❓"
        }
      ]
    },
    "expediteSupplier": {
      "title": "Approve Expedited Supplier Order",
      "description": "Request 1-day delivery from Paint Supply Co. (+$150 cost)",
      "approver": "InventoryManager",
      "approverEmail": "rupesh.patel@zava.com",
      "requiredApprovals": 1,
      "contingent": "If stock transfer is rejected, this becomes required",
      "actions": [
        {
          "label": "Approve Expedite",
          "action": "execute_expedite",
          "icon": "✅"
        },
        {
          "label": "Reject (cost concern)",
          "action": "reject_expedite",
          "icon": "❌"
        }
      ]
    },
    "customerNotification": {
      "title": "Approve Customer Notifications",
      "description": "Notify Joe and other at-risk customers of options",
      "approver": "WarehouseManager",
      "approverEmail": "marcus.green@zava.com",
      "requiredApprovals": 1,
      "ifRejected": "Customer will not be notified (higher dissatisfaction risk)",
      "actions": [
        {
          "label": "Approve Notifications",
          "action": "send_notifications",
          "icon": "✅"
        },
        {
          "label": "Reject (not needed)",
          "action": "skip_notifications",
          "icon": "❌"
        }
      ]
    }
  }
}
```

---

### Step 3: Simulate the Approval Process

For demonstration, query Copilot to show what the approval workflow looks like:

```bash
workiq ask -q "Show me the approval workflow for the stock transfer and supplier expedite actions. Who needs to approve, in what order, and what happens if someone rejects?"
```

**Expected Output:**
```
APPROVAL WORKFLOW VISUALIZATION
═══════════════════════════════

APPROVAL SEQUENCE:

Step 1: Ashley Reviews Stock Transfer
   ┌─────────────────────────────────┐
   │ PENDING APPROVAL                │
   │ Action: Transfer 20 Paint Kits  │
   │ From: Downtown Store            │
   │ To: Holiday Mall Store          │
   │ Impact: Prevents stockout       │
   │ Cost: $0                        │
   │                                 │
   │ [✅ APPROVE] [❌ REJECT] [❓ INFO] │
   └─────────────────────────────────┘
   Approver: Ashley Rodriguez
   Deadline: No deadline (immediate)
   If Rejected → Go to Step 2 (Expedite as backup)

Step 2: Rupesh Reviews Expedited Supplier (IF needed)
   ┌─────────────────────────────────┐
   │ PENDING APPROVAL                │
   │ Action: Expedite Supplier Order │
   │ Delivery: 1 day (vs 3 days)     │
   │ Cost: +$150 shipping            │
   │ Impact: Backup if transfer fails│
   │                                 │
   │ [✅ APPROVE] [❌ REJECT]         │
   └─────────────────────────────────┘
   Approver: Rupesh Patel
   Deadline: No deadline
   If Rejected → Proceed without expedite (HIGH RISK)

Step 3: Marcus Reviews Customer Notifications
   ┌─────────────────────────────────┐
   │ PENDING APPROVAL                │
   │ Action: Notify At-Risk Customers│
   │ Recipients: Joe + 2 others      │
   │ Message: Delay options          │
   │ Impact: Manage expectations     │
   │                                 │
   │ [✅ APPROVE] [❌ REJECT]         │
   └─────────────────────────────────┘
   Approver: Marcus Green
   Deadline: No deadline
   If Rejected → Risk of customer dissatisfaction

═══════════════════════════════════════════════════

APPROVAL LOGIC:
✅ If Ashley approves transfer → Stop (problem solved)
❌ If Ashley rejects → Rupesh must approve expedite
✅ If Marcus approves notification → Execute immediately
❌ If Marcus rejects → Customer frustration increases
```

---

## Summary: What You've Accomplished

✅ **Defined action logic** for different stockout scenarios  
✅ **Integrated Work IQ context** to find the right approvers  
✅ **Created approval workflows** with contingencies  
✅ **Set up escalation rules** if approvals are delayed  
✅ **Prepared notifications** for at-risk customers  

---

## Expected Outcomes

By the end of this exercise:

| Artifact | What It Shows |
|----------|--------------|
| **Action Recommendations** | What should be done, who should do it |
| **Approval Workflow** | Who approves, in what order, what happens if rejected |
| **Approver Contacts** | Email, Teams, availability |
| **Contingency Plan** | Backup actions if primary approval is rejected |

---

## Simulating Real Approvals (Optional Practice)

To practice the approval process:

```bash
workiq ask -q "Simulate: Ashley receives the stock transfer approval in Teams. She clicks approve. What happens next?"
```

**Expected Output:**
```
APPROVAL SIMULATION: ASHLEY APPROVES STOCK TRANSFER
═══════════════════════════════════════════════════

TIMESTAMP: 2:15 PM
CHANNEL: Teams Direct Message

Copilot:
"Premium Paint Kit is at critical stockout risk (20 hours).
Recommended: Transfer 20 units from Downtown Store.
Cost: $0. Approval: Your decision.

[✅ APPROVE TRANSFER] [❌ REJECT] [❓ DETAILS]"

Ashley clicks: ✅ APPROVE TRANSFER

CONFIRMATION:
"Transfer approved. Initiating stock movement:
- 20 units dispatched from Downtown Store
- ETA to Holiday Mall: 1.5 hours
- Warehouse team notified
- Supplier expedite: CANCELLED (not needed)
- Customer notifications: READY FOR MARCUS TO APPROVE"

NEXT STEP: Marcus reviews customer notifications...
```

---

## Troubleshooting

### Issue: "Cannot find the approver's contact information"

**Solution:**
- Ensure tenant administrator has granted consent for Work IQ to access Microsoft 365 directory
- Confirm the approver's email is correct in your configuration
- Verify the person's Microsoft 365 account is active

### Issue: "Approval workflow never completes"

**Solution:**
- Check that all required approvers are configured
- Verify escalation times are reasonable
- Ensure Copilot can reach the approver (email/Teams not blocked)

---

## Next Exercise

Ashley has approved actions. Now it's time to **execute** them in Microsoft 365.

Move to **Exercise 3: Execute Actions & Automate Policies** →
