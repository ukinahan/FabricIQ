## Configure Work IQ Powered Scheduling Agent

## Summary

This demo showcases the development of a scheduling agent powered by Work IQ calendar tool integration. It covers creating agent persona, defining system instructions, and enabling calendar-based tool calling. The agent identifies stock out risks and schedules a meeting with the store manager to address them.

### Task 2.1: Create agent persona and system instructions

1. On the Microsoft Foundry page, on the left side, click on **Agents**.

    ![Select step 1](../../media/image32.png)

2. Click on **Create agent**. 

    ![Select step 2](../../media/image33.png)

3. Enter **Supervisor-Agent** as Agent name, then click on **Create**.

    ![Select step 3](../../media/image34.png)

4. Once the agent is created, you will be redirected to the agent playground page. From the Model dropdown, select **gpt-4o**  and paste the following instructions in the **Instructions** section

```
You are the Supervisor Agent responsible for routing user queries to the appropriate specialized agent. Analyze the user’s request and determine which agent should handle it. Based on the intent of the query, call the relevant agent listed below.

Agent Routing Rules
1. Inventory-Agent
•	Call this agent when the user asks about:
      o	Product availability
      o	Inventory levels
      o	Stock status
      o	Product location in the warehouse or store
      o	Whether a product is in stock or out of stock
2. Scheduling-Agent
Use for questions about:
o     Anything related to calendar, events, meetings that have to be scheduled on calendar
o	Creating, updating, cancelling events on calendar
When question is: What actions were taken after the Inventory Optimization Review call with Ashley, and what is the current status?

Decision Rule
•	Carefully analyze the intent of the user query and route the request to only one most relevant agent.

Output Format
Return only the agent name no extra space or new line simple string. We want for example:
Sales-Associate-Agent
```

  ![Step 4.png](../../media/image35.png)

5. Click on **Save**, then click on the back arrow (**⬅**) to create additional Agents.

  ![Step 5.png](../../media/image36.png)

6. Click on **Create agent**.

![Step 14.png](../../media/image37.png)

7. Paste **Inventory-Agent** as Agent name and then click on **Create**.

![Step 15 Image](../../media/image45.png)

8. Select **gpt-4o** from the drop down and paste below following instructions in the **Instructions** section.

```
You are Inventory check agent,
•	Your task is to check the inventory status.
•	When a user asks to check the inventory for a product, send the product name to the Fabric Data Agent tool.
•	Return the response including inventory levels, inventory status, and location.
Content Handling Guidelines
•	Do not generate summaries or remove any data from the response.
•	The response must come only from the Fabric Data Agent tool output.
```

  ![Step 16 Image](../../media/image46.png)

9. Click on **Save** and then click on the back arrow (**⬅**) to return.

  ![Step 17.png](../../media/image47.png)

10. Click on **Create agent**. 

    ![Select step 2](../media/image37.png)

11. Enter **Scheduling-Agent** as Agent name, then click on **Create**.

    ![Select step 3](../media/image1.png)

12. Once the agent is created, you will be redirected to the agent playground page. From the Model dropdown, select **gpt-4o**  and paste the following instructions in the **Instructions** section

```
Primary Email Context

Always use from as: <Keep your ODL user id(email id) here>

### **Time Grounding Rules**

Always use the code interpreter tool to resolve relative time references such as:

* “today”
* “now”
* “in 30 minutes”
* “tomorrow morning”

**Important Guidelines:**

* The current year is **2026**
* Resolve the time **only once**
* Store it as a **timezone-aware datetime**
* Round to the nearest standard slot (e.g., **4:00 PM, 4:30 PM**)
* Do **not** use irregular times (e.g., 4:12, 4:18, 4:47)
* Do **not** reconvert or adjust the time again
* The exact time shown in the response must be the **same time used for calendar event creation**

---

### **Calendar Rules**

Use the **Outlook tool** for all calendar-related operations.

**Strict Rules:**

* Use the **same resolved time value** for:

  * The response shown to the user
  * The calendar event creation
* Do **not** apply additional time conversions during event creation

**For Time Block / Focus Block Creation:**

* Mark the event status as **Busy**

**Validation Before Creating Event:**

* Start time
* End time
* Date
* Status (**Busy**)

If any mismatch is found, **recalculate before creating the event**.

---

### **Key Contacts**

Ashley → <Keep your personal email id to trigger outlook event>

```

>**Note:** Read the instructions carefully. Set the “From” field using your ODL user ID, and for Ashley, provide your own Outlook ID to receive the calendar event.
    

 ![Step 4.png](../media/image3.png)

13. Click on **Save**.

 ![Step 5.png](../media/image2.png)


### Task 2.2: Implement agent Tool Calling capabilities

1. Click on **Inventory-Agent**.

  ![Step 1.png](../../media/image57.png)

2. Under the Tools dropdown,Click on **Add**, then click on **Browse all tools**.

**Note:** By default, Web Search is added. Click on the three dots and remove it before proceeding.

  ![Step 2.png](../../media/image58.png)

3. Click on **Fabric Data Agent**, then click on **Add tool**.

  ![Step 3.png](../../media/image59.png)

4. Navigate to **Microsoft Fabric**, click on **Workspace**

  ![Step 4.png](../../media/image26.png)

5. Click on **InventoryCheckDataAgent**

  ![Step 5.png](../../media/image56.png)

6. Copy the **Workspace ID** and the **Artifact ID** from URL

   > You can find the Workspace ID in the URL. It is the unique string between two "/" characters after /groups/.
    
    >You can find the Artifact ID in the URL, it is the unique string inside two / characters after /aiskill/ in your browser window.

  ![Step 6.png](../../media/image55.png)

