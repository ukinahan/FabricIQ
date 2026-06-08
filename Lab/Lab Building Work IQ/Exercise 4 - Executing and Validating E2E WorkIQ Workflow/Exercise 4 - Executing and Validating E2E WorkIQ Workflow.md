# Exercise 4: Executing and Validating E2E WorkIQ Workflow

## Summary

In this exercise, you will validate the multi-agent workflow created in the previous exercises by running the end-to-end operational scenario through the workflow’s Preview chat. You will issue a sequence of business requests and observe how Work IQ coordinates multiple agents behind the scenes to generate consolidated responses, execute operational actions, and maintain workflow governance.

At Zava Retail, Ashley continues managing the workforce disruption caused by Robin’s unexpected absence. Instead of manually coordinating schedules, notifications, approvals, and operational follow-ups across multiple systems, Ashley now interacts with Work IQ through a single conversational experience.
Throughout the workflow, Work IQ helps Ashley:
- Understand operational priorities for the day
- Assess the business impact of Robin’s absence
- Reassign operational responsibilities to Ryan
- Coordinate calendar updates and notifications across Microsoft 365
- Generate a reusable Standard Operating Procedure (SOP) for future disruptions

As the workflow executes, the Supervisor-Agent, Work-IQ-Orchestrator-Agent, Inventory-Agent, Communication-Agent, Hierarchy-Agent, Summarizer-Agent, and SOP-Agent collaborate behind the scenes to coordinate the end-to-end operational response.

## ✅ Outcome

- Published Microsoft-IQ workflow validated successfully
- End-to-end operational workflow executed through Preview chat
- Multi-agent responses consolidated through the Summarizer-Agent
- Calendar updates and email notifications validated successfully
- SOP document generated and stored in OneDrive
- Workforce disruption workflow executed successfully across Microsoft 365


### Task 4.1: Open the published workflow in Preview

1. On the top-right corner of the workflow section, click on **Preview**. A **chat panel** will open on the right side with a **Message the agent...** input box at the bottom, which you will use to provide the queries in the next task.

    ![Step 1.png](../../media/image116.png)


### Task 4.2: Execute the end-to-end workflow

> **Note:** For each query below, you should consider the **Summarizer-Agent** response as the final output. The intermediate agent node outputs (Supervisor, Work-IQ-Orchestrator, Hierarchy, Communication, SOP) are part of the routing and processing flow and are not the final response shown to the user.

1. In the **Preview** chat, enter the following query and press **Enter**:

    ```text
    What are my priorities for today?
    ```

    ![Step 1.png](../../media/image117.png)

2. As the workflow runs, it will prompt you for **approval** to invoke the underlying tools. Click on **Approve**, and then select **Always approve this tool**.

    ![Step 2.png](../../media/image118.png)

    > **Note:** Whenever the agent asks for approval for any subsequent actions, always **Approve** them to allow the workflow to proceed.

