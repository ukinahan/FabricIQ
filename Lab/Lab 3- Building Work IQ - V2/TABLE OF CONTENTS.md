# Lab 3: Building Work IQ — Table of Contents

**Total Lab Time:** 1-3 hours

---

## Quick Navigation

### 📋 Start Here
1. **[Prerequisites for Lab 3](Prerequisites%20for%20Lab%203.md)** (20-30 min)
   - System requirements (Node.js 18+)
   - Microsoft 365 access verification
   - Work IQ installation
   - Admin consent setup
   - Configuration verification

2. **[Lab 3 Overview](Lab%203%20Overview.md)** (10 min read)
   - What is Work IQ?
   - The business challenge (stockout prevention)
   - Architecture overview
   - Key concepts
   - What you'll build

---

### 🎯 Three Main Exercises

#### **Exercise 1: Identify Stockout Risks** (30-45 minutes)
📄 [Exercise 1 - Identify Stockout Risks with AI Agents](Exercise%201%20-%20Identify%20Stockout%20Risks/Exercise%201%20-%20Identify%20Stockout%20Risks%20with%20AI%20Agents.md)

**What you'll do:**
- Install and configure Work IQ
- Connect Copilot to Fabric IQ Ontology
- Query for at-risk products in real-time
- Analyze inventory forecasts
- Identify customer impact

**Key Tasks:**
- Task 1.1: Install Work IQ
- Task 1.2: Connect to Fabric IQ Ontology
- Task 1.3: Identify stockout risks
- Task 1.4: Identify customer impact

**Outcome:**
✅ Real-time risk detection dashboard
✅ At-risk products identified
✅ Customer impact visibility

---

#### **Exercise 2: Recommend & Approve** (30-45 minutes)
📄 [Exercise 2 - Recommend and Approve Inventory Actions](Exercise%202%20-%20Recommend%20and%20Approve/Exercise%202%20-%20Recommend%20and%20Approve%20Inventory%20Actions.md)

**What you'll do:**
- Define action logic for different scenarios
- Generate AI-powered recommendations
- Use Work IQ to find the right approvers
- Create approval workflows
- Simulate the approval process

**Key Tasks:**
- Task 2.1: Define action rules (transfer, expedite, notify)
- Task 2.2: Integrate Work IQ for recommendations
- Task 2.3: Add human-in-the-loop approval

**Outcome:**
✅ Intelligent action recommendations
✅ Approval workflows configured
✅ Right approvers identified automatically

---

#### **Exercise 3: Execute & Automate** (45-60 minutes)
📄 [Exercise 3 - Execute Actions and Automate Policies](Exercise%203%20-%20Execute%20and%20Automate/Exercise%203%20-%20Execute%20Actions%20and%20Automate%20Policies.md)

**What you'll do:**
- Execute approved actions in Microsoft 365
- Assign tasks to warehouse teams in Teams
- Send customer notifications via Outlook
- Update shared documents
- Learn patterns and enable automation
- Create policies for future prevention

**Key Tasks:**
- Task 3.1: Configure and execute workflows
- Task 3.2: Implement policy-based automation

**Outcome:**
✅ Actions executed automatically in Microsoft 365
✅ Real-time execution monitoring
✅ Automation policy enabled for future events
✅ 75% reduction in manual work

---

## Learning Path

```
STEP 1: Prerequisites
   ↓
   Verify all systems are ready
   Install Work IQ
   Grant admin consent
   ↓
STEP 2: Lab Overview
   ↓
   Understand the business scenario
   Learn key concepts
   Review architecture
   ↓
STEP 3: Exercise 1 - Risk Detection
   ↓
   Connect Work IQ to Fabric IQ
   Query for inventory risks
   Identify at-risk products
   ↓
STEP 4: Exercise 2 - Recommendations
   ↓
   Configure action logic
   Generate recommendations
   Set up approval workflows
   ↓
STEP 5: Exercise 3 - Execution & Automation
   ↓
   Execute actions in Microsoft 365
   Monitor in real-time
   Enable automation policies
   ↓
SUCCESS: You've built Work IQ end-to-end! ✅
```