7. Navigate back to Microsoft Foundry, paste **fabriciq_dataagent** as Name, paste the previously copied **Workspace ID** and the **Artifact ID**, then click on **Create**

  ![Step 7.png](../../media/image60.png)

8. Review the connected **Foundry Data Agent** tool, click on **Save** and click on **⬅**.

  ![Step 8.png](../../media/image61.png)


### Task 2.3: Implement Work IQ Calender Tool Calling capabilities

1. Under the Tools dropdown, click on **Add**, then click on **Browse all tools**.

**Note:** By default, Web Search is added. Click on the three dots and remove it before proceeding.

  ![Step 2.png](../media/image58.png)

2. Click on **Catalog**, search **Work IQ Calender** in search bar and then click on **Work IQ Calender**

  ![Step 3.png](../media/image4.png)

3. Click on **Create**.

  ![Step 4.png](../media/image5.png)

4. Review details and click on **Connect**

  ![Step 5.png](../media/image6.png)

5. Review the connected **Work IQ Calender** tool, click on **Save** and click on **⬅**.
  ![Step 6.png](../media/image7.png) 


### Task 2.4: Configure multi-agent orchestrator and specialist agents

1. Click on **Workflows**.

  ![Step 1.png](../media/image62.png)

2. Click on **Create** and then click on **Blank workflow**.

  ![Step 2.png](../media/image63.png)

3. Click on **YAML**.

  ![Step 3.png](../media/image64.png)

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
        - condition: =Last(Local.Var5755).Text = "Scheduling-Agent"
          actions:
            - kind: InvokeAzureAgent
              id: node-1776355933635
              agent:
                name: Scheduling-Agent
              conversationId: =System.ConversationId
              input:
                messages: =System.LastMessage
              output:
                autoSend: true
          id: if-action-1768237712578-8k37af9z
      id: action-1768237712578
      elseActions:
        - kind: SendActivity
          activity: " "
          id: action-1768238054760
id: ""
name: FoundryIQ-Workflow
description: ""
```
  ![Step 4.png](../media/image65.png)

5. Enter **FoundryIQ-Workflow** in the Workflow Name field and click on **Save** button.

**Note:** if you get **A workflow with this name already exists. Please choose a different name** error, change the workflow name.

![Step 5.png](../media/image66.png)

6. Review the **workflow**, click on **Publish** dropdown, then click on **Publish as workflow app**.

**Note:** You may see the workflow in a **horizontal layout** by default. If you want to change it to vertical, click on the Vertical Layout button.

![Step 6.png](../media/image67.png)

7. Select the **checkbox**, then click on **Publish**.

![Step 7.png](../media/image68.png)

> It might take few seconds to publish workflow in Foundry.

8. The workflow published successfully. Click on **Close**.

![Step 8.png](../media/image99.png)


### Task 1.4 Validate the workflow for identifies stock out risks and schedules a meeting with the store manager

**Note:** This section demonstrates how individual agents are invoked and how they operate.
Note: Before validating the workflow, test the individual agents and approve the tools. Tool approval cannot be completed within the workflow preview and may result in errors. Also, this feature is currently in preview.

1. Click on **Preview**.

![Step 1.png](../media/image69.png)

2. Enter prompt `Which products are at risk of stockout, and how can we optimize inventory to avoid shortages?` then click on **Send button**.

  ![Step 1.png](../media/image8.png)

3. The **response** of the agents can be seen on the right side (See image pointer/box 1). You can also see the **called Agents** during the process on the right side and in the workflow (See image pointers/boxes 2 and 3).

> It might take few seconds to get response.

> The response identifies products that are at risk of stockout by analyzing stock levels, demand patterns, and supply constraints. It also provides actionable inventory optimization recommendations.

  ![Step 3.png](../media/image9.png)

4. Enter prompt  `Schedule a 1-hour focus block 30 minutes from now with Ashley to review and approve inventory optimization recommendations. Title it "Time Block: Inventory Optimization Review & Approval." Include details such as stock transfer from nearby stores and expedited supplier replenishment in the description. Set the location as Inventory Operations Hub and mark the event as Busy.`, then click on **Send button**.

  ![Step 4.png](../media/image10.png)

5. The **response** of the agents can be seen on the right side (See image pointer/box 1). Note that we have received this response in JSON format.  You can also see the **called Agents** during the process on the right side and in  the workflow (See image pointers/boxes 2 and 3).

> It might take few seconds to get response.

> The response schedules a 1-hour focus block starting 30 minutes from the current time with Ashley, using a properly rounded time slot. It includes a clear title, relevant description covering stock transfer and supplier replenishment actions, and sets the location as Inventory Operations Hub. The event is marked as Busy.

  ![Step 4.png](../media/image11.png)

6. Navigate to **Microsoft Outlook** and review the scheduled event.

![Step 4.png](../media/image12.png)


### What We Learned

- How to create and configure a Scheduling Agent with clear persona and system instructions for accurate time and calendar handling.
- How to integrate the Work IQ Calendar tool to enable real-time event creation through agent actions.
- How to incorporate the Scheduling Agent into a multi-agent workflow using YAML-based orchestration.
- How to validate end-to-end scenarios, from identifying stockout risks to automatically scheduling meetings.


###  Next Exercise

In the next exercise, we will start using the installed Microsoft Work IQ plugins to interact with the calendar, execute prompts, and explore how the agent retrieves and responds with upcoming meeting details using tool-calling capabilities.