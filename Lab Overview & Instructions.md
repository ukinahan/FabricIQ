# Building Intelligent Solutions with Microsoft Fabric IQ & Foundry IQ – Hands-on Lab 
 
**The estimated time to complete this lab is 3-4 hours.**
 
**DISCLAIMER**
 
This presentation, demonstration, and demonstration model are for informational purposes only and (1) are not subject to SOC 1 and SOC 2 compliance audits, and (2) are not designed, intended, or made available as a medical device or as a substitute for professional medical advice, diagnosis, treatment or judgment. Microsoft makes no warranties, express or implied, in this presentation, demonstration, and demonstration model. Nothing in this presentation, demonstration, or demonstration model modifies any of the terms and conditions of Microsoft's written and signed agreements. This is not an offer, and applicable terms and the information provided are subject to revision and may be changed at any time by Microsoft.
 
This presentation, demonstration, and demonstration model do not grant you or your organization any license to patents, trademarks, copyrights, or other intellectual property covering the subject matter herein.
 
The information contained in this presentation, demonstration, and demonstration model represents the current view of Microsoft on the issues discussed as of the date of presentation and/or demonstration, for the duration of your access to the demonstration model. Because Microsoft must respond to changing market conditions, it should not be interpreted as a commitment on the part of Microsoft, and Microsoft cannot guarantee the accuracy of any information presented after the date of presentation and/or demonstration or for the duration of your access to the demonstration model.
 
No Microsoft technology, nor any of its component technologies, including the demonstration model, is intended or made available as a substitute for the professional advice, opinion, or judgment of (1) a certified financial services professional, or (2) a certified medical professional. Partners or customers are responsible for ensuring the regulatory compliance of any solution they build using Microsoft technologies.
 
**Copyright**
 
©2026 Microsoft Corporation. All rights reserved. 
 
By using this demo/lab, you agree to the following terms:
 
The technology and functionality described in this demo/lab are provided by Microsoft Corporation for the purposes of obtaining your feedback and providing you with a learning experience. You may only use the demo/lab to evaluate such technology features and functionality and to provide feedback to Microsoft. You may not use it for any other purpose. You may not modify, copy, distribute, transmit, display, perform, reproduce, publish, license, create derivative works from, transfer, or sell this demo/lab or any portion thereof.
 
COPYING OR REPRODUCTION OF THE DEMO/LAB (OR ANY PORTION OF IT) TO ANY OTHER SERVER OR LOCATION FOR FURTHER REPRODUCTION OR REDISTRIBUTION IS EXPRESSLY PROHIBITED.
 
THIS DEMO/LAB PROVIDES CERTAIN SOFTWARE TECHNOLOGY AND PRODUCT FEATURES AND FUNCTIONALITY, INCLUDING POTENTIAL NEW FEATURES AND CONCEPTS, IN A SIMULATED ENVIRONMENT WITHOUT COMPLEX SETUP OR INSTALLATION FOR THE PURPOSE DESCRIBED ABOVE. THE TECHNOLOGY AND CONCEPTS REPRESENTED IN THIS DEMO/LAB MAY NOT REPRESENT FULL FEATURE FUNCTIONALITY AND MAY NOT WORK THE WAY A FINAL VERSION WOULD WORK. WE ALSO MAY NOT RELEASE A FINAL VERSION OF SUCH FEATURES OR CONCEPTS. YOUR EXPERIENCE USING SUCH FEATURES AND FUNCTIONALITY IN A PHYSICAL ENVIRONMENT MAY ALSO BE DIFFERENT.

## Lab 3: Building Work IQ

## Why Work IQ?

After establishing a **unified data foundation** with **Fabric IQ** and building **intelligent agents** with **Foundry IQ**, the final challenge is bringing AI-driven decisions into the **flow of work**.

This is where **Work IQ** becomes essential.

**Work IQ** is the execution layer that brings data insights and AI reasoning directly into **Microsoft 365 workflows**.

While **Fabric IQ** creates business intelligence and **Foundry IQ** enables intelligent agents, **Work IQ** ensures that agents can:

- See the **workplace context** (emails, Teams, meetings, organizational roles)
- Make **decisions grounded in that context**
- Execute **actions directly within Microsoft 365** (assign tasks, send messages, update documents)

Building on the trusted insights from **Fabric IQ** and reasoning capabilities from **Foundry IQ**, **Work IQ** transforms AI from a **dashboard tool** into an **active workplace assistant**.

Work IQ bridges the final gap in the intelligence lifecycle:

| Layer | Purpose | Example |
|------|--------|--------|
| Data | Unified enterprise data foundation | OneLake, Lakehouse, Eventhouse |
| Intelligence | Business understanding of the data | Fabric IQ Ontology |
| Reasoning | AI agents that analyze and recommend | Foundry IQ Agents |
| Execution | In-flow actions within Microsoft 365 | Work IQ Automation |

Most AI platforms stop at **recommendations and insights**.  
Work IQ moves organizations beyond intelligence into **automated execution and policy learning**.

---

## Business Context

**What are the benefits of Work IQ and what do we want to achieve?**

Work IQ enables organizations to:

✅ **Reduce Response Time** - From hours to minutes by automating decision workflows  
✅ **Improve Customer Satisfaction** - Proactive notifications and faster issue resolution  
✅ **Eliminate Manual Handoffs** - Actions execute automatically across Microsoft 365  
✅ **Enable Predictive Operations** - Learn from patterns to prevent future issues  
✅ **Maintain Human Oversight** - Critical decisions still require approval  
✅ **Ensure Transparency** - Complete audit trail of all automated actions

