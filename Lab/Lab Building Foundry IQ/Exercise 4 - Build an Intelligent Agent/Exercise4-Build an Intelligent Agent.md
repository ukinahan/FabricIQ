# Exercise 4: Build an intelligent Agents
This exercise focuses on building intelligent agents with tool-calling capabilities, including defining agent personas, configuring system instructions, and attaching relevant enterprise knowledge sources.

Miguel creates a **Supervisor Agent** capable of orchestrating insights across enterprise systems by:
- Calling Fabric Data Agents for structured business insights  
- Calling Foundry IQ for unstructured enterprise knowledge  

> *“The agent shouldn’t know everything - it should know who to ask.”*

## ✅ Outcome
- Tool-calling Agent successfully created  
- Fabric IQ and Foundry IQ integrated for unified intelligence  
- Business-aware reasoning enabled across structured and unstructured data source


### Task 4.1: Implement agent Tool Calling capabilities

1. Click on **Tools**, then again click on **Tools**, click on **Connect a tool**.

  ![Step 1.png](../../media/image116.png)


2. Click on **Fabric Data Agent**, then click on **Add tool**.

  ![Step 3.png](../../media/image59.png)

3. Navigate to **Microsoft Fabric**, click on **Workspace**

**Note**: Select the workspace you are able to see in the workspace section. You may see a different name; proceed with that name.

  ![Step 4.png](../../media/image26.png)

4. Click on **Data Agent** that you created in fabric workspace.

  ![Step 5.png](../../media/image56.png)

5. Copy the **Workspace ID** and the **Artifact ID** from URL

   > You can find the Workspace ID in the URL. It is the unique string between two "/" characters after /groups/.
    
    >You can find the Artifact ID in the URL, it is the unique string inside two / characters after /aiskill/ in your browser window.

  ![Step 6.png](../../media/image55.png)

6. Navigate back to Microsoft Foundry, paste **fabriciq_dataagent** as Name, paste the previously copied **Workspace ID** and the **Artifact ID**, then click on **Create**

  ![Step 7.png](../../media/image60.png)


### Task 4.2: Create orchestrator agent persona and system instructions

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
1. Sales-Associate-Agent
•	Call this agent when the user asks about:
      o	Product recommendations
      o	DIY project guidance
      o	Interior design suggestions
      o	Product features or comparisons
      o	Requests to visualize designs or generate images
      o	Upselling or discovering suitable products
2. Rewards-Campaign-Agent
•	Call this agent when the user asks about:
      o	Loyalty programs or reward points
      o	Promotional campaigns
      o	Discount offers or eligibility
      o	Black Friday or seasonal promotions
      o	Customer-specific discounts or campaign details
3. Inventory-Agent
•	Call this agent when the user asks about:
      o	Product availability
      o	Inventory levels
      o	Stock status
      o	Product location in the warehouse or store
      o	Whether a product is in stock or out of stock
Decision Rule
•	Carefully analyze the intent of the user query and route the request to only one most relevant agent.

Output Format
Return only the agent name no extra space or new line simple string. We want for example:
Sales-Associate-Agent
```

  ![Step 4.png](../../media/image35.png)

5. Click on **Save**, then click on the back arrow (**⬅**) to create additional Agents.

  ![Step 5.png](../../media/image36.png)

6. Click on **Supervisor-Agent** again, then go to **Knowledge** section and click on **Connect to Foundry IQ** to enable knowledge source.

  ![Step 5.png](../../media/image121.png)

7. Click on Knowledge base dropdown, select **foundry-lab-knowledgebase** and then Click on **Connect** and **Save** the agent.

  ![Step 5.png](../../media/image122.png)

7. Again go to Knowledge section, Click on **Ellipsis** and click on **Remove** and then Click **Save** the agent.

  ![Step 5.png](../../media/image123.png)

> **Note:**  
> The **Knowledge Base** section demonstrated above was added purely for educational and learning purposes to show **how to integrate Foundry IQ with an Agent** in a no-code experience.  
>
> In the upcoming sections, will build functional agents using a **code-first approach**, where we will add Knowledge Bases, tools, and orchestration programmatically.  

### Task 4.3: Running Python script to create functional agents in Microsoft Foundry

1. [Download the agents-build.zip file]()

>>Note: If you are not able to download the agents-build.zip by link, download it from the Lab\artifact\agents-build.zip.

>>Note: From the next steps onward, perform all actions locally (in VS code).

2. Navigate to file explorer and click on **Downloads**, keep mouse on agents-build zip file then **right click**, click on **Extract All...**

![Step 1.png](../../media/image112.png)

3. Click on **Extract**

![Step 1.png](../../media/image113.png)

4. Keep mouse on agents-build folder then **right click**, select on **Show more options**.

![Step 1.png](../../media/image114.png)

5. Click on **Open with Code**.  

![Step 1.png](../../media/image115.png)

6. Open the entire folder in **VS Code**.  

![Step 1.png](../../media/image105.png)

7. To retrive the required values and replace them in the `parameters.env` file, Navigate to the **Foundry project**, click on your **profile** in the top-right corner, and then select **Project Details**.  

![Step 2.png](../../media/image104.png)

![](media/aifoundrynew7.png)

8. Click on **Connected resources** and copy **Endpoint**, **Knowledge Base - Name, Target** and **Fabric Datagaent - Name**.

**Note**: 
1) If you don't see any required details please hard refresh the page.
2) If the target urls are not visible properly minimize the screen.
![Step 3.png](../../media/image106.png)

9. Click on **parameters.env** and update the following values:

   - Paste the copied **Endpoint** value  
     *(refer to Pointer 2 in the Step 4 screenshot)*.

   - Paste the copied **Knowledge Base - Name** value as **server_label**  
     *(refer to Pointer 3 in the Step 4 screenshot)*.

   - Paste the copied **Knowledge Base - Target** value as **server_url**  
     *(refer to Pointer 4 in the Step 4 screenshot)*.

   - Paste the copied **Knowledge Base - Name** value as **project_connection_id**  
     *(refer to Pointer 3 in the Step 4 screenshot)*.

   - Paste the copied **Fabric Dataagent - Name** value as **fabric_connection_name**  
     *(refer to Pointer 5 in the Step 4 screenshot)*.



![Step 3.png](../../media/image107.png)

 After completing the updates, **save** the file using:

   ```bash
   CTRL + S
   ```

10. Click on "..." on the explorer pane, click on **Terminal and then click on **New Terminal**.

![Step 4.png](../../media/image108.png)

11. Navigate to the extracted agent folder, run the below commands one by one.
  ```bash
  az login

  python -m pip install -r ./requirement.txt
   ```

  > **Note:**  
> After running the `az login` command, a browser pop-up/tab will automatically open for Azure authentication.
>
> - Complete the sign-in process using your Azure account.
> - Once the login is successful, close the browser tab/window and return to the terminal.

![Step 4.png](../../media/image110.png)

12. Run the below command to create the agents.

```python .\agents.py```

![Step 4.png](../../media/image111.png)

13. Navigate to Microsoft Foundry, click on **Agents** and review the **created agents**.

![Step 5.png](../../media/image120.png)

### What We Learned

- How to create multiple agents with specific roles and instructions for routing and specialized tasks.
- How to implement tool calling by attaching knowledge sources and data agents to agents.
- How to configure agents for product recommendations, rewards campaigns, and inventory checks.

### Next Exercise

In the next exercise, we will learn how to configure multi-agent orchestration and validation using workflows to coordinate between agents.
