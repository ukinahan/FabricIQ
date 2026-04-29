# Exercise 4: 🔄 Multi-Agent Orchestration and Validation

This exercise focuses on configuring and validating **multi-agent workflows** that coordinate interactions between specialized agents to support end-to-end business processes.

During high-demand events such as **Holiday Sales**, multiple domain-specific agents collaborate to deliver seamless customer experiences:

- Interior Designer Agent recommends products  
- Rewards Agent applies eligible discounts  
- Responsible AI Agent blocks unsafe or non-compliant prompts  
- Checkout Agent finalizes the customer order  

All agent interactions are orchestrated by the **Supervisor Agent** to ensure coordinated decision-making across systems.

## ✅ Outcome
- Multi-agent orchestration successfully configured  
- Business-aligned AI workflows enabled  
- Safe and scalable automation across agent-driven processes


### Task 4.1: Configure multi-agent orchestrator and specialist agents

1. Click on **Workflows**.

  ![Step 1.png](../../media/image62.png)

2. Click on **Create** and then click on **Blank workflow**.

  ![Step 2.png](../../media/image63.png)

3. Click on **YAML**.

  ![Step 3.png](../../media/image64.png)

4. Paste the below following **YAML script** and click on **Save**.

```
kind: workflow
trigger:
  kind: OnConversationStart
  id: trigger_wf
  actions:
    - kind: SetVariable
      id: action-1768237669100
      variable: Local.Var2679
      value: =System.LastMessage
    - kind: InvokeAzureAgent
      id: action-1768237693978
      agent:
        name: Supervisor-Agent
      input:
        messages: =System.LastMessage
      output:
        autoSend: true
        messages: Local.Var5755
    - kind: ConditionGroup
      conditions:
        - condition: =Last(Local.Var5755).Text = "Sales-Associate-Agent"
          actions:
            - kind: InvokeAzureAgent
              id: action-1768237857121
              agent:
                name: Sales-Associate-Agent
              input:
                messages: =System.LastMessage
              output:
                autoSend: true
          id: if-action-1768237712578-0
        - condition: =Last(Local.Var5755).Text = "Rewards-Campaign-Agent"
          actions:
            - kind: InvokeAzureAgent
              id: action-1768237897049
              agent:
                name: Rewards-Campaign-Agent
              input:
                messages: =System.LastMessage
              output:
                autoSend: true
          id: if-action-1768237712578-0p9xo7ga
        - condition: =Last(Local.Var5755).Text = "Inventory-Agent"
          actions:
            - kind: InvokeAzureAgent
              id: action-1768237934785
              agent:
                name: Inventory-Agent
              input:
                messages: =System.LastMessage
              output:
                autoSend: true
          id: if-action-1768237712578-ma22fceo
      id: action-1768237712578
      elseActions:
        - kind: SendActivity
          activity: " "
          id: action-1768238054760
id: ""
name: FoundryIQ-Workflow
description: ""
```
  ![Step 4.png](../../media/image65.png)

5. Enter **FoundryIQ-Workflow** in the Workflow Name field and click on **Save** button.

  ![Step 5.png](../../media/image66.png)

6. Review the **workflow**, click on **Publish** dropdown, then click on **Publish as workflow app**.

**Note:** You may see the workflow in a **horizontal layout** by default. If you want to change it to vertical, click on the Vertical Layout button.

  ![Step 6.png](../../media/image67.png)

7. Select the checkbox, then click on **Publish**.

  ![Step 7.png](../../media/image68.png)

  > It might take few seconds to publish workflow in Foundry.
  
8. The workflow published successfully. Click on **Close**.
  
    ![Step 8.png](../../media/image99.png)


### Task 4.2: Inspect the execution path using the Trace tool
 
1. In the Workflow page, click on **Traces**, then click on **Connect**.
 
**Note:** If you do not see the option to **Connect** to Application Insights, ignore Steps 1,2 and 3, as Application Insights has already been connected.
 
  ![Step 1.png](../../media/image101.png)
 
2. click on **Create new resource**.
 
  ![Step 2.png](../../media/image102.png)
 
3. Enter name as **foundryiq-app-insight**, click on **Create**
 
  ![Step 3.png](../../media/image103.png)
 
 
### Task 4.3: Validate the end-to-end agentic workflow
 
**Note:** This section demonstrates how individual agents are invoked and how they operate.
Note: Before validating the workflow, test the individual agents and approve the tools. Tool approval cannot be completed within the workflow preview and may result in errors. Also, this feature is currently in preview.
 
1. Click on **Preview**.
 
  ![Step 1.png](../../media/image69.png)
 
2. Enter prompt `Hey! I'm planning to paint my living room but I'm not sure which color would look best. Can you recommend some paint shades?,` then click on **Send button**.
 
  ![Step 1.png](../../media/image70.png)
 
3. The **response** of the agents can be seen on the right side (See image pointer/box 1). You can also see the **called Agents** during the process on the right side and in the workflow (See image pointers/boxes 2 and 3).
 
> It might take few seconds to get response.
 
> The response provides suitable paint shade recommendations for the living room along with brief descriptions. The expected outcome is to suggest relevant and aesthetically pleasing colors that help the user make an informed decision.
 
  ![Step 3.png](../../media/image71.png)
 
4. Enter prompt  `Can you tell me Joe's customer loyalty tier and discount?`, then click on **Send button**.
 
  ![Step 4.png](../../media/image72.png)
 
5. The **response** of the agents can be seen on the right side (See image pointer/box 1). Note that we have received this response in JSON format.  You can also see the **called Agents** during the process on the right side and in  the workflow (See image pointers/boxes 2 and 3).
 
> It might take few seconds to get response.
 
> The response displays Joe’s loyalty details, including a personalized message and discount. The expected outcome is to identify Joe’s loyalty tier as Platinum and return the 32.40% discount.
 
  ![Step 5.png](../../media/image73.png)
 
6. Enter prompt  `Which products are at risk of stockout, and how can we optimize inventory to avoid shortages?`, then click on **Send button**.
 
  ![Step 6.png](../../media/image74.png)
 
7. The **response** of the agents can be seen on the right side (See image pointer/box 1).  You can also see the **called Agents** during the process on the right side and in  the workflow (See image pointers/boxes 2 and 3).
 
> It might take few seconds to get response.
 
> The response displays the inventory details for products across multiple store locations, including quantities and last restock dates. The expected outcome is to provide accurate stock availability information for the requested product.
 
  ![Step 7.png](../../media/image75.png)


8. Enter prompt  `Which products are driving high return volumes that are impacting available inventory levels, and how should inventory planning be adjusted to minimize these returns?`    
The **response** of the agents can be seen on the right side (See image pointer/box 1).  You can also see the **called Agents** during the process on the right side and in  the workflow (See image pointers/boxes 2 and 3).

> It might take few seconds to get response.

  ![Step 7.png](../../media/image100.png)


8. Click on **Traces**, click on any one of the **Conversation IDs**, to review the **agent** and **tool call**.  You can also review the **input**, **output**, and **metadata** for that conversation.
 
  ![Step 4.png](../../media/image79.png)

### What We Learned

- How to create and configure workflows for multi-agent orchestration using YAML.
- How to publish workflows as apps and validate agent interactions through previews.
- How to inspect execution paths and traces for debugging and monitoring agent performance.

### Next Exercise

In the next exercise, we will learn how to enforce guardrails and safety policies, and define evaluation metrics for assessing agent performance.