---

## Architecture Overview: Understanding the 3 IQ Integration

The ideal scenario demonstrates how **Copilot → Work IQ → Foundry IQ → Fabric IQ** work together:

```
Zava Retail Store (Holiday Sales)
            ↓
    Ashley asks Copilot:
    "Which products will go out of stock?"
            ↓
┌─────────────────────────────────────────────┐
│         WORK IQ (Context Layer)             │
│  - Identifies Ashley's role & permissions   │
│  - Finds relevant M365 context              │
│  - Routes request to appropriate agents     │
└─────────────────────────────────────────────┘
            ↓
┌─────────────────────────────────────────────┐
│       FOUNDRY IQ (Intelligence Layer)       │
│  - Supervisor Agent orchestrates            │
│  - Inventory Agent analyzes risks           │
│  - Recommends actions with reasoning        │
└─────────────────────────────────────────────┘
            ↓
┌─────────────────────────────────────────────┐
│         FABRIC IQ (Data Layer)              │
│  - Queries Ontology for inventory data      │
│  - Real-time signals from Eventhouse        │
│  - Analyzes demand vs stock levels          │
└─────────────────────────────────────────────┘
            ↓
┌─────────────────────────────────────────────┐
│       WORK IQ (Execution Layer)             │
│  - Ashley approves with one click           │
│  - Tasks auto-assigned to warehouse teams   │
│  - Customers notified via Outlook/Teams     │
│  - Policy learned for next event            │
└─────────────────────────────────────────────┘
            ↓
    Result: Stockout prevented, customer satisfied
```

**3 IQ Responsibilities:**

| IQ Layer | Responsibility | Output |
|----------|---------------|--------|
| **Fabric IQ** | Provides trusted business data and real-time signals | Inventory levels, sales velocity, risk metrics |
| **Foundry IQ** | Reasons over data and recommends intelligent actions | Action recommendations with business context |
| **Work IQ** | Executes approved actions in Microsoft 365 | Tasks assigned, emails sent, documents updated |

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

## What We Are Building Using Work IQ

In this lab, we extend the **Fabric IQ and Foundry IQ** foundation by introducing **Work IQ execution capabilities**.

The solution demonstrates how AI agents can:

- **Detect risks** using Fabric IQ data
- **Recommend actions** using Foundry IQ intelligence
- **Execute workflows** using Work IQ automation
- **Learn policies** for future prevention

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

## What This Section Demonstrates

By building the Work IQ layer in this lab, participants learn how organizations move beyond analytics and intelligence into **AI-powered automated execution**.

You will see how:

- **Fabric IQ provides trusted business intelligence**
- **Foundry IQ enables AI agents to reason and recommend**
- **Work IQ executes actions within Microsoft 365**
- **Policy learning prevents future issues automatically**

Together, **Microsoft Fabric, Fabric IQ, Foundry IQ, and Work IQ** create a single platform that connects **data, intelligence, reasoning, and automated execution** across the enterprise.

---

### [Exercise 1: Provision the Work IQ](/Lab/Lab%203-%20Building%20Work%20IQ/Exercise%201%20-%20Identify%20Stockout%20Risks/Exercise%201%20-%20Identify%20Stockout%20Risks%20with%20AI%20Agents.md)

Install and configure Work IQ to connect with Fabric IQ and Foundry IQ. Detect inventory problems in real time using Copilot.

**What You'll Do:**
- Install Work IQ plugin and verify Node.js setup
- Configure connection to Fabric IQ Data Agent
- Test integration with Foundry IQ agents
- Query for at-risk products and customer impact

**Task 1.1:** Install and Configure Work IQ  \
**Task 1.2:** Connect Copilot to Fabric IQ Ontology  \
**Task 1.3:** Identify Stockout Risks  \
**Task 1.4:** Identify Customer Impact

### [Exercise 2: Work IQ - An Action Taker](/Lab/Lab%203-%20Building%20Work%20IQ/Exercise%202%20-%20Recommend%20and%20Approve/Exercise%202%20-%20Recommend%20and%20Approve%20Inventory%20Actions.md)

Define Work IQ action logic and enable human-in-the-loop approval workflows.

**What You'll Do:**
- Define 4 proposed actions for stockout scenarios
- Create action rules configuration with business logic
- Integrate Work IQ with agents for recommendations
- Build approval workflow with human oversight

**Task 2.1:** Define Work IQ Action Logic  \
**Task 2.2:** Integrate Work IQ with Agents for Recommendations  \
**Task 2.3:** Add Human-in-the-Loop Approval Flow

### [Exercise 3: Creating Automated Workflow](/Lab/Lab%203-%20Building%20Work%20IQ/Exercise%203%20-%20Execute%20and%20Automate/Exercise%203%20-%20Execute%20Actions%20and%20Automate%20Policies.md)

Execute approved actions and implement policy-based automation for future prevention.

**What You'll Do:**
- Configure workflow automation using Work IQ / Power Automate
- Execute actions across Microsoft 365 (Teams, Outlook, SharePoint)
- Monitor execution in real-time
- Implement policy-based automation for future events

**Task 3.1:** Configure Workflow Automation Using Work IQ / Power Automate  \
**Task 3.2:** Implement Policy-Based Automation
