# Building Work IQ – Context to In-Flow Execution

**The estimated time to complete this lab is 1-3 hours.**

---

## Overview

**Work IQ** is the execution layer that brings data insights and AI reasoning directly into Microsoft 365 workflows.

While **Fabric IQ** creates business intelligence and **Foundry IQ** enables intelligent agents, **Work IQ** ensures that agents can:

- See the **workplace context** (emails, Teams, meetings, organizational roles)
- Make **decisions grounded in that context**
- Execute **actions directly within Microsoft 365** (assign tasks, send messages, update documents)

Building on the trusted insights from **Fabric IQ** and reasoning capabilities from **Foundry IQ**, **Work IQ** transforms AI from a **dashboard tool** into an **active workplace assistant**.

---

## The Challenge

During high-pressure retail events (like Holiday Sales), store managers like **Ashley** face a critical problem:

- **Inventory goes out of stock** without warning
- **Decisions come too slowly** — by the time insights arrive, customers are already frustrated
- **Actions require manual steps** — switching between systems, updating records, notifying teams
- **No visibility into who** should take action or what dependencies exist

Work IQ solves this by connecting:

| Layer | What It Does |
|-------|------------|
| **Fabric IQ** | Provides real-time inventory data and risk analysis |
| **Foundry IQ** | Reasons about the risks and recommends actions |
| **Work IQ** | Identifies Ashley in Teams, approves actions, executes in Microsoft 365 |

---

## The Scenario: Preventing Stockouts at Zava

**Ashley** (Store Manager) is managing a busy store during Holiday Sales.

She uses **Microsoft 365 Copilot** with Work IQ to:

1. **Ask**: "Which products are at risk of stockout?"
2. **Understand**: Copilot, powered by Fabric IQ, identifies at-risk items and customer impact
3. **Review**: Copilot recommends actions (transfer stock, expedite orders)
4. **Approve**: Ashley clicks "Approve" — Work IQ handles the rest
5. **Execute**: Tasks are assigned to warehouse teams, customers are notified, future policies are learned

---

## What You'll Build

### **Exercise 1: Identify Stockout Risks**
Use Copilot + Fabric IQ to detect inventory problems in real time.

**Outcome:**
- Real-time risk detection
- Visibility into at-risk products and affected customers

### **Exercise 2: Recommend & Approve**
Configure Copilot to suggest actions and integrate human decision-making.

**Outcome:**
- AI-driven recommendations
- Human-in-the-loop approval workflow

### **Exercise 3: Execute & Automate**
Execute approved actions and learn policies for future prevention.

**Outcome:**
- Automatic task assignment
- Policy-driven automation
- No manual system switching

---

## Personas in This Lab

| Persona | Role | Task |
|---------|------|------|
| **Ashley** | Store Manager | Reviews recommendations, approves actions |
| **Ryan** | Store Associate | Receives assigned tasks for stock transfers |
| **Copilot** | AI Assistant | Analyzes risks, recommends actions, executes tasks |

---

## Key Concepts

### **Context-Aware Copilot**
Copilot understands:
- Who Ashley is (her role, reports, responsibilities)
- What emails/Teams messages are relevant to the decision
- Who needs to be notified (warehouse, supplier, customers)

### **Fabric IQ Integration**
Copilot queries the Fabric IQ ontology to get:
- Inventory levels (real-time)
- Sales velocity
- Supplier lead times

### **Work IQ Execution**
Approved actions are executed directly in Microsoft 365:
- Create Teams tasks
- Send Outlook emails
- Update shared documents
- Assign calendar events

### **Policy Learning**
After execution, Copilot learns:
- "Which products run out of stock most often?"
- "What threshold triggers action?"
- "Who should be notified automatically?"

These insights become **automated policies** for the next event.

---

## What This Lab Demonstrates

By the end, you'll see how:

✅ **Data Intelligence** (Fabric IQ) becomes **workplace context**  
✅ **AI Reasoning** (Foundry IQ) becomes **human-approved actions**  
✅ **Microsoft 365** becomes the **execution platform** — no manual handoffs  
✅ **Organizations move from analytics → intelligence → in-flow action**  

---

## Architecture Overview

```
Zava Retail Store (Holiday Sales)
            ↓
    Ashley asks Copilot:
    "Which products will go out of stock?"
            ↓
    Work IQ Context Layer (Microsoft 365)
    - Identifies Ashley's role
    - Finds relevant emails/Teams messages
            ↓
    Fabric IQ Integration
    - Queries Ontology for inventory risks
    - Analyzes demand vs stock
            ↓
    Foundry IQ Agents
    - Evaluate recommendations
    - Identify responsible users
            ↓
    Work IQ Execution
    - Ashley approves with one click
    - Tasks auto-assigned to warehouse teams
    - Customers notified of delays
    - Policy updated for next event
            ↓
    Result: Stockout prevented, customer satisfied
```

---

## Next Steps

Ready to build? Start with **Exercise 1: Identify Stockout Risks Using Copilot + Fabric IQ**

Each exercise builds on the previous one. Complete them in order.
