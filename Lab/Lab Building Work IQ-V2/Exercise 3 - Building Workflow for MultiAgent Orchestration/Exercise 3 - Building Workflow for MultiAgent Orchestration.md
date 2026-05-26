# Exercise 3: Building Workflow for Multi-Agent Orchestration

## Summary

In this exercise, you'll bring together the agents you created in Exercise 2 - **Supervisor-Agent**, **Inventory-Agent**, **Work-IQ-Orchestrator-Agent**, **Hierarchy-Agent**, **Communication-Agent**, **SOP-Agent**, and **Summarizer-Agent** - and wire them into a single multi-agent workflow using the YAML workflow editor in Microsoft Foundry. You will then publish the workflow as a workflow app and validate the end-to-end **stockout risk** scenario.

## ✅ Outcome

- A blank workflow created in Microsoft Foundry
- The multi-agent orchestration defined via YAML
- The workflow saved and published as a workflow app
- Workflow ready to execute the end-to-end stockout risk scenario


### Task 3.1: Create the multi-agent orchestration workflow

1. On the Microsoft Foundry page, on the left side, click on **Workflows**.

    ![Step 1.png](../media/work-iq-media/<IMAGE_PLACEHOLDER_3_1_1>.png)

2. Click on **Create**, then click on **Blank workflow**.

    ![Step 2.png](../media/work-iq-media/<IMAGE_PLACEHOLDER_3_1_2>.png)

3. Once the workflow editor opens, click on **YAML** to switch to the YAML view.

    ![Step 3.png](../media/work-iq-media/<IMAGE_PLACEHOLDER_3_1_3>.png)

4. **Clear** any existing content in the YAML editor and paste the following **YAML script**:

    ```yaml
        kind: workflow
    trigger:
    kind: OnConversationStart
    id: trigger_wf
    actions:
        - kind: InvokeAzureAgent
        id: node-1778248476735
        agent:
            name: Supervisor-Agent
        conversationId: =System.ConversationId
        input:
            messages: =System.LastMessage
        output:
            autoSend: false
            messages: Local.Var3365
        - kind: ConditionGroup
        conditions:
            - condition: =Last(Local.Var3365).Text = "Sales-Associate-Agent"
            actions:
                - kind: InvokeAzureAgent
                id: action-1768237857121
                agent:
                    name: Sales-Associate-Agent
                input:
                    messages: =System.LastMessage
                output:
                    autoSend: false
                    messages: Local.Var7851
                conversationId: =System.ConversationId
            id: if-action-1768237712578-0
            - condition: =Last(Local.Var3365).Text = "Rewards-Campaign-Agent"
            actions:
                - kind: InvokeAzureAgent
                id: action-1768237897049
                agent:
                    name: Rewards-Campaign-Agent
                input:
                    messages: =System.LastMessage
                output:
                    autoSend: false
                    messages: Local.Var7897
                conversationId: =System.ConversationId
            id: if-action-1768237712578-0p9xo7ga
            - condition: =Last(Local.Var3365).Text = "Inventory-Agent"
            actions:
                - kind: InvokeAzureAgent
                id: action-1768237934785
                agent:
                    name: Inventory-Agent
                input:
                    messages: =System.LastMessage
                output:
                    autoSend: false
                    messages: Local.Var7934
                conversationId: =System.ConversationId
            id: if-action-1768237712578-ma22fceo
        id: action-1768237712578
        elseActions:
            - kind: InvokeAzureAgent
            id: node-1778248101343
            agent:
                name: Work-IQ-Orchestrator-Agent
            conversationId: =System.ConversationId
            input:
                messages: =System.LastMessage
            output:
                autoSend: false
                messages: Local.Var4471
            - kind: ConditionGroup
            id: action-1778248200000
            conditions:
                - condition: =Last(Local.Var4471).Text = "Hierarchy-Agent"
                id: if-action-1778248200000-0
                actions:
                    - kind: InvokeAzureAgent
                    id: node-1779703305903
                    agent:
                        name: Hierarchy-Agent
                    conversationId: =System.ConversationId
                    input:
                        messages: =System.LastMessage
                    output:
                        autoSend: false
                        messages: Local.Var9934
                    - kind: InvokeAzureAgent
                    id: action-1778248200100
                    agent:
                        name: Communication-Agent
                    conversationId: =System.ConversationId
                    input:
                        messages: =Local.Var9934
                    output:
                        autoSend: false
                        messages: Local.Var8201
                - condition: =Last(Local.Var4471).Text = "SOP-Agent"
                id: if-action-1778248200000-1
                actions:
                    - kind: InvokeAzureAgent
                    id: action-1778248200200
                    agent:
                        name: SOP-Agent
                    conversationId: =System.ConversationId
                    input:
                        messages: =System.LastMessage
                    output:
                        autoSend: false
                        messages: Local.Var8202
            elseActions:
                - kind: SendActivity
                activity: Local.Var4471
                id: node-1778749061886
        - kind: InvokeAzureAgent
        id: node-1779705250409
        agent:
            name: Summarizer-Agent
        conversationId: =System.ConversationId
        input:
            messages: =System.LastMessage
        output:
            autoSend: true
    id: ""
    name: Microsoft-IQ-Workflow
    description: ""

    ```

    ![Step 4.png](../media/work-iq-media/<IMAGE_PLACEHOLDER_3_1_4>.png)

    >**Note:** Read through the YAML carefully so you understand how the **Supervisor-Agent** routes the user query, how the **Work-IQ-Orchestrator-Agent** further routes Work IQ tool requests to the **Hierarchy-Agent**, **Communication-Agent**, or **SOP-Agent**, and how the **Summarizer-Agent** consolidates the final response.

5. Click on **Save**.

    ![Step 5.png](../media/work-iq-media/<IMAGE_PLACEHOLDER_3_1_5>.png)

6. Enter **FoundryIQ-Workflow** in the Workflow Name field and click on **Save**.

    >**Note:** If you get a **A workflow with this name already exists. Please choose a different name** error, change the workflow name by adding your username suffix (e.g. `FoundryIQ-Workflow-user001`).

    ![Step 6.png](../media/work-iq-media/<IMAGE_PLACEHOLDER_3_1_6>.png)

7. Review the **workflow** on the canvas, click on the **Publish** dropdown, then click on **Publish as workflow app**.

    >**Note:** You may see the workflow in a **horizontal layout** by default. If you want to change it to vertical, click on the **Vertical Layout** button.

    ![Step 7.png](../media/work-iq-media/<IMAGE_PLACEHOLDER_3_1_7>.png)

8. Select the **checkbox** to confirm, then click on **Publish**.

    ![Step 8.png](../media/work-iq-media/<IMAGE_PLACEHOLDER_3_1_8>.png)

    >**Note:** It might take a few seconds to publish the workflow in Foundry.

9. Once the workflow is **published successfully**, click on **Close**.

    ![Step 9.png](../media/work-iq-media/<IMAGE_PLACEHOLDER_3_1_9>.png)


### What We Learned

- How to create a **blank workflow** in Microsoft Foundry and switch to the **YAML editor**.
- How to define a **multi-agent orchestration** by wiring the Supervisor, Inventory, Work-IQ-Orchestrator, Hierarchy, Communication, SOP, and Summarizer agents together via YAML.
- How to **save** and **publish** the workflow as a workflow app.


### Next Step

In the next section, you will **validate** the published workflow by running the end-to-end stockout risk scenario - from identifying at-risk SKUs, assessing the operational impact of an unavailable team member, scheduling coverage, and capturing the follow-up actions in the SOP document.
