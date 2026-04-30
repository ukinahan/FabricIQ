# Exercise 5: ⚡ Create Operations Agent

In this section of the workshop, you will create an **Operations Agent** pointing to Eventhouse.

**April (CEO)** requires real-time visibility on sales order and customer insight along with product inventory analysis and performance.

To address this need, EVA enhances the data model with:
- Eventhouse for high-throughput event data storage  
- Streaming inventory updates  
- An Operations Agent to detect and monitor anomalies in real time  

> *“Don’t tell me about yesterday’s stock outs — tell me before they happen.”*

## ✅ Outcome
  
- Real-time monitoring enabled  
- KQL-powered queries available for live dashboards  
- Proactive operational intelligence for promotion performance
- RTI dashboard supports live decisions

## Task 5.1: Create Operations Agent (Fabric IQ)
1. Select Fabric Workspace and click **New Item**.
2. In the search box type **Opertion** keyword to get Operation Agent. Click **Operation Agent**.

    ![Choose OperationAgent](../../media/ChooseOperationAgent.png)

3. New popup window will apear. Provide Operation Agent name and select workspace in the Location section. Click **Create**.

    ![Choose OperationAgent](../../media/NewOperationAgent.png)

4. After create, Operation Agent will load its blank play area. 

    ![OA PlayArea](../../media/OperationAgentPayArea.png)

5. Opertion Agent has sections like **Business goal**, **Agent instructions**, **Knowledge**, **Action**. Right side we have **Agent playbook** area.

6. Provide **Business goal** for RTI.

    ```
   Enable proactive, AI-driven sales intelligence to:
    - Detect low-confidence and unreliable forecasts
    - Identify sudden demand spikes or drops
    - Ensure timely and accurate forecast availability
    - Support proactive inventory and supply planning
   ```
    ![BusinessGoal](../../media/BusinessGoal.png)

7. Provide **Agent instuction** which agent will follow all the instructions and take action.

    ```
    Objective:
    Monitor the forecasts table in Eventhouse to evaluate forecast accuracy, detect anomalies in demand        predictions, and track forecast confidence.
    Provide structured alerts with recommended actions.
 
    Knowledge Data Source:
    Database: Retail_EventHouse
    Table: forecasts
    Columns: fcst_id, fcst_units, fcst_amt, fcst_conf_pct, ts
 
    Monitoring Logic:
       IF fcst_conf_pct < 0.15 THEN
           Classify the Risk Level as "Critical" and Generate immediate alert and Indicate "Low Confidence Forecast"
       IF fcst_conf_pct < 0.70 THEN
           Classify the Risk Level as "High Risk" and Generate immediate alert and Indicate "Average Confidence Forecast"
       IF none of the above conditions met  THEN
            Classify the Risk Level as "Normal" and do not generate any alert 
       CONTINUE Monitoring
     Alert Requirements:
     For each Critical, High Risk, or High Opportunity event, send alert including:
        fcst_id
        fcst_units
        fcst_amt
        fcst_conf_pct
        Risk Level    
        Alert Message (e.g., forecase low confidence / Sales Spike / No Activity)

    ```
    ![AgentInstructions](../../media/AgentInstructions.png)

8. If instruction length is bigger then hold & drag bottom right corner to expand the window. So that, all instruction can be visible.

9. Add knowledge base in the **Knowledge** section. Click **Add data**.

    ![AddKnowledge](../../media/AddKnowledge.png)

10. Chose **Eventhouse** and click **Add** to add in the knowledge section

    ![EventHouseSelect](../../media/EventHouseSelect.png)

    After add we can see knowledge base.
    
    ![KQLDatabase](../../media/OA-KB-KQLDatabase.png)


## Task 5.2: Observe agent behavior in real-time

1. Creating **Custom Action** with clicking **Add action**

    ![ActionCreation](../../media/ActionCreation.png)

