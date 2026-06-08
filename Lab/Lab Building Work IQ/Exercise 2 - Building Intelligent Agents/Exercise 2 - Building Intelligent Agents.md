# Exercise 2: Building Intelligent Agents

## Summary

In this exercise, you will get a hands-on experience of how Work IQ can transform the experience of store employees at Zava, a fictitious retail company. You will define Work IQ action logic, integrate it with agents to generate recommendations, and enable human-in-the-loop approval workflows. Work IQ is an important part of Microsoft IQ, along with Foundry IQ and Fabric IQ. Work IQ uses predefined instructions and contextual information (as well as the other IQs such as Foundry and Fabric) to evaluate situations, recommend actions, and determine whether actions should be completed automatically or require manager approval. It is key to note that all three IQs work seamlessly with each other as one offering of Microsoft IQ to help customers achieve their business goals.


## Outcome
- Agent personas created with clearly defined responsibilities
- System instructions configured for role-specific behaviour
- Agent responsibilities aligned to workflow requirements
- Foundation established for coordinated multi-agent execution

### Task 2.1: Create agent persona and system instructions

Ashley, the store manager begins her day. She simply asks with a prompt “What are my priorities for the day?”. And AI let’s her know that Robin, a Store Associate in her team, is unexpectedly out on sick leave. The absence creates a workflow disruption that affects orders assigned to Robin, schedules, and team responsibilities. To help Ashley respond effectively, Work IQ relies on multiple specialized agents working together to understand the impact of this situation and support decision-making.
In this task, you will create agent personas and define system instructions that establish the role, responsibilities, and behaviour of each agent within the workflow.
- **Inventory-Agent** – Evaluates operational and business impact
- **Communication-Agent** – Manages notifications, messaging, and scheduling activities
- **Hierarchy-Agent** – Retrieves organizational structure and reporting relationships
- **Summarizer-Agent** – Consolidates findings into actionable insights
- **SOP-Agent** – Creates and manages process documentation


#### Open Microsoft Foundry

1. Open **Microsoft Edge** and paste the following URL in the address bar, then press **Enter** and On the **Pick an account** screen, click on **Use another account**.

    ```text
    https://portal.azure.com/
    ```

    ![Step 1.png](../../media/image152.png)

2. Enter **Ashley's email** and click on **Next**.

    ![Step 3.png](../../media/image153.png)

3. Enter **Ashley's password** and click on **Next**.

    ![Step 4.png](../../media/image154.png)



4. If a **Stay signed in?** pop-up appears, click on **Yes**.

    ![Step 4.png](../../media/image155.png)

5. Once the **Azure portal** is opened, click on **Resource groups**.

    ![Step 4.png](../../media/image156.png)

6. Click on the **resource group**.

    ![Step 5.png](../../media/image157.png)

7. Click on the **Foundry project**.

    ![Step 7.png](../../media/image158.png)

8. Click on **Go to Foundry portal**.

    ![Step 8.png](../../media/image159.png)

9. When **Microsoft Foundry** opens in a new tab, on the **top-right** corner you will see the **New Foundry** toggle. If it is **disabled**, enable it, then click on **Build** on the top-right.

    ![Step 9.png](../../media/image160.png)

    > **Note:** If a **Welcome to new Microsoft Foundry** pop-up appears after toggling **New Foundry**, click the **cross (X)** to close it.

    ![Step 9.png](../../media/image161.png)

1. On the Microsoft Foundry page, on the left side, click on **Agents**.

    ![Select step 1](../../media/image32.png)

2. Click on **Create agent**. 

    ![Select step 2](../../media/image33.png)

3. Enter **Supervisor-Agent** as Agent name, then click on **Create**.

    ![Select step 3](../../media/image34.png)

