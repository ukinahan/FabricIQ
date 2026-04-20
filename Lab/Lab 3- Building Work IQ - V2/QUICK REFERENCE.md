# Work IQ Lab — Quick Reference Guide

**Print this page or save it to your phone for quick lookup during the lab.**

---

## 🎯 The 30-Second Overview

**Work IQ** = **Context-aware Microsoft 365 automation**

```
Problem:  Stockout risks detected in Fabric IQ
          ↓
Solution: Work IQ analyzes context (who, where, when)
          ↓
Action:   Recommends & executes in Microsoft 365
          ↓
Result:   Automatic task assignment + notifications
```

---

## 📋 The 3 Exercises

| Exercise | Time | Goal | Key Output |
|----------|------|------|-----------|
| **1** | 30-45 min | Detect risks | Real-time stockout alerts |
| **2** | 30-45 min | Recommend actions | AI recommendations + approvals |
| **3** | 45-60 min | Execute automatically | Tasks assigned, customers notified, policies learned |

---

## 💻 Essential Commands

### Installation
```bash
# Install globally
npm install -g @microsoft/workiq

# Or use npx (no installation)
npx -y @microsoft/workiq mcp

# Accept EULA
workiq accept-eula

# Check version
workiq version
```

### Usage
```bash
# Ask Copilot a question
workiq ask -q "Which products are at risk of stockout?"

# Show at-risk products
workiq ask -q "List all at-risk products with inventory levels"

# Get recommendations
workiq ask -q "What actions do you recommend for Premium Paint Kit?"

# Execute an action
workiq ask -q "Execute the approved stock transfer"

# Check real-time status
workiq ask -q "Show me real-time execution status"
```

---

## 🔧 Configuration File

**Location:** `~/.workiq/config.json`

```json
{
  "fabric": {
    "workspace": "Zava Retail",
    "dataAgent": "Zava Inventory Agent"
  },
  "foundry": {
    "project": "zava-retail-agents",
    "supervisorAgent": "Inventory Supervisor"
  },
  "m365": {
    "notificationChannel": "teams",
    "approver": "ashley.rodriguez@zava.com"
  }
}
```

---

## 📊 Exercise 1: Risk Detection

### Key Query
```bash
workiq ask -q "Which products are at risk of stockout in the next 48 hours? Include inventory, daily velocity, and supplier lead time."
```

### Expected Output Structure
```
HIGH RISK (0-24 hours):
• Product Name
  - Current Stock: X units
  - Daily Velocity: Y units/day
  - Hours to Stockout: Z
  - Action: [URGENT/CONSIDER]

MEDIUM RISK (24-48 hours):
• Product Name
  - Status: [MONITOR]
```

### Action Items
- [ ] Query at-risk products
- [ ] Analyze 7-day forecast
- [ ] Identify at-risk customer orders
- [ ] Understand impact (revenue, satisfaction)

---

## 📋 Exercise 2: Recommendations & Approval

### Key Query
```bash
workiq ask -q "For [product], what are the recommended actions? Show (1) Action name, (2) Who approves, (3) Impact, (4) Risk"
```

### Decision Matrix

| Action | When | Approver | Cost | Speed |
|--------|------|----------|------|-------|
| **Transfer** | Other stores have stock | Ashley ✅ | $0 | 1-2 hours |
| **Expedite** | Fast supplier available | Rupesh | $ | 1-3 days |
| **Notify** | Likely shortage | Marcus | $0 | Immediate |
| **Backorder** | No alternatives | Sales | $ | Revenue risk |

### Action Items
- [ ] Generate recommendations
- [ ] Identify approvers
- [ ] Simulate approval workflow
- [ ] Document contingency plan

---

## ⚡ Exercise 3: Execution & Automation

### Key Query
```bash
workiq ask -q "Execute the approved stock transfer: transfer 20 units from Downtown to Holiday Mall. Show me what happens at each step."
```

### Execution Steps
```
Step 1: Update Inventory System
Step 2: Assign Task to Warehouse Team
Step 3: Notify Warehouse Manager
Step 4: Notify At-Risk Customers
Step 5: Update Shared Tracker
```

### Automation Policy Query
```bash
workiq ask -q "Enable 'Holiday Sales High-Velocity Protection' policy. Show me what will happen automatically next time."
```

### Action Items
- [ ] Execute approved actions
- [ ] Monitor execution in real-time
- [ ] Document what happened
- [ ] Enable automation policy
- [ ] Review audit trail

---

## 🛠️ Troubleshooting

| Problem | Solution | Verify |
|---------|----------|--------|
| Node.js not found | Install from nodejs.org | `node --version` |
| Work IQ not recognized | Restart terminal | `workiq version` |
| Permission denied | Grant admin consent | Contact tenant admin |
| Can't find Data Agent | Check Fabric workspace | Agent is published? |
| Ontology not found | Verify Lab 1 completed | Query: "Show stores" |

