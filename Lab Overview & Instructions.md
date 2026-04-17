# Building Intelligent Solutions with Microsoft Foundry IQ – Hands-on Lab 
 
**The estimated time to complete this lab is 1-2 hours.**
 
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
![archi](https://github.com/TechEnablementExperiences/Microsoft-Fabric-and-Foundry-IQ/blob/main/Lab/media/Archinew.png)

# Lab Overview:
This lab demonstrates how **Foundry IQ** enables a **single, end-to-end intelligence layer** that transforms enterprise signals into **trusted, business-aware AI actions**.

Using the **Zava Retail** scenario, participants experience how an organization evolves from **fragmented understanding** and **delayed decision-making** into a **Frontier Organization**—one that is **human-led and AI-operated**.

Zava operates hundreds of **physical retail stores** alongside a rapidly growing **e-commerce platform**. While data exists across the business, leadership continues to face fundamental intelligence challenges:

- Business knowledge is **scattered across systems and documents**
- Insights arrive **too late** to drive real-time decisions
- AI systems lack **shared business meaning and guardrails**
- No consistent **business language** to guide AI agents during critical moments such as **Holiday Sales**

To address this, Zava adopts **Foundry IQ** as the intelligence foundation that connects **business context, enterprise knowledge, and AI execution**.

---

## Personas in the Scenario

The Foundry IQ story is experienced through key enterprise personas:

- **April — CEO**  
  Focused on **revenue, growth, and customer experience**

- **Rupesh — Chief Data Officer**  
  Responsible for **business definitions, governance, and trust**

- **Miguel — AI Engineer / Data Scientist**  
  Designs **intelligent, governed AI agents**

- **Ryan — End Customer**  
  Experiences the **outcomes of AI-driven decisions**

---

## Foundry IQ: From Business Intelligence to Intelligent Action

**Foundry IQ** provides the **business-aware intelligence layer** that AI agents rely on to reason and act correctly.

Instead of operating on raw signals or assumptions, agents use **shared business definitions, policies, and enterprise knowledge** curated in Foundry IQ. This ensures that AI behavior aligns with how the business actually operates.

In this stage of the lab, participants design and observe:

- A **Supervisor Agent** that coordinates decisions using trusted business context
- **Specialized agents** (Inventory, Store, Sales Associate) with clearly defined responsibilities
- **Knowledge grounding** using Foundry IQ for enterprise documents, policies, and operational rules
- **Tool-calling integration** that allows agents to retrieve structured insights while respecting governance boundaries
- **Azure OpenAI models** running within a **governed, observable, and auditable agent environment**

Agents do not **guess or hallucinate**. Every decision is grounded in **business-aware intelligence** provided by Foundry IQ and constrained by enterprise rules.

---

## End-to-End Scenario: Holiday Sales at Zava

The value of Foundry IQ becomes clear during a **high-pressure Holiday Sales scenario**.

- **Inventory Agents** reason using consistent definitions of availability and commitments
- **Store Agents** apply local constraints, policies, and demand signals
- **Sales Associate Agents** guide customer interactions based on trusted business context

All agent decisions are **traceable, observable, and governed**, ensuring **trust, transparency, and compliance** even at scale.

---

## What This Lab Demonstrates

By the end of the lab, participants understand how **Foundry IQ**:

- Establishes a **shared business language for AI**
- Grounds agent reasoning in **enterprise knowledge and governance**
- Enables **safe, collaborative, multi-agent execution**
- Moves organizations from **insight to intelligence to action**

**Foundry IQ** is the critical layer that turns AI from an experiment into a **reliable, business-aligned operating model**.
``

 
## Table of Contents

### Building Foundry IQ

### Why Foundry IQ?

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

### What We Are Building Using Foundry IQ

In this lab scenario, we extend the **Fabric IQ business intelligence layer** by introducing **AI agents that can act on that intelligence**.

The solution models a **modern retail environment** where AI agents assist both employees and customers by combining structured insights with enterprise knowledge.

### Intelligent Agent System

The architecture introduces a **Supervisor Agent** that orchestrates several specialized agents:

| Agent | Responsibility |
|------|---------------|
| Supervisor Agent | Coordinates decisions and routes tasks to the appropriate specialized agents |
| Inventory Agent | Uses Fabric Data Agents to understand stock levels and inventory conditions |
| Rewards Campaign Agent | Designs and evaluates promotional campaigns, loyalty rewards, and customer engagement strategies |
| Sales Associate Agent | Assists customers with product questions and purchasing guidance |

Each agent performs a **specific business function**, but all operate using the same trusted intelligence from **Fabric IQ**.

---

### Enterprise Knowledge Sources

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

### Intelligent Workflow Scenario

The system is designed around the **Zava Retail scenario**, where AI agents support operations during high-demand retail events.

During major retail periods such as **Holiday Sales**, agents collaborate to assist both employees and customers.

Examples of agent-driven workflows include:

- Checking **real-time inventory availability**
- Answering **customer product questions**
- Applying **promotion and loyalty logic**
- Ensuring actions comply with **company policies**

Agents do not rely on guesses or hallucinated responses. Instead, they reason over **trusted intelligence provided by Fabric IQ** and **enterprise knowledge grounded in Foundry IQ**.

---

### How Foundry IQ Enables Intelligent Agents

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

### What This Section Demonstrates

By building the Foundry IQ layer in this lab, participants learn how organizations move beyond analytics into **AI-powered operational intelligence**.

You will see how:

- **Fabric IQ provides trusted business intelligence**
- **Foundry IQ enables AI agents to reason and act**
- **Enterprise knowledge sources ground agent responses**
- **Multi-agent systems collaborate to solve business problems**

Together, **Microsoft Fabric, Fabric IQ, and Foundry IQ** create a single platform that connects **data, intelligence, and AI action** across the enterprise.




### [Exercise 1: Building the Foundry IQ Intelligence Foundation](/Lab/https://github.com/TechExperiences/Microsoft-Fabric-and-Foundry-IQ-v2/blob/FoundryIQ/Lab/Lab%20Building%20Foundry%20IQ/Exercise%201%20-%20Creating%20Lakehouse%20for%20Foundry%20IQ/Exercise1-Creating%20Lakehouse%20for%20Foundry%20IQ.md)

Establish the Data and Intelligence Foundation for Foundry IQ

 **Task 1.1:** Build the Intelligence Foundation with Lakehouse and Data Agent 

### [Exercise 2: Provision the AI Foundry Foundation](/Lab/Lab%202-%20Building%20Foundry%20IQ/Exercise%201%20-%20Provision%20the%20AI%20Foundry%20Foundation/Exercise1-Provision%20the%20AI%20Foundry%20Foundation.md)

Set up governance, compute, models, and secure connectivity for the agentic platform.

 **Task 2.1:** Provision a Foundry Hub and project \
 **Task 2.2:** Deploy LLM and embedding models 
 
### [Exercise 3: Integrate Enterprise Knowledge via Foundry IQ](/Lab/Lab%202-%20Building%20Foundry%20IQ/Exercise%202%20-%20Integrate%20Enterprise%20Knowledge%20via%20Foundry%20IQ/Ex2-Integrate%20Enterprise%20Knowledge%20via%20Foundry%20IQ.md)
Connect the agent to live enterprise data using indexed and federated patterns for "Zero-ETL" RAG.

  **Task 3.1:** Set up indexed sources for unstructured files and federated sources for real-time structured data retrieval \
  **Task 3.2:** Connect to a Microsoft Fabric Lakehouse to enable direct access to enterprise data

### [Exercise 4: Build Intelligent Agents with Tool Calling](/Lab/Lab%202-%20Building%20Foundry%20IQ/Exercise%203%20-%20Build%20an%20intelligent%20agent%20with%20Tool%20Calling/Ex3-Build%20an%20intelligent%20agent%20with%20Tool%20Call.md)
Define agent behavior and enable tool‑based interactions.

 **Task 4.1:** Create agent persona and system instructions \
 **Task 4.2:** Attach configured knowledge sources to the agent \
 **Task 4.3:** Implement agent tool calling capabilities 

### [Exercise 5: Multi-Agent Orchestration and Validation](/Lab/Lab%202-%20Building%20Foundry%20IQ/Exercise%204%20-%20Multi-Agent%20Orchestration%20and%20Validation/Ex4-Multi-Agent%20Orchestration%20and%20Validation.md)
Implement advanced agent-to-agent communication and verify the complete workflow.

 **Task 5.1:** Configure multi-agent orchestrator and specialist agents  
 **Task 5.2:** Validate the end-to-end agentic workflow \
 **Task 5.3:** Inspect the execution path using the Trace tool

### [Exercise 6: Observability, Evaluation & Guardrails](/Lab/Lab%202-%20Building%20Foundry%20IQ/Exercise%205%20-%20Observability%2C%20Evaluation%20%26%20Guardrails/Exercise5-Observability%2C%20Evaluation%20%26%20Guardrails.md)
Ensure monitoring, safety, and continuous evaluation.

 **Task 6.1:** Enforce guardrails and safety policies \
 **Task 6.2:** Define evaluation metrics and run offline/online assessments