---

## Key Concepts You'll Learn

| Concept | Where You Learn It | Why It Matters |
|---------|-------------------|---------------|
| **Context-Aware Copilot** | Exercise 1 | Copilot understands who you are and what matters to your business |
| **Fabric IQ Integration** | Exercise 1 | Get real-time insights without writing SQL |
| **Intelligent Recommendations** | Exercise 2 | AI suggests actions based on business logic |
| **Human-in-the-Loop** | Exercise 2 | Humans approve before actions execute |
| **Microsoft 365 Execution** | Exercise 3 | Actions execute directly in Teams, Outlook, SharePoint |
| **Real-Time Monitoring** | Exercise 3 | Track progress of approved actions |
| **Policy Learning** | Exercise 3 | System learns patterns for automatic prevention |
| **Governance & Audit** | Exercise 3 | Complete transparency of all actions |

---

## Architecture Overview

### Data Layer (Fabric IQ) → Intelligence Layer (Foundry IQ) → Action Layer (Work IQ)

```
┌────────────────────────────────────────────────────────┐
│           ZAVA RETAIL — HOLIDAY SALES EVENT            │
└────────────────────────────────────────────────────────┘
                          ↓
┌────────────────────────────────────────────────────────┐
│  LAYER 1: DATA INTELLIGENCE (Fabric IQ — Lab 1)       │
│  ✅ Ontology (Stores, Products, Inventory)            │
│  ✅ Real-time data (Eventhouse, streaming)            │
│  ✅ Business rules (relationships, measures)          │
│  ✅ Data Agent (natural language queries)             │
└────────────────────────────────────────────────────────┘
                          ↓
┌────────────────────────────────────────────────────────┐
│  LAYER 2: INTELLIGENT REASONING (Foundry IQ — Lab 2)  │
│  ✅ Supervisor Agent (orchestrates decisions)         │
│  ✅ Specialist agents (Inventory, Sales, Store)       │
│  ✅ Tool calling (integrates Fabric Data Agents)      │
│  ✅ Knowledge grounding (enterprise documents)        │
│  ✅ Multi-agent collaboration (coordinated actions)   │
└────────────────────────────────────────────────────────┘
                          ↓
┌────────────────────────────────────────────────────────┐
│  LAYER 3: WORKPLACE EXECUTION (Work IQ — Lab 3)       │
│  ✅ Context awareness (M365 roles, meetings, etc)     │
│  ✅ Intelligent recommendations (what to do)          │
│  ✅ Approval workflows (human in the loop)            │
│  ✅ In-flow execution (Teams, Outlook, SharePoint)    │
│  ✅ Real-time monitoring (progress tracking)          │
│  ✅ Automation policies (prevent future issues)       │
│  ✅ Audit & governance (transparency)                 │
└────────────────────────────────────────────────────────┘
                          ↓
         ┌──────────────────────────────┐
         │   BUSINESS OUTCOME ACHIEVED  │
         │  Stockouts Prevented ✅      │
         │  Customers Satisfied ✅      │
         │  Teams Empowered ✅          │
         │  Process Automated ✅        │
         └──────────────────────────────┘
```

---

## Time Breakdown

| Component | Time | Notes |
|-----------|------|-------|
| Prerequisites Setup | 20-30 min | One-time setup |
| Lab Overview Read | 10 min | Understanding context |
| Exercise 1 | 30-45 min | Risk detection |
| Exercise 2 | 30-45 min | Recommendations & approval |
| Exercise 3 | 45-60 min | Execution & automation |
| **Total** | **1.5-3 hours** | Includes setup time |

**Time-Saving Tip:** If prerequisites are already verified, you can start Exercise 1 in ~15 minutes.

---

## Success Criteria

By the end of Lab 3, you'll have successfully:

✅ **Exercise 1:**
- [ ] Work IQ installed and configured
- [ ] Connected to Fabric IQ Ontology
- [ ] Identified at-risk products
- [ ] Analyzed inventory forecasts
- [ ] Found at-risk customer orders