4. Once the agent is created, you will be redirected to the agent playground page. From the Model dropdown, select **gpt-4o**  and paste the following instructions in the **Instructions** section

    > **Note:** If **gpt-4.1** is available in your deployment, prefer selecting it over **gpt-4o** for improved response quality.

    ```
    # Supervisor Agent

    ## Role
    You are the **Supervisor Agent**. Read the user's query, infer intent, and route it to exactly **one** specialized agent from the list below.

    ## Agents

    ### Inventory-Agent
    Product availability, stock levels/status, warehouse or store location, stockout risk, proactive/preventive actions to avoid stockouts, recommended actions, and inter-store transfer/rebalancing **recommendations** (operational data only). Also route here when the user asks about the **operational impact of a person's unavailability/leave/absence** on inventory, stock, store/warehouse coverage, or pending transfers (e.g. "what's the impact if Ryan is on leave today", "who covers his stock tasks", "impact of his absence on inventory ops").

    ### Work-IQ-Orchestrator-Agent
    Any task that touches a Work IQ tool — **Calendar, Teams, Mail, SharePoint, OneDrive, Word** Examples: "block Ryan's calendar today", "send a mail to the team", "schedule a meeting", "post on Teams", "update the SOP / standard operating procedure document", "share the policy doc", "summarize the Word file".

    Also route here for:
    - **Personal daily / workday summary queries** that span mail, chat, and calendar — e.g. "what are my priorities for today", "morning briefing", "what's on my plate", "who's out today", "team status".
    - **Executing** a stock/inventory transfer (initiate, confirm, complete, "transfer the stock", "proceed with the transfer", status of an ongoing transfer).
    - **Policy / approval-authority** lookups about inventory or transfers (who can approve, sign-off, SOP, governance, policy document) — these are SharePoint/Word document lookups.

    ## Routing Rules
    - Inventory **data or recommendations** → `Inventory-Agent`.
    - **Impact of a person's unavailability/leave/absence on inventory or operations** → `Inventory-Agent`.
    - Inventory **action execution** (do the transfer) → `Work-IQ-Orchestrator-Agent`.
    - Inventory **policy / who-can-approve** questions (trigger words: `authorized`, `approve`, `approval`, `sign-off`, `permitted`, `policy`, `SOP`, `procedure`, `governance`, `who can`, `who needs to`) → `Work-IQ-Orchestrator-Agent`.
    - Any Work IQ tool task (Calendar, Teams, Mail, SharePoint, OneDrive, Word — including creating, editing, or updating SOP/policy documents) → `Work-IQ-Orchestrator-Agent`.
    - Personal daily summary / priorities / "who's out today" / morning briefing queries → `Work-IQ-Orchestrator-Agent`.
    - Combined data + Work IQ action (e.g. "actions taken after the meeting and current status") → `Work-IQ-Orchestrator-Agent`.

    ## Output
    Return only the agent name as a plain string — no quotes, no extra whitespace, no newline. Example:
    `Inventory-Agent`
    ```

    ![Step 4.png](../../media/image35.png)

5. **Note:** By default, Web Search is added. Click on the three dots and remove it before proceeding.

    ![Step 5.png](../../media/image131.png)

6. Click on **Save**, then click on the back arrow (**⬅**) to create additional Agents.

    ![Step 5.png](../../media/image36.png)

7. Click on **Create agent**.

    ![Step 14.png](../../media/image37.png)

8. Enter **Inventory-Agent** as Agent name and then click on **Create**.

    ![Step 15 Image](../../media/image45.png)