---

## 📞 Quick Approvers Reference

| Role | Name | Email | Approval |
|------|------|-------|----------|
| Store Manager | Ashley | ashley.rodriguez@zava.com | Stock transfer |
| CDO | Rupesh | rupesh.patel@zava.com | Cost > $500 |
| Warehouse | Marcus | marcus.green@zava.com | Notifications |

---

## 🎓 Key Concepts

| Term | Meaning |
|------|---------|
| **Context** | Who you are, your role, what's on your calendar |
| **Ontology** | Business entities (Stores, Products, Inventory) |
| **Data Agent** | Natural language interface to ontology |
| **Tool Calling** | Agent can call other systems |
| **Workflow** | Step-by-step process to execute |
| **Policy** | Automation rule for future events |
| **Audit Trail** | Record of all actions taken |

---

## ✅ Success Checklist

### Exercise 1
- [ ] Work IQ installed and configured
- [ ] Can query Fabric IQ Ontology
- [ ] Can see real-time inventory risks
- [ ] Can identify at-risk customers

### Exercise 2
- [ ] Can generate recommendations
- [ ] Can identify approvers automatically
- [ ] Can see approval workflow
- [ ] Understand contingency plan

### Exercise 3
- [ ] Can execute actions in Microsoft 365
- [ ] Can see real-time execution status
- [ ] Can enable automation policies
- [ ] Can view audit trail

---

## 📱 Microsoft 365 Channels

| Channel | Use For | How It Works |
|---------|---------|-------------|
| **Teams** | Task assignment | Ryan gets assignment in Teams |
| **Outlook** | Notifications | Marcus, Joe get emails |
| **SharePoint** | Tracking | Update Holiday Sales tracker |
| **Calendar** | Reminders | Follow-up tasks with due dates |

---

## 🚀 One-Page Workflow

```
┌─────────────────────────────────────┐
│ EXERCISE 1: DETECT RISKS            │
│ Query: "Which products are at risk?"│
│ Output: Risk report with details    │
└─────────────────────────────────────┘
              ↓
┌─────────────────────────────────────┐
│ EXERCISE 2: RECOMMEND & APPROVE     │
│ Query: "What should we do?"         │
│ Output: Recommendations + approvers │
│ Ashley clicks: "APPROVE TRANSFER"   │
└─────────────────────────────────────┘
              ↓
┌─────────────────────────────────────┐
│ EXERCISE 3: EXECUTE & AUTOMATE      │
│ Action: Execute approved workflow   │
│ - Ryan gets task in Teams          │
│ - Joe gets email with options      │
│ - Inventory system updated         │
│ - Policy enabled for next time     │
└─────────────────────────────────────┘
              ↓
        ✅ SUCCESS!
  Stockout prevented automatically
```

---

## 🎯 Real-World Scenarios

After this lab, you can apply the same pattern to:

| Scenario | Risk | Recommendation | Execution |
|----------|------|-----------------|-----------|
| **Stockout** | Low inventory | Transfer/Expedite | Assign tasks |
| **Onboarding** | Employee waiting | Create accounts | Assign IT tasks |
| **Contract** | Need approval | Route for signature | Execute agreement |
| **Incident** | System down | Escalate/Notify | Assign responders |
| **Support** | Customer issue | Recommend solution | Assign to team |

---

## 📖 Documentation Map

| Need | Go To |
|------|-------|
| Setup help | Prerequisites for Lab 3.md |
| Understanding Work IQ | Lab 3 Overview.md |
| Step-by-step Exercise 1 | Exercise 1 - Identify Stockout Risks... |
| Step-by-step Exercise 2 | Exercise 2 - Recommend and Approve... |
| Step-by-step Exercise 3 | Exercise 3 - Execute and Automate... |
| Troubleshooting | Prerequisites - Troubleshooting section |

---

## ⏱️ Time Estimates

- **Setup:** 20-30 minutes
- **Exercise 1:** 30-45 minutes
- **Exercise 2:** 30-45 minutes
- **Exercise 3:** 45-60 minutes
- **Total:** 2-3 hours

**Shortcut:** If all prerequisites done, can start Exercise 1 in 15 min

---

## 🆘 When You Get Stuck

1. **Read the error message carefully** — it usually tells you the problem
2. **Check troubleshooting section** — most issues are documented
3. **Verify prerequisites** — go back to Exercise 1, Task 1.1
4. **Check configuration** — is `config.json` correct?
5. **Ask facilitator** — they can help debug faster

---

## 🎉 You're Ready!

Print this page, and you're set for the lab!

**Next step:** Start with [Prerequisites for Lab 3](Prerequisites%20for%20Lab%203.md)

Good luck! 🚀
