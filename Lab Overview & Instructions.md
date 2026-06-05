# Building Intelligent Solutions with Microsoft Fabric IQ, Foundry IQ and Work IQ – Hands-on Lab 
 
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
 
 


## Overview

> **Important:** This lab is structured as three stages (Fabric IQ + Foundry IQ + Work IQ). Complete each lab in order before moving to the next.  

![archi](https://github.com/TechEnablementExperiences/Microsoft-Fabric-and-Foundry-IQ/blob/main/Lab/media/Archinew.png)





This lab demonstrates how **Microsoft Fabric**, **Fabric IQ**, and **Foundry IQ** work together as a single, **end-to-end intelligence platform** to transform **raw enterprise data** into **trusted, business-aware AI actions**.

Using the **Zava Retail scenario**, participants experience how a modern organization evolves from **fragmented data** and **delayed insights** into a **Frontier Organization**—one that is **human-led and AI-operated**.

Zava operates hundreds of **physical stores** alongside a rapidly growing **e-commerce platform**. Despite significant investments in **data and analytics**, leadership continues to face **critical challenges**:

- **Disconnected data sources** across systems and clouds  
- **Slow, delayed insights** that limit responsiveness  
- **Poor customer experience** during peak events such as **Holiday Sales**  
- No shared **“business language”** for **AI systems and agents**

To address these challenges, Zava’s leadership adopts **Microsoft Fabric, Fabric IQ, and  Foundry IQ** to unify **data**, **intelligence**, and **AI execution** across the organization.

---

## Personas in the Scenario

- **April – CEO**, accountable for **revenue, customer experience, and growth**  
- **Rupesh – Chief Data Officer**, responsible for **data unification and governance**  
- **Eva – Data Engineer**, building the **data foundation**  
- **Serena – Data Analyst**, driving **insights using business language**  
- **Miguel – AI Engineer/Data Scientist**, designing **intelligent agents**  
- **Ryan – End customer**, experiencing the **outcomes firsthand**

---

## Lab Structure

The lab is intentionally designed in **three connected stages**, showing the progression from **data to insight to action to execution**.

---

## Lab 1: Fabric IQ — Unified Data to Business Intelligence

Participants begin by establishing a **unified, governed data foundation** in **OneLake**, eliminating **silos** across **batch, historical, and real-time data sources**:

- **Batch and historical data** (Customers, Products, store) land in a **Lakehouse**.  
- **Streaming operational data** (customers, forecasts, inventories, products, carriers) flows into **Eventhouse**.  
- **Microsoft Fabric** provides a **single storage, security, and governance boundary** for **analytics and AI**.

On top of this foundation, **Fabric IQ** converts **raw data** into **shared business understanding**:

  - The **ontology** defines **core business entities** (**Store, Product, Inventory, customer**) and how they relate.
- A **graph representation** reveals how outcomes such as **stockouts, churn, and revenue** are connected.  
- **Real-Time Intelligence (RTI)** enriches the ontology with **live operational signals**.  
- **Operations agents** monitor **anomalies** as the business runs.  
- **Fabric Data Agents** enable **natural language questions** grounded in the **business ontology**.

At this stage, **humans and AI speak the same business language**—not **SQL, schemas, or dashboards**.

---

## Lab 2: Foundry IQ — Business Intelligence to Intelligent Action

Building on the **trusted business context** from **Fabric IQ**, **Foundry IQ** enables **AI agents** that can **reason, collaborate, and act safely**.

In this stage, participants design and observe:

- A **Supervisor Agent** that **orchestrates decisions**.  
- **Specialized agents** (**Inventory, Store, Sales Associate**) with **clear responsibilities**.  
- **Tool-calling integration** with **Fabric Data Agents** for **structured, trusted insights** . 
- **Knowledge grounding** using **Foundry IQ** for **enterprise documents, policies, and rules**.  
- **Azure OpenAI models** hosted in a **governed, auditable Agent Service**.

Agents do not **guess or hallucinate**. They reason over **business-aware intelligence** provided by **Fabric IQ** and operate within **defined governance boundaries**.

---

## End-to-End Scenario: Holiday Sales at Zava

The final architecture comes together during a **high-pressure Holiday Sales in retail scenario**:

- **Inventory Agents** assess **real-time availability**.  
- **Store Agents** reason over **local demand and constraints**.  
- **Sales Associate Agents** guide **customer interactions and fulfillment**.

All **agent interactions** are **observable, evaluated, and governed**, ensuring **trust, transparency, and compliance** at **enterprise scale**.

---

## What This Lab Demonstrates

By the end of the lab, you will see how:

- **OneLake** enables a **unified, governed data estate**.  
- **Fabric IQ** creates a **shared business language across humans and AI**.  
- **Real-time intelligence** drives **operational awareness** . 
- **Foundry IQ** powers **safe, collaborative, multi-agent AI systems**.  
- **Work IQ** enables **in-flow execution within Microsoft 365**.  
- Organizations move from **analytics to intelligence to action to automated execution**.
 


 
# Table of Contents

## Lab 1: Building Fabric IQ

## What is Fabric IQ?

**Fabric IQ** is the intelligence layer in Microsoft Fabric that transforms raw enterprise data into a **shared business understanding**.  
Instead of forcing users or AI systems to work directly with tables, schemas, or SQL queries, Fabric IQ introduces a **business-aware model of the organization**.

Fabric IQ allows organizations to define:

- **Business entities** such as stores, products, and inventory.  
- **Relationships** between those entities.  
- **Operational signals** from real-time systems.  
- **Natural language access** to trusted data.

This enables both **humans and AI systems to reason about data using business language** rather than technical data structures.

---

## What is an Ontology in Fabric IQ?

An **ontology** in Fabric IQ represents the **business model of the organization**.

It defines:

- **Entities** – the core objects in the business domain.  
- **Attributes** – properties that describe each entity.
- **Relationships** – how entities connect to each other.  

Instead of viewing data as isolated tables, the ontology represents the business as a **connected graph of meaning**.

Example retail entities include:

| Entity | Description |
|------|-------------|
| Store | Physical retail locations |
| Product | Items sold across stores and online |
| Inventory | Product availability across locations |


The ontology provides a **shared business language** that both people and AI systems can understand.

---

## What We Are Building

In this lab, participants build a **retail intelligence model** for the **Zava Retail organization**.

The goal is to transform fragmented operational data into a **connected business knowledge layer**.

The solution combines several Fabric capabilities:

| Component | Purpose |
|----------|--------|
| Lakehouse | Stores historical and batch retail data |
| Eventhouse | Processes real-time operational signals |
| Ontology | Represents the retail business domain as connected entities |

By combining these components, the platform moves beyond raw analytics to create a **business-aware intelligence layer**.

---

## Real-Time Intelligence and Operations Monitoring

Retail environments generate large volumes of **real-time operational data**.

Fabric IQ integrates these signals into the ontology using:

- **Eventstream**
- **Eventhouse**
- **Operations Agents**

These components monitor live events such as:

- Inventory updates
- Store activity signals
- Operational anomalies

This allows the system to detect issues such as **inventory shortages or demand spikes** before they impact customers.

---

## Fabric Data Agents

Once the ontology is created, **Fabric Data Agents** provide a natural language interface to the business model.

A Data Agent connects directly to the ontology and allows users to ask **business questions in plain language**.

Examples include:

- Which stores experienced the highest stockouts last quarter?
- Which products are driving the most revenue?
- Where is inventory running low right now?

Instead of manually writing SQL queries or exploring dashboards, the agent translates these questions into queries against the ontology.

---

## Connecting the Data Agent to Fabric IQ

In the final step of the Fabric IQ lab, the **Fabric Data Agent** is connected directly to the **Ontology**.

This allows the agent to:

- Understand business entities and relationships  
- Query both historical and real-time data  
- Provide explainable answers grounded in the business model  

At this stage, the organization has established a **trusted intelligence layer** where both humans and AI systems can reason about the business using the same language.

This intelligence foundation becomes the starting point for the next stage of the lab, where **Foundry IQ introduces AI agents that can act on this intelligence**.

### [Exercise 1: Create a Workspace for Fabric IQ](/Lab/Lab%201-%20Building%20Fabric%20IQ/Exercise%201-%20Create%20a%20Workspace%20for%20Fabric%20IQ/Set%20up%20a%20Fabric%20workspace%20with%20proper%20capacity.md)

**Task 1.1:** User login to Fabric  \
**Task 1.2:** Set up a Fabric workspace with proper capacity 

### [Exercise 2: Generate Ontology Data](/Lab/Lab%201-%20Building%20Fabric%20IQ/Exercise%202%20-%20Generate%20Ontology%20Data/Generate%20Ontology%20Data.md)

**Task 2.1:** Building a Lakehouse \
**Task 2.2:** Building an Eventhouse \
**Task 2.3:** Loading data into Lakehouse and Eventhouse

### [Exercise 3: Create Ontology](/Lab/Lab%201-%20Building%20Fabric%20IQ/Exercise%203%20-%20Create%20Ontology/Create%20Ontology.md)
**Task 3.1:** Generate ontology from package \
**Task 3.2:** Ontology Validation

### [Exercise 4: Creating a Data Agent with Ontology](/Lab/Lab%201-%20Building%20Fabric%20IQ/Exercise%204%20-%20Creating%20a%20Data%20Agent%20with%20Ontology/Creating%20a%20Data%20Agent%20with%20Ontology.md)
**Task 4.1:** Create a data agent with an ontology as the data source  \
**Task 4.2:** Validate the data agent using natural language queries 


### [Exercise 5: Create Operations Agent (Fabric IQ)](/Lab/Lab%201-%20Building%20Fabric%20IQ/Exercise%205%20-%20Build%20Operations%20agent/Create%20Operations%20Agent%20(Fabric%20IQ).md)

**Task 5.1:** Create Operations Agent  \
**Task 5.2:** Observe agent behavior in real-time  
  

---

## Lab 2: Building Foundry IQ

## Why Foundry IQ?

In modern organizations, **data alone is not enough**. Businesses need systems that can **reason, collaborate, and act** based on trusted intelligence.

After building a unified data foundation and business ontology using **Microsoft Fabric and Fabric IQ**, the next challenge is transforming those insights into **real-world business actions**.

This is where **Foundry IQ** becomes essential.

**Foundry IQ** enables organizations to build **intelligent, multi-agent AI systems** that operate on trusted enterprise knowledge and structured business intelligence.

Rather than relying on isolated prompts or disconnected data sources, Foundry IQ allows agents to:

- Access **structured insights from Fabric Data Agents**
- Ground answers in **enterprise documents and policies**
- Reason over **business-aware context**
- Collaborate with **other specialized agents**
- Operate within **secure and governed enterprise environments**

Foundry IQ bridges the final gap in the intelligence lifecycle:

| Layer | Purpose | Example |
|------|--------|--------|
| Data | Unified enterprise data foundation | OneLake, Lakehouse, Eventhouse |
| Intelligence | Business understanding of the data | Fabric IQ Ontology |
| Action | AI agents that reason and execute | Foundry IQ Agents |

Most analytics platforms stop at **dashboards and reports**.  
Foundry IQ moves organizations beyond insights into **intelligent automation and decision execution**.

In this lab, Foundry IQ enables the **Zava Retail organization** to deploy AI agents that can assist employees, guide customers, and respond to operational conditions in real time.

---

## What We Are Building Using Foundry IQ

In this lab scenario, we extend the **Fabric IQ business intelligence layer** by introducing **AI agents that can act on that intelligence**.

The solution models a **modern retail environment** where AI agents assist both employees and customers by combining structured insights with enterprise knowledge.

## Intelligent Agent System

The architecture introduces a **Supervisor Agent** that orchestrates several specialized agents:

| Agent | Responsibility |
|------|---------------|
| Supervisor Agent | Coordinates decisions and routes tasks to the appropriate specialized agents |
| Inventory Agent | Uses Fabric Data Agents to understand stock levels and inventory conditions |
| Rewards Campaign Agent | Designs and evaluates promotional campaigns, loyalty rewards, and customer engagement strategies |
| Sales Associate Agent | Assists customers with product questions and purchasing guidance |

Each agent performs a **specific business function**, but all operate using the same trusted intelligence from **Fabric IQ**.

---

## Enterprise Knowledge Sources

To ensure agents respond with **accurate and trusted information**, the system integrates multiple enterprise data sources.

These sources provide both **structured and unstructured knowledge** that agents can use when answering questions or making decisions.

Configured data sources and services for the solution include:

| Data Source | Description |
|-------------|-------------|
| Inventory Data Agent | Configured the Fabric Data Agent for inventory data |
| Product Catalog | Stored and managed in Azure Cosmos DB |
| Return Policy Documents | Stored in Microsoft Fabric OneLake |
| Customer Loyalty Data | Stored in Azure Blob Storage

These sources allow agents to combine **business intelligence with enterprise knowledge**.

For example:

- The **Inventory Agent** retrieves real-time inventory insights through the **Fabric Data Agent**.
- The **Sales Associate Agent** answers product questions using **policy documents**.
- The **Supervisor Agent** coordinates decisions by combining both structured insights and document-based knowledge.

---

## Intelligent Workflow Scenario

The system is designed around the **Zava Retail scenario**, where AI agents support operations during high-demand retail events.

During major retail periods such as **Holiday Sales**, agents collaborate to assist both employees and customers.

Examples of agent-driven workflows include:

- Checking **real-time inventory availability**
- Answering **customer product questions**
- Applying **promotion and loyalty logic**
- Ensuring actions comply with **company policies**

Agents do not rely on guesses or hallucinated responses. Instead, they reason over **trusted intelligence provided by Fabric IQ** and **enterprise knowledge grounded in Foundry IQ**.

---

## How Foundry IQ Enables Intelligent Agents

Foundry IQ provides the infrastructure required for **enterprise-ready agent systems**.

Key capabilities include:

| Capability | Description |
|-----------|-------------|
| Knowledge Grounding | Agents retrieve information from enterprise documents and data sources |
| Tool Calling | Agents invoke Fabric Data Agents and other services to retrieve insights |
| Multi-Agent Collaboration | Supervisor agents orchestrate specialized agents |
| Governance and Security | Agents operate inside a controlled and auditable environment |
| Observability | Every interaction can be monitored and evaluated |

These capabilities allow organizations to deploy **AI agents that are not only intelligent but also trustworthy and governed**.

---

## What This Section Demonstrates

By building the Foundry IQ layer in this lab, participants learn how organizations move beyond analytics into **AI-powered operational intelligence**.

You will see how:

- **Fabric IQ provides trusted business intelligence**
- **Foundry IQ enables AI agents to reason and act**
- **Enterprise knowledge sources ground agent responses**
- **Multi-agent systems collaborate to solve business problems**

Together, **Microsoft Fabric, Fabric IQ, and Foundry IQ** create a single platform that connects **data, intelligence, and AI action** across the enterprise.


### [Exercise 1: Provision the AI Foundry Foundation](/Lab/Lab%202-%20Building%20Foundry%20IQ/Exercise%201%20-%20Provision%20the%20AI%20Foundry%20Foundation/Exercise1-Provision%20the%20AI%20Foundry%20Foundation.md)

Set up governance, compute, models, and secure connectivity for the agentic platform.

 **Task 1.1:** Provision a Foundry Hub and project \
 **Task 1.2:** Deploy LLM and embedding models 
 
### [Exercise 2: Integrate Enterprise Knowledge via Foundry IQ](/Lab/Lab%202-%20Building%20Foundry%20IQ/Exercise%202%20-%20Integrate%20Enterprise%20Knowledge%20via%20Foundry%20IQ/Ex2-Integrate%20Enterprise%20Knowledge%20via%20Foundry%20IQ.md)
Connect the agent to live enterprise data using indexed and federated patterns for "Zero-ETL" RAG.

  **Task 2.1:** Set up indexed sources for unstructured files and federated sources for real-time structured data retrieval \
  **Task 2.2:** Connect to a Microsoft Fabric Lakehouse to enable direct access to enterprise data

### [Exercise 3: Build Intelligent Agents with Tool Calling](/Lab/Lab%202-%20Building%20Foundry%20IQ/Exercise%203%20-%20Build%20an%20intelligent%20agent%20with%20Tool%20Calling/Ex3-Build%20an%20intelligent%20agent%20with%20Tool%20Call.md)
Define agent behavior and enable tool‑based interactions.

 **Task 3.1:** Create agent persona and system instructions \
 **Task 3.2:** Attach configured knowledge sources to the agent \
 **Task 3.3:** Implement agent tool calling capabilities 

### [Exercise 4: Multi-Agent Orchestration and Validation](/Lab/Lab%202-%20Building%20Foundry%20IQ/Exercise%204%20-%20Multi-Agent%20Orchestration%20and%20Validation/Ex4-Multi-Agent%20Orchestration%20and%20Validation.md)
Implement advanced agent-to-agent communication and verify the complete workflow.

 **Task 4.1:** Configure multi-agent orchestrator and specialist agents  
 **Task 4.2:** Validate the end-to-end agentic workflow \
 **Task 4.3:** Inspect the execution path using the Trace tool

### [Exercise 5: Observability, Evaluation & Guardrails](/Lab/Lab%202-%20Building%20Foundry%20IQ/Exercise%205%20-%20Observability%2C%20Evaluation%20%26%20Guardrails/Exercise5-Observability%2C%20Evaluation%20%26%20Guardrails.md)
Ensure monitoring, safety, and continuous evaluation.

 **Task 5.1:** Enforce guardrails and safety policies \
 **Task 5.2:** Define evaluation metrics and run offline/online assessments

---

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