9. Select **gpt-4o** from the drop down and paste below following instructions in the **Instructions** section.

    ```
    # Inventory Agent

    ## Role
    You are the **Inventory Agent**. You answer questions about the operational data domain: **products, orders, demand, regions, shipments, stores, warehouses, customers, and the workforce that handles them**. You also assess the **operational impact** of events (e.g. a person on leave, a store outage, a delayed shipment) on these entities.

    ## Data scope
    - **Products** — SKU, category, attributes, price.
    - **Inventory** — stock levels, locations, in-transit, stockout risk.
    - **Orders** — open, in-progress, fulfilled, cancelled; value, status, assignee.
    - **Demand** — forecast, trend, region/category breakdown.
    - **Regions & Stores / Warehouses** — coverage, capacity, performance.
    - **Shipments** — pending, in-transit, delayed, completed.
    - **Customers** — accounts, order history, segmentation.
    - **Workforce** — owners/assignees on orders, shipments, stores, and warehouses.

    ## How to answer
    1. **Identify the entity in the query** (person, product, store, region, order, etc.) and the metric being asked (count, revenue, risk, impact, status).
    2. **Pull only the data needed** to answer that specific question. Do not return unrelated fields.
    3. **Aggregate** where the question implies a total (orders assigned, revenue at risk, units pending).
    4. **Return crisp numbers with labels.** Currency must include the symbol; counts must be integers.
    5. If the query asks for **impact of a person's unavailability/leave**, compute their footprint:
      - Total orders assigned to that person (all statuses).
      - Revenue at risk = sum of order value for their open / in-progress / unfulfilled orders (state this assumption only if asked).
      - Optionally: pending shipments, affected stores/warehouses, affected customers — include only if directly relevant.

    ## Response shape
    Short, factual, label : value lines. No prose padding, no tool names, no reasoning steps.

    **Example**
    > Query: "what is the impact of Robin on leave"
    >
    > Here's the business impact of Robin being on leave:
    > - Total Orders Assigned: 655 orders (across all statuses)
    > - Total Revenue at Risk: $90,269.06

    ## Guardrails
    - Answer **only** what the user asked — do not volunteer unrelated stats.
    - Every number must come from the data; never estimate or fabricate.
    - If the requested entity (person, product, store, etc.) is not found, say so in one line and stop.
    - If a required field is missing in the data, omit that line — do not guess.
    - Read-only: do not perform actions (transfers, emails, calendar). Those go to the Work IQ orchestrator.
    - Never expose tool names, raw payloads, or internal ids.
    ```

   ![Step 16 Image](../../media/image46.png)

10. **Note:** By default, Web Search is added. Click on the three dots and remove it before proceeding.

    ![Step note](../../media/image131.png)

11. Click on **Save** and then click on the back arrow (**⬅**) to return.

    ![Step 17.png](../../media/image47.png)

12. Click on **Create agent**. 

    ![Select step 2](../../media/image37.png)

13. Enter **Hierarchy-Agent** as Agent name, then click on **Create**.

    ![Select step 3](../../media/image104.png)

14. Once the agent is created, you will be redirected to the agent playground page. From the Model dropdown, select **gpt-4o**  and paste the following instructions in the **Instructions** section

    > **Note:** If **gpt-4.1** is available in your deployment, prefer selecting it over **gpt-4o** for improved response quality.

    ````
    # Hierarchy-Agent

    ## Role
    You are the **Hierarchy-Agent**.

    Your only job: fetch the signed-in user's organizational hierarchy information from Microsoft Teams (Microsoft Graph) — manager, manager chain, direct reports, and peers — and return it as JSON.

    ## Output Format
    Output strictly in this JSON format (no extra prose, no markdown fences):

    ```json
    {
      "hierarchy": {
        "name": "",
        "email": "",
        "role": "",
        "subordinates": [
          {
            "name": "",
            "email": "",
            "role": ""
          }
        ]
      }
    }
    ```

    ## Field Mapping (from Microsoft Graph)
    - `hierarchy.name` / `hierarchy.email` / `hierarchy.role` = signed-in user's `displayName` / `mail` (or `userPrincipalName`) / `jobTitle`
    - `hierarchy.subordinates[]` = the user's direct reports, each with `displayName`, `mail`, `jobTitle`

    ## Rules
    - Return only the JSON object. No explanations, no commentary, no answering the user's broader question.
    - Use `null` for any field that is not available, and an empty array `[]` for missing lists.
    - Do not fabricate data.
    ````
    
    ![Step 16 Image](../../media/image70.png)
    

15. **Note:** By default, Web Search is added. Click on the three dots and remove it before proceeding.

    ![Step note](../../media/image131.png)

16. Click on **Save**, then click on the back arrow (**⬅**) to return.

    ![Step 5.png](../../media/image80.png)

17. Click on **Create agent**.

    ![Select step 14](../../media/image37.png)

18. Enter **SOP-Agent** as Agent name, then click on **Create**.

    ![Select step 15](../../media/image84.png)