2. Now action creation popup will appear to include **action name** and **copy the below description** (It's mandatory and any short description you can provide). Also, user can pass parameter for explicit specification while taking action. Click **Create** to create custom action.

    ![CreatingAction](../../media/CreatingAction.png)
```
Inventory action is a custom action. While action required. Activator will trigger this action to send message/email to the authorized operation team.
```

4. Now, custom action will be created for operation agent.

    ![ActionCreated](../../media/ActionCreated.png)

5. Scroll to the right of the newly created Action and select **Connect** to configure.

6. In the Worskpace dropdown, select **workspacename**.

7. Select the **Activator** dropdown, then **Create a new item**.

8. In the New item name field, enter `Forecast_Activator`, and then select **Create Activator**

    ![OPAgent1.png](../../media/OPAgent1.png)

9. Select **Copy** to the right of the connection string, and paste it in safe place

10. Select **Open flow builder**.

     ![OPAgent2.png](../../media/OPAgent2.png)

     >[!Alert] If you see an error that the flow could not load, wait a few minutes and then attempt to reload the page.

11. On the box labeled When an activator rule is triggered, select **Invalid parameters**

    ![OPAgent3.png](../../media/OPAgent3.png)

12. Enter the connection string copied in previously

   ![OPAgent4.png](../../media/OPAgent4.png)

13. On the same flyout, select **Change Connection**.

    ![OPAgent5.png](../../media/OPAgent5.png)

14. On the Change connection flyout, select **Add new**, and then select **Sign in**.

    ![OPAgent6.png](../../media/OPAgent6.png)

    ![OPAgent7.png](../../media/OPAgent7.png)

15. Select your user account **Username**

    ![OPAgent8.png](../../media/OPAgent8.png)

16. Select the **+** plus sign under the existing box

	![OPAgent9.png](../../media/OPAgent9.png)

17. In the Add an action search bar enter `Teams`

18. Next to Microsoft Teams, select **See more** to display all available choices.

	![OPAgent10.png](../../media/OPAgent10.png)

19. Select **Post message in a chat or channel**.

	![OPAgent11.png](../../media/OPAgent11.png)

20. On the Create connection flyout, select **Sign in**.

    ![OPAgent12.png](../../media/OPAgent12.png)

21. Select you user account **Username**

    ![OPAgent13.png](../../media/OPAgent13.png)

22. On the Post message in a chat or channel flyout, select the following options:

    | Object | Value |
    | -------- | -------- |
    | Post as | **Flow bot** |
    | Post in | **Chat with Flow bot** |
    | Recipient | `Username` |
    | Message | `Hi Mark, as per your advice, we have increased the stock count for the product.` |

23. On the upper-right side of the bar's menu, select **Save**.

     ![OPAgent14.png](../../media/OPAgent14.png)

24. Return to the **Fabric tab in your browser**.

     ![OPAgent15.png](../../media/OPAgent15.png)

25. Select **Apply**

     ![OPAgent16.png](../../media/OPAgent16.png)

    >[!Note] If the apply button is not available to select, wait for the status to change to Connected.

26. Select **Generate playbook** to regenerate the playbook.

	![Generateplaybook.png](../../media/Generateplaybook.png)

    ![GeneratingPlaybook](../../media/GeneratingPlaybook.png)

27. Review the playbook, and then select **Save**.

     ![OPAgent17.png](../../media/OPAgent17.png)

28. Start the Operation Agent.

    ![OPAgent18.png](../../media/OPAgent18.png)

29. Open Microsoft Teams by creating a new tab in your Edge browser and type +++**https://teams.microsoft.com/v2/?skipauthstrap=1**+++ and press **Enter** on your laptop keyboard to navigate to the Microsoft Teams application.

30. Activate the **Fabric Operations Agent** by going to **Apps** in the Microsoft Teams left pane, searching for **“Fabric Operations Agent”**.

    ![Opagentadd1.png](../../media/Opagentadd1.png)

31. Click on **Add**.

    ![Opagentadd2.png](../../media/Opagentadd2.png)

32. Click on **Open** to launch the Fabric Operation Agent card in your Teams environment..

     ![Opagentadd3.png](../../media/Opagentadd3.png)


### Steps to Process Streaming Data and Validate Anomalies

1. Nagivate back to the Fabric workspace **workspace**. and Open KQL database **Retail_Eventhouse** .

    ![OPAgent19.png](../../media/OPAgent19.png)

2. Select your database **Retail_Eventhous** and click on **KQL Queryset**. 

    ![OPAgent20.png](../../media/OPAgent20.png)

   > **Note:** If any pop-up window appears, please close it.

    ![OPAgent21.png](../../media/OPAgent21.png)

3. **Remove** any pre-existing queries from the editor.

    ![OPAgent22.png](../../media/OPAgent22.png)

### Ingest Data into Forecast Table

1. **Copy** the below code and **run** the following KQL command to ingest data into the **forecasts** table:

   ![OPAgent23.png](../../media/OPAgent23.png)

     ```kql
     .ingest inline into table forecasts <|
     "FCST000627", 60, 75.25, 0.10, datetime(2025-12-30T10:50:00)
     "FCST000626", 55, 66.5, 0.00, datetime(2026-01-30T10:50:00)
     
     ```

2. In the same **KQL Queryset **editor, **copy** the below code and select only below code and **run** the query to validate the data:
    ```
    forecasts
    | where ingestion_time() > ago(5m)
    
    ```
    ![OPAgent24.png](../../media/OPAgent24.png)

3. Navigate back to your **Microsoft Teams** tab.

4. **Open** the chats **Fabric Operation Agent**, you should see **alert messages** displaying forecast results, including **low confidence anomaly alerts** generated by the **Operation Agent**.

5. Click on **Yes** to proceed with the recommended action.

     ![OPAgent25.png](../../media/OPAgent25.png)

6. The inventory action was **successfully** initiated using the provided parameters.

     ![OPAgent26.png](../../media/OPAgent26.png)

We successfully ingested streaming **forecast** data into Eventhouse and verified that the data was being processed in real time. The **Operation Agent** continuously monitored this **streaming** data and **automatically** detected anomalies, including the test record with low confidence that was intentionally introduced for validation.  As part of this process, the agent generated real-time alerts directly in **Microsoft Teams**, enabling immediate visibility into issues without **manual monitoring**.
The solution also demonstrated how the **Operation Agent** provides recommended actions, such as triggering an inventory operation, allowing users to respond quickly and take corrective steps.  Overall, this end-to-end workflow—from streaming data ingestion to **anomaly** **detection**, **alerting**, and **action** execution—shows how Operation Agents enable real-time intelligence and automated decision-making within a business scenario.

### **Summary** 


This lab demonstrates how **Microsoft Fabric IQ acts as an end-to-end intelligence layer**, transforming fragmented enterprise data into **trusted, business-aware insights** using a unified platform.

Using the **Zava Retail scenario**, the lab highlights how organizations move from **siloed systems and inconsistent reporting** to a **centralized, governed intelligence foundation**. Zava faces common challenges such as disconnected data across systems, slow decision-making, and lack of consistent business metrics.

To address these issues, Fabric integrates:

- **Lakehouse** (batch data)
- **Eventhouse** (real-time data)
- **Ontology** (business model)

These components are unified within **OneLake**, enabling centralized data storage, governance, and analytics.

At the core of this transformation is **Fabric IQ**, which introduces a **shared business language** by modeling data into:

- Entities (e.g., Store, Product, Inventory)
- Relationships
- Real-time operational signals

This shifts analytics from technical structures (tables and SQL) to **meaningful business context**, understandable by both humans and AI.

The lab also showcases:

- **Real-Time Intelligence (RTI)**  
- **Operations Monitoring Agents**

These capabilities track live events, detect anomalies (such as inventory shortages), and enable **proactive decision-making**.

In the final stage, **Fabric Data Agents** connect to the ontology, allowing users to:

- Ask **natural language questions**
- Receive **accurate, explainable insights**

These insights are fully grounded in the business model.

## Key Outcome

The lab demonstrates how organizations evolve from:

**Raw Data → Unified Intelligence → Actionable Insights**

This enables **consistent, trusted decision-making** across all personas—from data engineers and analysts to executive leadership.

 
