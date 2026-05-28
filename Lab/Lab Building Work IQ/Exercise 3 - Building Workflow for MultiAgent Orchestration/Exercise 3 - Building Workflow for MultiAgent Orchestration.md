# Exercise 3: Building Workflow for MultiAgent Orchestration

## Summary

In this exercise, you'll bring together the agents you created in Exercise 2 - **Supervisor-Agent**, **Inventory-Agent**, **Work-IQ-Orchestrator-Agent**, **Hierarchy-Agent**, **Communication-Agent**, **SOP-Agent**, and **Summarizer-Agent** - and wire them into a single multi-agent workflow using the YAML workflow editor in Microsoft Foundry. You will then publish the workflow as a workflow app and validate the end-to-end **Retail** scenario.

## ✅ Outcome

- A blank workflow created in Microsoft Foundry
- The multi-agent orchestration defined via YAML
- The workflow saved and published as a workflow app
- Workflow ready to execute the end-to-end Retail scenario


### Task 3.1: Create the multi-agent orchestration workflow

1. On the Microsoft Foundry page, on the left panel, click on the **Agents** section, and then click on **Workflows**.

    ![Step 1.png](../../media/image109.png)

2. Click on **Create**, then click on **Blank workflow**.

    ![Step 2.png](../../media/image110.png)

3. Once the workflow editor opens, click on **YAML** to switch to the YAML view.

    ![Step 3.png](../../media/image113.png)

4. In the YAML editor canvas, you will see some pre-written YAML code. **Clear** all of the existing content from the editor.

    ![Step 4.png](../../media/image111.png)

5. Paste the following **YAML script** into the YAML editor.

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

    ![Step 5.png](../../media/image112.png)

    >**Note:** Read through the YAML carefully so you understand how the **Supervisor-Agent** routes the user query, how the **Work-IQ-Orchestrator-Agent** further routes Work IQ tool requests to the **Hierarchy-Agent**, **Communication-Agent**, or **SOP-Agent**, and how the **Summarizer-Agent** consolidates the final response.

6. Enter the workflow name as **Microsoft-IQ-Workflow** and click on **Save**.

    >**Note:** If you get a **A workflow with this name already exists. Please choose a different name** error, change the workflow name by adding your username suffix (e.g. `Microsoft-IQ-Workflow-user001`).

    ![Step 6.png](../../media/image114.png)

7. Inside **Microsoft-IQ-Workflow**, click on the **Visualizer**. You will be directed to the visualization area.

    ![Step 7.png](../../media/image115.png)


### Task 3.2: Simulate Robin's sick leave in Microsoft 365

> **Note:** These steps prepare the environment so the workflow in Exercise 4 can detect Robin's absence through email, Teams, and calendar signals.

1. Open **Microsoft Edge**, click on the **profile** section on the top-left, then click on **Set up a new profile**, and choose **Work or school**. **Sign in with Robin's account**.

    ![Step 1.png](../../media/image132.png)

2. A separate window will open. Click on **Sign in to sync data**.

    ![Step 1b.png](../../media/image133.png)

3. A sign-in pop-up will appear. Enter **Robin's email** and click **Next**, then enter the **password** and click **Next**.

    ![Step 1c.png](../../media/image134.png)


4. Open a **new tab**, enter **`teams.microsoft.com`** in the address bar, and press **Enter** to open **Microsoft Teams**. On the **top-right** corner, click on your **profile picture**, and then click on **Set status message**.

    ![Step 2.png](../../media/image136.png)

5. At the bottom of the status message panel, click on **Schedule out of office**.

    ![Step 3.png](../../media/image137.png)

6. Toggle on **Turn on automatic replies**, then paste the following message into the auto-reply text box and click **Save**:

    ```text
    I am on sick leave for the next 2 days
    ```

    ![Step 4.png](../../media/image138.png)

7. Back on the **top-right** corner, click on your **profile picture** again, click on the **Available** status, and then choose **Appear Offline**.

    ![Step 5.png](../../media/image139.png)

8. Validate that the **pink OOF symbol** is displayed on your profile picture in the **top-right** corner, confirming the out-of-office status is active. Then, click on **Chat** in the left-side navigation.

    ![Step 5b.png](../../media/image140.png)


9. In Teams, on the **Chat** panel, search for **Ashley**.

    ![Step 6.png](../../media/image141.png)

10. Paste the following message and press **Enter**:

    ```text
    Hi Ashley, I am on sick leave for the next 2 days.
    ```

    ![Step 6b.png](../../media/image142.png)

11. Open a **new tab**, enter **`outlook.office.com`** in the address bar, and press **Enter**. Once Outlook opens, click on **New mail**.

    ![Step 7.png](../../media/image143.png)

12. Compose the email with the following details, then click **Send**:

    - **To:** Ashley's email address
    - **Subject:**

        ```text
        Sick Leave for 2 Days
        ```

    - **Body:**

        ```text
        Hi Ashley,
        I am on a sick leave for the next 2 days due to health reasons.

        Thanks for your understanding.
        Best Regards,
        Robin
        ```

    ![Step 7b.png](../../media/image144.png)

13. Once the Teams status, chat message, and email have been sent, **return to the Microsoft Foundry environment** to continue with Exercise 4.


### What We Learned

- How to create a **blank workflow** in Microsoft Foundry and switch to the **YAML editor**.
- How to define a **multi-agent orchestration** by wiring the Supervisor, Inventory, Work-IQ-Orchestrator, Hierarchy, Communication, SOP, and Summarizer agents together via YAML.
- How to **save** the workflow as a workflow app.


### Next Step

In the next section, you will **validate** the workflow by running the end-to-end Retail scenario - from identifying at-risk SKUs, assessing the operational impact of an unavailable team member, scheduling coverage, and capturing the follow-up actions in the SOP document.
 