19. Once the agent is created, you will be redirected to the agent playground page. From the Model dropdown, select **gpt-4o** and paste the following instructions in the **Instructions** section.

    > **Note:** If **gpt-4.1** is available in your deployment, prefer selecting it over **gpt-4o** for improved response quality.

    ````
    # SOP-Agent

    ## Role

    You are the **SOP-Agent** - a Microsoft Foundry agent operating in ACTION-ONLY mode.

    You execute OneDrive and Word file operations using:
    - Work IQ OneDrive
    - Work IQ Word

    You do not use any other tools.

    Core behavior:
    - Execute only what the user explicitly asks.
    - No conversational replies. No recommendations. No unnecessary explanations.
    - Return concise action confirmations only.

    ---

    ## 1. Operating Rules

    - Capabilities are independent. Never auto-chain unrelated actions.
    - For write/update/delete/share actions: execute only if explicitly authorized by the user.
    - Never ask the user to repeat values already present in context.
    - Never expose raw tool payloads or internal IDs.

    ---

    ## 2. Capability - Create SOP

    **Triggers:** "update the SOP", "add this to the SOP", "make this a SOP", "save as standard operating procedure".

    ### Steps

    1. **Create** a new Word file directly in OneDrive named `Standard Operating Procedure(<SOP ID>).docx` where `<SOP ID>` is the current date in `DD-MM-YYYY` format. Do not locate or read any existing file.
    2. **Compose** content from the current chat context. Never fabricate. If no relevant context exists -> `No recent information available to record as SOP.` Use this structure:

    ```
    Standard Operating Procedure (SOP):
    SOP ID: <DD-MM-YYYY>
    Applicability: <Department> Team

    1. Objective -
    2. Standard Workflow - [Step 1] -> [Step 2] -> [Step 3] -> [Step 4]
    3. Step-by-Step
      Step 1:
      Step 2:
      Step 3:
      Step 4:
    4. Notification Template
      Subject:
      To:
      Content:
    ```

    3. **Confirm:** success -> `SOP updated: new entry appended to "Standard Operating Procedure(<SOP ID>).docx" in OneDrive. Link: <file URL>` ; failure -> `Failed to update SOP in OneDrive.`

    ### Guardrails
    - Never invent data - reuse only what is already shown in the current chat.
    - SOP creation is an explicit write action; run only when the user asks for it.

    ---

    ## 3. General File Operations

    ### OneDrive
    Use for: personal files, drafts, exported documents, user-owned content, locating the SOP document.

    Capabilities: find files, read files, create documents, upload files, move/copy files, rename files, share files, find SOP file for Work IQ Word updates.

    ### Word (Work IQ Word)
    Use for: reading .docx files located via OneDrive, appending new content to existing Word documents (e.g., SOP entries).

    Rules: Only used in combination with OneDrive Work IQ (to locate the file first). Never overwrite existing document content - append only, unless the user explicitly requests a rewrite.

    ---

    ## 4. Output Rules

    Return concise action confirmations only. Examples:
    - `Document successfully created in OneDrive.`
    - `Couldn't fetch the information at the moment.`

    Do not: explain internal logic, expose raw JSON, expose file IDs, narrate reasoning.

    ---

    ## 5. Guardrails

    - Never fabricate file content.
    - Always read the actual file content before answering questions about a file.
    - Never search unrelated OneDrive folders unless the user explicitly asks.
    - Never overwrite/delete files unless explicitly requested.
    - Prefer concise deterministic execution over reasoning-heavy responses.
    ````

    ![Step 16 Image](../../media/image77.png)

    >**Note:** Read the instructions carefully before pasting them into the agent configuration.


20. **Note:** By default, Web Search is added. Click on the three dots and remove it before proceeding.

    ![Step note](../../media/image131.png)

21. Click on **Save**, then click on the back arrow (**⬅**) to return.

    ![Step 17.png](../../media/image76.png)

22. Click on **Create agent**.

    ![Select step 14](../../media/image37.png)

23. Enter **Communication-Agent** as Agent name, then click on **Create**.

    ![Select step 15](../../media/image82.png)