3. Once the intermediate agents complete the execution, the **Summarizer-Agent**'s consolidated response will appear in the chat panel.

    ![Step 3.png](../../media/image119.png)

    > **Alert!** If the workflow gets stuck and you do not receive a response, ask the same query again in the **Preview** chat.

    > **Note:** Behind the scenes, the **Supervisor-Agent** routes the request to the **Work-IQ-Orchestrator-Agent**, which delegates to the **Hierarchy-Agent** (uses the **Work IQ Users** tool to identify the current user and their direct reports) and then to the **Communication-Agent** (uses **Work IQ Mail**, **Teams**, and **Calendar** to detect absence notifications and review the day's schedule), before the **Summarizer-Agent** consolidates the findings into the final user-facing response.

4. In the **Preview** chat, enter the following query and press **Enter**:

    ```text
    What is the impact of Robin on leave?
    ```

    ![Step 4.png](../../media/image120.png)

    > **Note:** Whenever the agent asks for approval for any subsequent actions, always **Approve** them to allow the workflow to proceed.

5. Once the intermediate agents complete the execution, the **Summarizer-Agent**'s consolidated response will appear in the chat panel.

    ![Step 5.png](../../media/image121.png)

    > **Alert!** If the workflow gets stuck and you do not receive a response, ask the same query again in the **Preview** chat.

    > **Note:** Behind the scenes, the **Supervisor-Agent** routes the request to the **Inventory-Agent**, which uses the **Fabric Data Agent** to query the orders assigned to the absent team member and calculate the financial risk across open, in-progress, and unfulfilled statuses, before the **Summarizer-Agent** consolidates the impact analysis and recommends task reassignment in the final user-facing response.

6. In the **Preview** chat, enter the following query and press **Enter**:

    ```text
    Proceed with creating an event with Ryan calendar for the entire day to handle Robin's work and send him an email notification now.
    ```

    ![Step 6.png](../../media/image122.png)

    > **Note:** Whenever the agent asks for approval for any subsequent actions, always **Approve** them to allow the workflow to proceed.

7. Once the intermediate agents complete the execution, the **Summarizer-Agent**'s consolidated response will appear in the chat panel.

    ![Step 7.png](../../media/image123.png)

    > **Alert!** If the workflow gets stuck and you do not receive a response, ask the same query again in the **Preview** chat.

    > **Note:** Behind the scenes, the **Supervisor-Agent** routes the request to the **Work-IQ-Orchestrator-Agent**, which delegates to the **Hierarchy-Agent** (uses the **Work IQ Users** tool to confirm the target team member's reporting relationship) and then to the **Communication-Agent** (uses **Work IQ Calendar** to review the schedule, prepare the day-long calendar block, and stage the email notification), before the **Summarizer-Agent** consolidates the confirmation in the final user-facing response.

8. Validate the side effects of the previous step:

    a. Open **Outlook** in your browser and click on **Sent Items**. At the top of the list, you will see the email sent to **Ryan** regarding covering Robin's work — click on it to open and review the message.

    ![Step 8a.png](../../media/image125.png)

    b. Open **Teams** and click on **Calendar**. You will be able to see that **Ryan's** calendar has been blocked.

    ![Step 8b.png](../../media/image124.png)

9. Back in the **Preview** chat, enter the following query and press **Enter**:

    ```text
    Create a Standard Operating Procedure SOP. If more than 20 orders are impacted, approval is required; if 20 or fewer orders are impacted, the orders can be auto assigned.
    ```
    ![Step 8b.png](../../media/image128.png)

    > **Note:** Whenever the agent asks for approval for any subsequent actions, always **Approve** them to allow the workflow to proceed.

10. Once the intermediate agents complete the execution, the **Summarizer-Agent**'s consolidated response will appear in the chat panel.

    ![Step 10.png](../../media/image129.png)

    > **Alert!** If the workflow gets stuck and you do not receive a response, ask the same query again in the **Preview** chat.

    > **Note:** Behind the scenes, the **Supervisor-Agent** routes the request to the **Work-IQ-Orchestrator-Agent**, which delegates to the **SOP-Agent** (uses **Work IQ Word** and **Work IQ OneDrive** to create a new Standard Operating Procedure document capturing the threshold-based approval rules, policy overview, workflow criteria, and implementation details, then saves it to OneDrive and generates a shareable link), before the **Summarizer-Agent** consolidates the confirmation with the document link in the final user-facing response.

11. Click on the **link** provided in the Summarizer-Agent response to open the generated **Standard Operating Procedure** Word document. 

    ![Step 11.png](../../media/image165.png)

12.  Review the SOP contents and verify that the document has been saved to your personal **OneDrive**.
    ![Step 11.png](../../media/image130.png)


### What We Learned

- How to validate an end-to-end multi-agent workflow using Preview chat
- How Work IQ coordinates multiple specialized agents through a single conversational workflow
- How operational actions are executed across Outlook, Teams Calendar, and OneDrive
- How the Summarizer-Agent consolidates multiple agent responses into a unified user experience
- How intelligent operational workflows help reduce manual coordination effort during workforce disruptions
- How approval-driven workflows maintain governance and operational transparency


### Conclusion

You have successfully built and executed an end-to-end operational workflow that combines intelligent agents, operational reasoning, Microsoft 365 actions, and approval-driven execution through a single conversational experience. Work IQ enabled Ashley to assess operational impact, coordinate workforce coverage, notify stakeholders, and document operational policies while maintaining governance and transparency across the workflow.
 