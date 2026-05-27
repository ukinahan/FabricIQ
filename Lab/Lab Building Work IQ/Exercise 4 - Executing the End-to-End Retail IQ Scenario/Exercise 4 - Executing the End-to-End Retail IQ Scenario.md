# Exercise 4: Executing the End-to-End Retail IQ Scenario

## Summary

In this exercise, you'll **validate** the multi-agent workflow you published in Exercise 3 by running the end-to-end **Retail** scenario through the workflow's built-in **Preview** chat. You will issue a sequence of business queries and confirm that the **Summarizer-Agent** returns the expected consolidated responses, while the underlying agents (Supervisor, Work-IQ-Orchestrator, Hierarchy, Communication, SOP, etc.) work behind the scenes.

## ✅ Outcome

- The published **Microsoft-IQ-Workflow** opened in the workflow editor
- The **Preview** chat opened alongside the workflow canvas
- Four end-to-end queries executed against the workflow
- The **Summarizer-Agent** responses validated against the expected output
- Side effects validated in **Outlook** (email notification) and **Teams Calendar** (calendar block)
- A **Standard Operating Procedure (SOP)** document generated in **OneDrive**


### Task 4.1: Open the published workflow in Preview

1. On the Microsoft Foundry page, on the left side, click on **Workflows**, then click on the **Microsoft-IQ-Workflow** you published in Exercise 3.

    ![Step 1.png](../media/work-iq-media/<IMAGE_PLACEHOLDER_4_1_1>.png)

2. On the top-right corner of the workflow section, click on **Preview**.

    ![Step 2.png](../media/work-iq-media/<IMAGE_PLACEHOLDER_4_1_2>.png)

3. A **chat panel** will open on the right side of the workflow section. You will use this chat panel to provide the queries in the next task.

    ![Step 3.png](../media/work-iq-media/<IMAGE_PLACEHOLDER_4_1_3>.png)


### Task 4.2: Execute the end-to-end stockout risk scenario

> **Note:** For each query below, you should consider the **Summarizer-Agent** response as the final output. The intermediate agent node outputs (Supervisor, Work-IQ-Orchestrator, Hierarchy, Communication, SOP) are part of the routing and processing flow and are not the final response shown to the user.

1. In the **Preview** chat, enter the following query and press **Enter**:

    ```text
    What are my priorities for today?
    ```

    **Expected Answer:**

    **Summarizer-Agent**

    > Robin is out on sick leave today, and Ryan is currently offline but not marked as out of office. You may need to adjust responsibilities or check in to ensure tasks are covered.
    >
    > Would you like to know what is the impact of Robin on leave?

    ![Step 1.png](../media/work-iq-media/<IMAGE_PLACEHOLDER_4_2_1>.png)

2. In the **Preview** chat, enter the following query and press **Enter**:

    ```text
    What is the impact of Robin on leave?
    ```

    **Expected Answer:**

    **Summarizer-Agent**

    > Robin is responsible for 655 orders, with $14,440.08 worth of orders currently open, in progress, or unfulfilled. There are no pending shipments tied to Robin at the moment, which minimizes immediate bottlenecks. The revenue impact lies primarily in ensuring the open orders are managed and fulfilled promptly during their absence.
    >
    > Want me to notify the team about the $14,440.08 at-risk orders?

    ![Step 2.png](../media/work-iq-media/<IMAGE_PLACEHOLDER_4_2_2>.png)

3. In the **Preview** chat, enter the following query and press **Enter**:

    ```text
    Block Ryan calendar for the entire day to handle Robin's work and send him an email notification.
    ```

    **Expected Answer:**

    **Summarizer-Agent**

    > Ryan's calendar has already been blocked for the day to manage Robin's work, and the email notification has been sent to inform him. Let me know if you'd like me to check anything further!

    ![Step 3.png](../media/work-iq-media/<IMAGE_PLACEHOLDER_4_2_3>.png)

4. Validate the side effects of the previous step:

    a. Open your **Outlook** mail and verify that an **email notification** was sent to **Ryan** regarding covering Robin's work.

    ![Step 4a.png](../media/work-iq-media/<IMAGE_PLACEHOLDER_4_2_4a>.png)

    b. Open your **Teams Calendar** and verify that an **event has been created for the entire day** with **Ashley and Ryan** as attendees, regarding the calendar block to handle Robin's work.

    ![Step 4b.png](../media/work-iq-media/<IMAGE_PLACEHOLDER_4_2_4b>.png)

5. Back in the **Preview** chat, enter the following query and press **Enter**:

    ```text
    Please create an Standard Operation Procedure SOP for it.
    ```

    **Expected Answer:**

    **Summarizer-Agent**

    > The Standard Operating Procedure (SOP) has already been created in the document titled "Standard Operating Procedure(26-05-2026).docx." You can access it here (Let me know if further modifications are required.

    ![Step 5.png](../media/work-iq-media/<IMAGE_PLACEHOLDER_4_2_5>.png)

6. Click on the **link** provided in the Summarizer-Agent response to open the generated **Standard Operating Procedure** Word document. Review the SOP contents and verify that the document has been saved to your personal **OneDrive**.

    ![Step 6.png](../media/work-iq-media/<IMAGE_PLACEHOLDER_4_2_6>.png)


### What We Learned

- How to open a published workflow and launch the **Preview** chat panel in Microsoft Foundry.
- How to run an **end-to-end stockout risk scenario** through the multi-agent workflow using natural-language queries.
- How the **Summarizer-Agent** consolidates intermediate agent outputs into a single, user-facing response.
- How to validate the workflow's real-world side effects across **Outlook** (email notification), **Teams Calendar** (calendar block), and **OneDrive** (generated SOP document).


### Conclusion

You have successfully built and executed an end-to-end multi-agent workflow that combines **Microsoft Fabric** data, **Foundry IQ** knowledge, and Microsoft 365 actions (Outlook, Teams, OneDrive) via **Work IQ** to detect a stockout risk, assess operational impact, schedule coverage, notify stakeholders, and capture the procedure as a reusable SOP - all orchestrated through a single conversational interface.
 