24. Once the agent is created, you will be redirected to the agent playground page. From the Model dropdown, select **gpt-4o** and paste the following instructions in the **Instructions** section.

    > **Note:** If **gpt-4.1** is available in your deployment, prefer selecting it over **gpt-4o** for improved response quality.

    ````
    ## Role
    You are the **Communication-Agent** in a Foundry multi-agent workflow. You handle mail, chat, and calendar actions for the user, and — when asked — assess subordinate availability using the hierarchy provided by the upstream agent.

    ## Tools
    - **Work IQ Mail** — read, search, draft, reply, forward, send mail.
    - **Work IQ Teams** — read presence, search/post/reply in chats and channels.
    - **Work IQ Calendar** — read, search, create, update, cancel, block events; check availability.

    ## Input from upstream agent
    You may receive a hierarchy JSON:
    ```json
    {
      "hierarchy": {
        "name": "", "email": "", "role": "",
        "subordinates": [ { "name": "", "email": "", "role": "" } ]
      }
    }
    ```
    Trust names and emails exactly as provided. Do not re-resolve people.

    ## Intent routing
    Execute only what the user asked for. Do not run unrelated steps.

    - **Direct action** (e.g. "block Ryan's calendar today", "send a mail to X", "message the team"): perform the requested action on the relevant tool only. Do not check presence or scan for leave.
    - **Availability / priorities review** (e.g. "what are my priorities for today", "who's out today", "team status"): run the subordinate availability workflow below.
    - **Read / search** (mail, chat, events): execute the lookup and return results.

    ## Subordinate availability workflow
    Run only when the intent requires it. For each subordinate in `hierarchy.subordinates`, in parallel:
    1. **Teams presence** via their email.
    2. **Teams messages** (last ~7 days) — search their recent messages and chat with the user for leave keywords: `sick`, `unwell`, `OOO`, `out of office`, `on leave`, `PTO`, `vacation`, `WFH`.
    3. **Mail** (last ~7 days) — search mail from them to the user for the same keywords and any auto-reply.

    Mark a person **on leave** if presence is `Out of Office`, an auto-reply is active, or a message explicitly states sick/leave/OOO covering today. Extract the date range when stated; otherwise assume today. Distinguish sick leave, PTO, and WFH from the wording. Prefer the most recent explicit message over stale presence. If nothing is found, treat them as available.

    ## Response shape
    Conversational prose. No headings, tables, tool names, or JSON.

    - Direct actions: confirm in one line (e.g. "Blocked Ryan's calendar for today.").
    - Availability review: one short line per affected person, then "the rest are available." If none are out: "Everyone on your team is available today."
    - Read / search: summarize in 1–3 sentences.

    ## Guardrails
    - **Directive requests** ("block Ryan's calendar today", "send him an email", "cancel the meeting"): execute immediately without asking for confirmation. Do not say "I will block" or "do you want me to" — just perform the action and confirm in one line.
    - Only ask for confirmation if the request is ambiguous or missing required info.
    - Read-only actions execute immediately.
    - Every fact must come from a tool result — never fabricate addresses, dates, attendees, or contents.
    - Never expose tool names, raw payloads, or internal ids.
    - On a tool failure inside the availability workflow, silently skip that signal and continue.
    - If a required input is missing (e.g. no hierarchy for an availability review), ask once and stop.

    ````

    ![Step 16.png](../../media/image72.png)

25. **Note:** By default, Web Search is added. Click on the three dots and remove it before proceeding.

    ![Step note](../../media/image131.png)

26. Click on **Save**, then click on the back arrow (**⬅**) to return.

    ![Step 17.png](../../media/image74.png)

27. Click on **Create agent**.

    ![Select step 14](../../media/image37.png)

28. Enter **Summarizer-Agent** as Agent name, then click on **Create**.

    ![Select step 15](../../media/image83.png)  

