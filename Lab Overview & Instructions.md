# Building Intelligent Solutions with Microsoft Fabric IQ – Hands-on Lab 
 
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

![archi](https://github.com/TechExperiences/Microsoft-Fabric-and-Foundry-IQ-v2/blob/FabricIQ/Lab/media/ArchiFabricIQNew.png)

# Fabric IQ Lab – Scenario Overview

This lab demonstrates how **Fabric IQ serves as an end-to-end intelligence layer** within Microsoft Fabric, transforming **raw enterprise data** into **trusted, business-aware insights**.

Using the **Zava Retail scenario**, participants explore how an organization evolves from **disconnected data and delayed reporting** to a **unified intelligence foundation**, where analytics are grounded in a **shared business language**.

Zava operates hundreds of **physical retail stores** alongside a rapidly growing **e-commerce platform**. Although the company has invested heavily in data platforms and reporting tools, leadership continues to encounter persistent challenges:

- **Siloed data** spread across multiple systems and clouds  
- **Slow, reactive insights** that limit timely decision-making  
- **Inconsistent metrics and definitions** across teams  
- Analytics that lack **business context**, reducing trust and alignment  

To overcome these issues, Zava adopts **Microsoft Fabric with Fabric IQ** to bring together **data engineering, analytics, governance, and semantic intelligence** into a single, integrated platform. Fabric IQ enables teams to model data using a **common business understanding**, ensuring insights are accurate, consistent, and meaningful across the organization.

---

## Personas in the Fabric IQ Scenario

- **April – CEO**  
  Focused on revenue growth, customer experience, and business performance  

- **Rupesh – Chief Data Officer**  
  Driving data unification, governance, and trusted metrics  

- **Eva – Data Engineer**  
  Building reliable, scalable data pipelines and models in Fabric  

- **Serena – Data Analyst**  
  Creating insights using governed, business-aligned semantics  

- **Ryan – Customer**  
  Benefiting indirectly from better insights and data-driven decisions  

---

## Lab Structure

This Fabric IQ lab is designed as a **connected, end-to-end journey**, demonstrating how organizations move from:

**Raw Enterprise Data → Unified Intelligence → Business-Ready Insights**

Participants experience how **Fabric IQ transforms technical data into trusted, business-aware intelligence**, enabling consistent insights across personas—from data teams to executive leadership.
``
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

## What This Lab Demonstrates

By the end of the lab, you will see how:

- **OneLake** enables a **unified, governed data estate**.  
- **Fabric IQ** creates a **shared business language across humans and AI**.  
- **Real-time intelligence** drives **operational awareness** .  
- Organizations move from **analytics to intelligence to action**.
 


 
# Table of Contents

## Building Fabric IQ

### What is Fabric IQ?

**Fabric IQ** is the intelligence layer in Microsoft Fabric that transforms raw enterprise data into a **shared business understanding**.  
Instead of forcing users or AI systems to work directly with tables, schemas, or SQL queries, Fabric IQ introduces a **business-aware model of the organization**.

Fabric IQ allows organizations to define:

- **Business entities** such as stores, products, and inventory.  
- **Relationships** between those entities.  
- **Operational signals** from real-time systems.  
- **Natural language access** to trusted data.

This enables both **humans and AI systems to reason about data using business language** rather than technical data structures.

---

### What is an Ontology in Fabric IQ?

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

### What We Are Building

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

### Real-Time Intelligence and Operations Monitoring

Retail environments generate large volumes of **real-time operational data**.

Fabric IQ integrates these signals into the ontology using:

- **Eventhouse**
- **Operations Agents**

These components monitor live events such as:

- Inventory updates
- Store activity signals
- Operational anomalies

This allows the system to detect issues such as **inventory shortages or demand spikes** before they impact customers.

---

### Fabric Data Agents

Once the ontology is created, **Fabric Data Agents** provide a natural language interface to the business model.

A Data Agent connects directly to the ontology and allows users to ask **business questions in plain language**.

Examples include:

- Which stores experienced the highest stockouts last quarter?
- Which products are driving the most revenue?
- Where is inventory running low right now?

Instead of manually writing SQL queries or exploring dashboards, the agent translates these questions into queries against the ontology.

---

### Connecting the Data Agent to Fabric IQ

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