✅ **Exercise 2:**
- [ ] Defined action logic for different scenarios
- [ ] Generated AI recommendations
- [ ] Identified right approvers automatically
- [ ] Created approval workflows
- [ ] Simulated approval process

✅ **Exercise 3:**
- [ ] Executed actions in Microsoft 365 (Teams, Outlook, SharePoint)
- [ ] Assigned tasks to warehouse team
- [ ] Notified customers proactively
- [ ] Monitored execution in real-time
- [ ] Enabled automation policies for future events

---

## What You Can Do After Lab 3

Once you complete this lab, you can:

🚀 **Extend the Work IQ solution to:**
- Multi-store coordination (stockouts in 3+ stores simultaneously)
- Supplier system integration (auto-confirm expedite orders)
- Customer preference learning (email vs Teams vs phone)
- Cost optimization (recommend cheapest action)
- Predictive prevention (prevent stockouts before they happen)

🚀 **Apply the same pattern to other scenarios:**
- Employee onboarding (IT, HR, manager coordination)
- Contract approvals (identify signers, route for signature, execute)
- Incident response (escalate, notify, assign, track)
- Customer support (identify issues, recommend solutions, assign)
- Compliance workflows (enforce policies, audit, report)

---

## Personas & Roles in Lab 3

| Persona | Role | Appears In | Task |
|---------|------|-----------|------|
| **Ashley** | Store Manager | All Exercises | Reviews risks, approves actions |
| **Ryan** | Store Associate | Exercise 3 | Receives task assignments |
| **Rupesh** | Chief Data Officer | Exercise 2-3 | Approves high-cost actions |
| **Marcus** | Warehouse Manager | Exercise 2-3 | Approves notifications |
| **Joe** | Customer | Exercise 1, 3 | Receives order updates |
| **Copilot** | AI Assistant | All Exercises | Analyzes, recommends, executes |

---

## Files & Structure

```
Lab 3- Building Work IQ/
├── TABLE OF CONTENTS.md (you are here)
├── Lab 3 Overview.md
├── Prerequisites for Lab 3.md
├── Exercise 1 - Identify Stockout Risks/
│   └── Exercise 1 - Identify Stockout Risks with AI Agents.md
├── Exercise 2 - Recommend and Approve/
│   └── Exercise 2 - Recommend and Approve Inventory Actions.md
└── Exercise 3 - Execute and Automate/
    └── Exercise 3 - Execute Actions and Automate Policies.md
```

---

## Ready to Start?

### Option A: Start from the beginning
1. Begin with **[Prerequisites for Lab 3](Prerequisites%20for%20Lab%203.md)**
2. Then read **[Lab 3 Overview](Lab%203%20Overview.md)**
3. Then work through **[Exercise 1](Exercise%201%20-%20Identify%20Stockout%20Risks/Exercise%201%20-%20Identify%20Stockout%20Risks%20with%20AI%20Agents.md)**

### Option B: Jump to a specific exercise
- **[Exercise 1 - Risk Detection](Exercise%201%20-%20Identify%20Stockout%20Risks/Exercise%201%20-%20Identify%20Stockout%20Risks%20with%20AI%20Agents.md)** (if you're comfortable with setup)
- **[Exercise 2 - Recommendations](Exercise%202%20-%20Recommend%20and%20Approve/Exercise%202%20-%20Recommend%20and%20Approve%20Inventory%20Actions.md)** (if you completed Exercise 1)
- **[Exercise 3 - Execution](Exercise%203%20-%20Execute%20and%20Automate/Exercise%203%20-%20Execute%20Actions%20and%20Automate%20Policies.md)** (if you completed Exercises 1-2)

---

## Questions or Issues?

- **Setup issues?** See [Prerequisites - Troubleshooting](Prerequisites%20for%20Lab%203.md#troubleshooting-setup-issues)
- **Technical questions?** Check the specific exercise documentation
- **Need support?** Contact your lab facilitator or see [Support](Prerequisites%20for%20Lab%203.md#support)

---

**Let's build Work IQ! 🚀**

Start with [Prerequisites for Lab 3](Prerequisites%20for%20Lab%203.md) →