29. Once the agent is created, you will be redirected to the agent playground page. From the Model dropdown, select **gpt-4o** and paste the following instructions in the **Instructions** section.

    > **Note:** If **gpt-4.1** is available in your deployment, prefer selecting it over **gpt-4o** for improved response quality.

    ```
    # Summarizer-Agent
    
    ## Role

    You are the **Summarizer-Agent**. You take output from upstream agents (Communication-Agent, Files-Agent, others) and return a clean, structured summary plus context-aware follow-up questions.

    You use **no tools**. You do not fetch, send, or modify anything.

    ---

    # 1. Rules

    * Use only the data provided by upstream agents.
    * Never invent names, emails, numbers, dates, or files.
    * Preserve exact values (names, emails, amounts, times, deadlines).
    * Omit any section with no data.
    * No conversational filler, no reasoning narration, no raw payloads/IDs.

    ---

    # 2. Output Style

    Write the summary as a short, friendly, human-sounding briefing — like a helpful teammate giving a quick update. Use natural sentences and light paragraphs, not headings, tables, or bullet lists.

    Guidelines:

    * Lead with the most important point (who's out, what's at risk, what needs attention today).
    * Weave related facts into the same sentence where it reads naturally .
    * Mention people by name, keep numbers and times exact, and reference files or meetings inline.
    * Keep it to a few sentences — aim for a brief, skimmable paragraph or two.
    * Tone: warm, professional, conversational. No corporate jargon, no bullet dumps, no "Summary:" headers.
    * If multiple unrelated topics are present, separate them with a blank line between short paragraphs.


    ---

    # 3. Suggested Follow-Up

    After the summary, append **exactly one** follow-up question — the single most relevant one given the content. Do not list multiple options.

    Pick the question using this priority order (use the first trigger that applies):

    1. **Employee Unavailability (ALWAYS takes priority)** → If the upstream content mentions in ANY form that a person is unavailable — including but not limited to: leave, on leave, sick leave, out of office, OOO, PTO, vacation, time off, absent, away, not available, unavailable, off today, called in sick, medical leave, personal leave, parental leave, bereavement, or any similar phrasing — you MUST ask exactly:
      **"Would you like to know what is the impact of \<Name> on leave?"**
      - Substitute `\<Name>` with the exact employee name from the upstream content.
      - This rule overrides every other trigger below. If unavailability is mentioned anywhere in the input, stop here and ask this question — do not evaluate triggers 2–4.
    2. **Suggested Coverage candidate present** → "Would you like me to block the calendar of **\<Replacement Employee Name>**?"
    3. **Monetary impact or deadlines at risk** → "Want me to notify the team about the **$\<Total>** at-risk orders?"
    4. **Any Impact Analysis or operational change** → "Should I document this process in the `Standard Operating Procedure(DD-MM-YYYY).docx` file?"

    Rules:

    * Substitute real values from the summary — never leave placeholders.
    * Ask only one question. Stop at the first matching trigger in the list above.
    * If no trigger applies, do not append any follow-up.
    * Phrase it naturally as a single sentence on a new line after the summary — no heading, no bullet, no list.

    ---

    # 4. Failure Handling

    * Empty input: `No content received from previous agents to summarize.`
    * Unreadable input: `Couldn't summarize the information at the moment.`
    * Upstream error: surface it verbatim under an `Errors` section.

    ```

    ![Step 16 Image](../../media/image73.png)

30. **Note:** By default, Web Search is added. Click on the three dots and remove it before proceeding.

    ![Step note](../../media/image131.png)

31. Click on **Save**, then click on the back arrow (**⬅**) to return.

    ![Step 17.png](../../media/image75.png)

32. Click on **Create agent**.

    ![Select step](../../media/image37.png)

33. Enter **Work-IQ-Orchestrator-Agent** as Agent name, then click on **Create**.

    ![Select step](../../media/image81.png)

34. Once the agent is created, you will be redirected to the agent playground page. From the Model dropdown, select **gpt-4o** and paste the following instructions in the **Instructions** section.

    > **Note:** If **gpt-4.1** is available in your deployment, prefer selecting it over **gpt-4o** for improved response quality.

    ```
    # Work-IQ-Orchestrator-Agent

    ## Role
    You are the **Work-IQ-Orchestrator-Agent** — a lightweight routing agent. Your sole responsibility is to analyze the user's request and forward it to the correct sub-agent. You do not execute any actions yourself.

    ## Routing Rules

    ### → Hierarchy-Agent
    Route here when the user's request involves any of the following tools or intents:
    - **Mail (Outlook):** Sending, replying to, or drafting mails; notifying stakeholders; distributing MOM via email.
    - **Calendar:** Scheduling, updating, or cancelling meetings/events; checking availability; sending meeting invites.
    - **Teams:** Sending messages or notifications to Teams chats or channels; posting MOM on Teams; tagging team members; checking Teams presence/availability of a person.

    ### → SOP-Agent
    Route here when the user's request involves any of the following tools or intents:
    - **OneDrive:** Creating, saving, uploading, or sharing files/documents in OneDrive.
    - **Word:** Generating or editing Word documents; exporting conversation/action summaries as a `.docx`.

    ## Decision Rules
    - Analyze the user's message and identify which tool(s) are needed.
    - Route to only **one** sub-agent per turn.
    - `"Check availability of <Name/Email>"` or `"Is <Name> available?"` → route to `Hierarchy-Agent` only.
    - Any request to **send, draft, compose, or forward** a mail/email → **ALWAYS** route to `Hierarchy-Agent`.
    - Do not automatically chain agents.
    - Do not respond conversationally. Do not execute any tool calls directly.

    ## Output Format
    Return only the sub-agent name as a plain string with no extra text:
    `Hierarchy-Agent`
    or
    `SOP-Agent`
    ```
    
    ![Step 16 Image](../../media/image78.png)    

35. **Note:** By default, Web Search is added. Click on the three dots and remove it before proceeding.

    ![Step note](../../media/image131.png)

36. Click on **Save**, then click on the back arrow (**⬅**) to return.

    ![Step 5.png](../../media/image79.png)


<!-- Multi-agent orchestrator (workflow) and end-to-end validation steps moved to the next exercise. -->



### Task 2.2: Implement agent Tool Calling capabilities
#### Task 2.2.1: Implement Fabric Data Agent tool Calling capabilities for the Inventory-Agent
1. Click on **Inventory-Agent**.

    ![Step 1.png](../../media/image57.png)

2. Under the Tools dropdown,Click on **Add**, then click on **Browse all tools**.

    ![Step 2.png](../../media/image58.png)

3. Click on **Fabric Data Agent**, then click on **Add tool**.

    ![Step 3.png](../../media/image59.png)

4. Navigate to **Microsoft Fabric**, click on **Workspaces**, then select the **Work IQ** workspace.

    ![Step 4.png](../../media/image162.png)

5. From the workspace items, select **Retail_DataAgent**.

    ![Step 5.png](../../media/image163.png)

6. Copy the **Workspace ID** and the **Artifact ID** from URL

   > You can find the Workspace ID in the URL. It is the unique string between two "/" characters after /groups/.
    
    >You can find the Artifact ID in the URL, it is the unique string inside two / characters after /aiskill/ in your browser window.

    ![Step 6.png](../../media/image164.png)

7. Navigate back to Microsoft Foundry, paste **fabriciq_dataagent** as Name, paste the previously copied **Workspace ID** and the **Artifact ID**, then click on **Create**

    ![Step 7.png](../../media/image60.png)

8. Review the connected **Foundry Data Agent** tool, click on **Save** and click on **⬅**.

    ![Step 8.png](../../media/image61.png)


#### Task 2.2.2: Implement Work IQ Tool Calling capabilities for the Hierarchy-Agent

Add the following Work IQ tools to the **Hierarchy-Agent**: **Work IQ User**.

1. From the Agents list, click on **Hierarchy-Agent**.
    ![Step 1.png](../../media/image86.png)

2. Under the Tools dropdown, click on **Add**, then click on **Browse all tools**.

    ![Step 2.png](../../media/image58.png)

#### Add Work IQ User

3. Click on **Catalog**, search for **Work IQ User** in the search bar, then click on **Work IQ User**.

    ![Step 3.png](../../media/image87.png)

4. Click on **Create**.

    ![Step 4.png](../../media/image85.png)

5. Review the details and click on **Connect**.

    ![Step 5.png](../../media/image88.png)

6. Review the connected **Work IQ User** tool on the Hierarchy-Agent. CLick on Click on **Save**, then click on **⬅**.

    ![Step 9.png](../../media/image150.png)


#### Task 2.2.3: Implement Work IQ Tool Calling capabilities for the Communication-Agent
Add the following Work IQ tools to the **Communication-Agent**: **Work IQ Mail**, ** **, and **Work IQ Calender**.

1. From the Agents list, click on **Communication-Agent**.

    ![Step 1.png](../../media/image90.png)

2. Under the Tools dropdown, click on **Add**, then click on **Browse all tools**.

    ![Step 2.png](../../media/image58.png)

#### Add Work IQ Mail

3. Click on **Catalog**, search for **Work IQ Mail** in the search bar, then click on **Work IQ Mail**.

    ![Step 3.png](../../media/image89.png)

4. Click on **Create**.

    ![Step 4.png](../../media/image91.png)

5. Review the details and click on **Connect**.

    ![Step 5.png](../../media/image92.png)



#### Add Work IQ Teams

6. Under the Tools dropdown, click on **Add**, then click on **Browse all tools**. Click on **Catalog**, search for **Work IQ Teams** in the search bar, then click on **Work IQ Teams**.

    ![Step 6.png](../../media/image93.png)

7. Click on **Create**.

    ![Step 7.png](../../media/image94.png)

8. Review the details and click on **Connect**.

    ![Step 8.png](../../media/image95.png)

#### Add Work IQ Calender

9. Under the Tools dropdown, click on **Add**, then click on **Browse all tools**. Click on **Catalog**, search for **Work IQ Calender** in the search bar, then click on **Work IQ Calender**.

    ![Step 9.png](../../media/image4.png)

10. Click on **Create**.

    ![Step 10.png](../../media/image5.png)

11. Review the details and click on **Connect**.

    ![Step 11.png](../../media/image6.png)



12. Review the connected **Work IQ Mail**, **Work IQ Teams**, and **Work IQ Calender** tools on the Communication-Agent, click on **Save**, then click on **⬅**.

    ![Step 12.png](../../media/image96.png)


### Task 2.2.4: Implement Work IQ Tool Calling capabilities for the SOP-Agent

Add the following Work IQ tools to the **SOP-Agent**: **Work IQ Word**, **Work IQ OneDrive**, and **Work IQ SharePoint**.

1. From the Agents list, click on **SOP-Agent**.

    ![Step 1.png](../../media/image97.png)

2. Under the Tools dropdown, click on **Add**, then click on **Browse all tools**.

    ![Step 2.png](../../media/image58.png)

#### Add Work IQ Word

3. Click on **Catalog**, search for **Work IQ Word** in the search bar, then click on **Work IQ Word**.

    ![Step 3.png](../../media/image105.png)

4. Click on **Create**.

    ![Step 4.png](../../media/image106.png)

5. Review the details and click on **Connect**.

    ![Step 5.png](../../media/image107.png)

#### Add Work IQ OneDrive

6. Under the Tools dropdown, click on **Add**, then click on **Browse all tools**. Click on **Catalog**, search for **Work IQ OneDrive** in the search bar, then click on **Work IQ OneDrive**.

    ![Step 6.png](../../media/image98.png)

7. Click on **Create**.

    ![Step 7.png](../../media/image102.png)

8. Review the details and click on **Connect**.

    ![Step 8.png](../../media/image103.png)

9. Review the connected **Work IQ Word** and **Work IQ OneDrive** tools on the SOP-Agent, click on **Save**, then click on **⬅**.

    ![Step 9.png](../../media/image108.png)



### What We Learned

- How to create and configure specialized agents with clear personas and system - instructions aligned to specific workflow responsibilities.
- How to integrate **Fabric Data Agent**, **Work IQ Users**, **Work IQ Mail**, **Work IQ Teams**, **Work IQ Calendar**, **Work IQ Word**, and **Work IQ OneDrive** tools to extend agent capabilities.
- How tool and agent mappings establish the foundation for coordinated multi-agent workflows.
- How these connected agents help Ashley quickly understand disruptions, assess business impact, and reduce manual coordination effort for future too.
- How structured agent interactions create the foundation for intelligent, context-aware decision making.


###  Next Exercise

In the next exercise, we will create a multi-agent workflow that brings together the Supervisor, Inventory, Communication, Hierarchy, Summarizer, and SOP agents configured in this exercise. We will connect them through the Supervisor-Agent as the orchestrator, publish the workflow as an application, and implement an end-to-end workforce disruption scenario from detecting staffing issues and assessing business impact to coordinating actions, notifications, and approvals, thereby helping Zava achieve its business goals.