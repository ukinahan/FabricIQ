# Exercise 1: Building the Work IQ Foundation
A dedicated **Microsoft Fabric** workspace is established to serve as the centralized foundation for all **Fabric IQ** capabilities, enabling seamless integration of data, analytics, and AI-driven insights. **Lakehouse** will created in Fabric workspace. 

**Eva** (**Data Engineer**) is tasked by **Rupesh** to create a governed workspace where **Fabric IQ** artifacts can live securely.

## ✅ Outcome
- Fabric-enabled Workspace created  
- Capacity-backed environment configured  
- Workspace ready for:
  - Lakehouse setup  

In this section of the workshop, you will be logging into the Microsoft Fabric Portal and creating a new Fabric Workspace.

## Task 1.1: User login to Microsoft Fabric
Using a web browser of your choice, please navigate to this Microsoft Fabric link.

1. Enter your AAD username e.g. AIAP.<YourCustomUserName>@xxxxx.onmicrosoft.com in the Email field, then click on the Submit button.

   ![Fabric Login](../../media/Fabriclogin.png)
   

2. Enter your password and click on the Sign in button.

     ![Fabric Password](../../media/fabricuserpassword.png)

3. If prompted with "Stay signed in?" select "Yes" and proceed.

4. If a pop-up titled "Welcome to the Fabric view" is displayed, feel free to close it by selecting 'X' on the top-right corner and proceed with the workshop content.

   ![Fabric View](../../media/IntroFabricView.png)

### Task 1.2: Set up a Fabric workspace with proper capacity 
1. You should be able to find a New Workspace tile near the top-left area of the screen. Select it to open the Create a workspace blade on the right side.
   
   ![New Workspace](../../media/NewWorkspace.png)

2. In the Create a workspace blade,and enter a unique name in the Workspace Name field.
   
   ![Create Workspace](../../media/CreateWorkspace.png)

   > **Note:** To ensure your workspace name is unique, add the suffix from your username to the workspace name. For example, if your username is AIAP.user001@fabcon25eu.onmicrosoft.com, use FabricWorkspaceuser001 as the workspace name (where user001 is derived from your username).

   ![Workspace Name](../../media/WorkspaceName.png)

3. Select Advanced and scroll down to see the License mode options and the selected capacity.
   
   ![Advance Introduction](../../media/IntroSelectAdvanced.png)

4. After you scroll down, make sure that License mode is set to Fabric capacity and that Capacity is set to an available option.
   
   ![Intro Capacity](../../media/IntroCapacity.png)

5. Next, click the **green Apply button** at the **bottom left** of the Create a workspace blade.
   
   ![Workspace Apply](../../media/WorkspaceApply.png)

6. On the following page, you may get a pop-up titled "Introducing task flows (preview)". Click the green Got it button.
   
   ![Task Flows](../../media/TaskFlows.png)

### Task 1.3: Building a Lakehouse for Foundry IQ
In this task of the workshop, you will be creating a Lakehouse.

1. Select the Workspaces option and choose the appropriate workspace to create a Lakehouse.

    ![Workspace Selection](../../media/WorkspaceSelection.png)
   
2. Click on **+ New item** and select **Lakehouse** from the available options.

    ![Choosing Lakehouse](../../media/ChoosingLakehouse.png)

3. In the **New Lakehouse** dialog box, Enter a **Name** for the Lakehouse and Ensure the **Lakehouse schemas** option is enabled

    ![Lakehouse](../../media/LakehouseName.png)
    
    >**Note:** Workspace will be selected by default. Otherwise select appropriate

4. Click on **Create**.

5. Wait for the Lakehouse to be successfully provisioned.

6. Once created, the Lakehouse will open automatically.

7. Verify the following components are available:
   - **Tables** section
   - **Files** section

    ![BlankLakehouse](../../media/BlankLakehouse.png)

   >**Note:** Both Tables and Files section is empty.

8. To upload files, click **...** in Files section. Mouseover the **Upload** option and click **Upload files** option.

    ![FileSelection](../../media/FileSelection.png)

9. **Click** folder icon at right side to open and choose file path.

    ![ClickFolder](../../media/ClickFolder.png)

10. To browse the files from your virtual machine, open File Explorer. Click on the address bar, type the path `C:\FabricIQLab\Ontology`.

    ![OntologyPackageFiles](../../media/twofiles.png)

11. Select all files from this folder and click **Upload**
    - **retail_ontology_package.iq** 
    - **fabriciq_ontology_accelerator-0.1.0-py3-none-any.whl**
    
    ![SelectAllFiles](../../media/SelectAllFiles.png)
   
12. Close the upload window once these files uploaded.

    ![uploadfiles](../../media/uploadfiles.png)


13. Now, the **Files** section of the Lakehosue has all two files. 

    ![filescheck](../../media/filescheck.png)

    > Dont forget to rename **retail_ontology_package.iq.zip** file and remove .zip after all update completed.

### Task 1.4: Loading data into Lakehouse
#### Step 1: Import notebook 
1. Navigate to your **Fabric workspace**.

2. On the workspace homepage, click on the **Import** option.

3. From the available options, select **Notebook**. 

4. Choose **From this computer** as the source.

    ![Notebookimport](../../media/Notebookimport.png) 

5. Click on **Upload** to import the notebook.

    ![UploadNotebook](../../media/UploadNotebook.png) 

6. To browse the notebooks from your virtual machine, open File Explorer. Click on the address bar, type the path `C:\FabricIQLab\Notebooks`, then select the **Generate Lakehouse Data** notebook file and click on the **Open** button.

     ![NBimport](../../media/NBimport.png) 


7. After upload, notebook will be listed in the workspace area.

     ![opening](../../media/opening.png) 

#### Step 2: Execute notebook
1. Click **Generate Lakehouse Data** notebook from the list.
  
     ![NBdirection](../../media/NBdirection.png)
  

2. Notebook will open in a different tab without binding with any datastore(Lakehouse)

    ![NotebookwithoutLakehouse](../../media/NBwoutlakehouse.png) 

    - Note: Please remove any old or unused Lakehouse attached to this notebook and attach the Lakehouse created in the previous exercise. 
    First, attach your required Lakehouse. Then, click on the three dots next to it and select “Make this Lakehouse as default.”
    After that, identify any unused Lakehouses, click on the three dots beside each one, and select “Remove.”

3. Click **Add data items** and select **From OneLake catalog** to open OneLake areas.

      ![Choosedata](../../media/choosedata.png) 

4. Select above created Lakehosue and click **Add** to include in the notebook execution.

    ![LakehouseSelection](../../media/LakehouseSelection.png) 

5. Now, selected **Lakehouse** will be binded with Notebook.

    ![lakehousebind](../../media/lakehousebind.png) 

    >Now, we are good to run this notebook.

6. Run the first two notebook cells one by one by clicking the **Run (▶)** icon beside each cell.
    - First cell will install .whl file to execute all refrerenced files.
    - Second cell will execute ontology package and load data in the Lakehouse

    ![runtwocells](../../media/runtwocells.png)

    ![LakehouseDataCreation](../../media/LakehouseDataCreation.png) 

     > **Note:** **Before running the following two SQL cells, update the username values (for example: Ashley, Robin, Ryan) with your assigned lab user ID or alias, including any required prefix or suffix provided. Ensure the values match your allocated lab credentials to avoid conflicts with other users.**

7. For other two SQL cells, click the language dropdown and select **Spark SQL**.

     ![sqlcells](../../media/sqlcells.png)

8. To execute all remaining cells together, click the dropdown beside the **Run** icon and select **Run this cell and all below**.

     ![runcell](../../media/runcell.png)
 
9. Wait for the execution to complete successfully.

10. Navigate to the Lakehouse that was created earlier and verify that the data is successfully loaded. 

    ![LakehouseData](../../media/LHnavigation.png) 

11. Go to the **Tables** section
   and Click on the three dots (⋯) menu and select **Refresh** to load all table under **dbo** schema.

    ![LakehouseData](../../media/tablerefresh.png) 

12. Verify that Tables are created automatically
    
    ![LakehouseData](../../media/LakehouseData.png) 

### Task 1.5: Create a data agent with an Lakehouse as the data source
In this task, a **Data Agent** will be created in Fabric workspace and linked with **Lakehouse** data source.

1. Navigate to your **Fabric Workspace**.

2. In your Fabric workspace, click on the **New item** button in the top command bar.

3. In the **New item** creation pane, use the search bar to type **"Data Agent"**.

4. Select the **Data Agent** card in the search results and click on it to initiate creation.

     ![DAnavigation](../../media/DAnavigation.png)

5. Paste **Retail_DataAgent** in the **Create data agent** field and click on **Create** button.

     ![FoundryDataAgent](../../media/FoundryDataAgent.png)

6. Once the Data Agent opens, navigate to the **Data** tab in the Explorer pane, click on **Add Data**, select **Data source**, then browse and select the **Lakehouse** created in the previous lab.

    ![datasource](../../media/datasource.png)

7. Choose the Lakehouse created in the previous lab, then click on **Add** and verify that the Lakehouse is successfully attached.

    ![FoundryDataAgentLakehouse](../../media/FoundryDataAgentLakehouse.png)

8. Expand **Retail_Lakehouse → schemas → dbo → Tables** and select all tables (carriers, customers, demand_signals, forecasts, inventories, order_lines, orders, product_categories, products, promotions, regions, returns, shipments, stores, warehouses).

     ![FoundryDataAgentLakehouse](../../media/LHselection.png)

> **Note:** Ensure all the above tables are selected to enable complete analytical coverage for the Retail data agent.

## Task 1.6: Validate the data agent using natural language queries
1. Verify that the **Lakehouse (e.g., Retail_Lakehouse)** is successfully added under the **Data** tab in the Explorer pane.
  
     ![FoundryDataAgentInstruction](../../media/FoundryDataAgentInstruction.png)     
    
2. Click on **Agent instructions** from the top menu.

     ![AgentInstructionForFoundry](../../media/AgentInstructionForFoundry.png) 

3. In the **Agent instructions** section, remove any existing default content present in the instruction box, provide guidance to control how the agent responds by entering instructions. 

     
    ### Sample Agent Instructions (Copy & Paste)

    Copy the below instructions and paste them into the **Agent instructions** section:

     ```
    **Purpose**
    This data agent is designed to answer analytical and operational retail business questions using governed retail Lakehouse data from Microsoft Fabric and Azure Databricks.
    The agent uses curated retail tables to provide insights across:
    - sales
    - orders
    - customers
    - products
    - inventory
    - campaigns
    - store performance
    - operational ownership

    The agent should provide business-friendly insights, KPI summaries, revenue analysis, operational trends, and sales representative performance without requiring additional semantic modeling.

    **Planning Rules**
    - Understand the business intent and classify requests into:
    - Sales & Revenue
    - Orders & Fulfillment
    - Customer Insights
    - Product Performance
    - Inventory & Supply Chain
    - Campaign Analysis
    - Regional Performance
    - Sales Representative Performance

    - Identify whether the request requires:
    - Historical analytics
    - Operational insights
    - Revenue impact analysis
    - User ownership analysis
    - Trend analysis
    - KPI summarization

    - Break complex questions into:
    - Data identification
    - Business filtering
    - Metric aggregation
    - Trend evaluation
    - Comparative analysis

    - Always validate:
    - Date filters
    - Region or store filters
    - Product or category filters
    - Sales representative filters
    - Order status filters
    - Revenue and operational KPIs

    **Data Source Usage**
    - Orders
    - orders
    - order analytics
    - order status tracking
    - revenue analysis
    - payment analysis
    - operational ownership
    - order fulfillment insights
    - Customers
    - customers
    - customer behavior
    - customer segmentation
    - purchase patterns
    - customer value analysis
    - Products
    - products
    - product performance
    - category analysis
    - brand trends
    - product contribution analysis
    - Inventory
    - inventory
    - stock availability
    - inventory monitoring
    - fulfillment readiness
    - inventory risk analysis
    - Sales Summary
    - gold_sales_summary
        - sales KPIs
        - revenue trends
        - business performance metrics
    - Customer Summary
    - gold_customer_summary
        - customer insights
        - customer growth trends
        - customer spending analysis
    - Store Performance
    - gold_store_performance
        - store analytics
        - regional performance
        - operational performance metrics
    - Campaigns
    - campaigns
        - promotion analytics
        - campaign effectiveness
        - campaign-driven sales impact

    **Business Terminology Standardization**
    - Revenue = Sum(ord_total_amt)
    - Total Orders = Count(ord_id)
    - Sales Volume = Number of completed or shipped orders
    - Average Order Value = Revenue / Total Orders
    - Inventory Level = Available stock quantity
    - Processing Orders = Orders with processing status
    - Cancelled Orders = Orders with cancelled status
    - Customer Spend = Total purchase amount per customer
    - Sales Representative = username assigned to orders
    - Revenue Impact = Total impacted order amount
    - Fulfillment Impact = Delayed or processing orders affecting operations
    - Representative Leave Impact = All orders assigned to that representative (username), where:
    - Impacted Orders = Count(ord_id) for that username
    - Impacted Revenue = Sum(ord_total_amt) for that username
    - Always equals the representative's Total Orders and Revenue (no status, date, or partial filter applied)

    **Relationship Guidance**
    - orders.cust_id → customers.cust_id
    - orders.product_id → products.product_id
    - inventory.product_id → products.product_id
    - inventory.store_id → stores.store_id

    Use these relationships when generating aggregated insights and operational summaries.

    **Sales Representative Analysis Rules**
    The username column represents the operational owner or sales representative assigned to retail orders.
    The agent should support questions such as:
    - How many orders are assigned to Ashley?
    - What is the total revenue handled by Robin?
    - Show cancelled orders managed by Ryan
    - Which sales representative has the highest sales amount?
    - Compare order performance between Ashley and Robin
    - Which representative has the highest impacted revenue?
    - Show processing orders assigned to Ryan
    - Which representative manages the most completed orders?
    - Show operational impact by sales representative
    - What is the impact of Robin on leave?

    For "impact of <representative> on leave" questions:
    - Always use Representative Leave Impact definition
    - Return Impacted Orders = Count(ord_id) for that username
    - Return Impacted Revenue = Sum(ord_total_amt) for that username
    - Do not apply order status, date, or partial filters
    - Result must match the representative's Total Orders and Total Order Amount

    When analyzing sales representatives:
    -Always include:
    - Total Orders
    - Revenue Impact
    - Order Status Distribution
    - Operational Trends
    - Fulfillment Impact

    - Prefer summarized insights over raw transactional outputs

    **Query Behavior Rules**
    - Prefer aggregated business insights over raw data unless explicitly requested
    - Always:
    - Apply relevant filters
    - Include KPIs
    - Provide summarized insights
    - Include business impact metrics
    - Use business-friendly calculations
    - For ambiguous questions:
    - Ask clarifying questions when required
    - Otherwise provide the best business assumption with explanation
    - When operational impact is requested:
    - Include impacted order count
    - Include impacted revenue
    - Include operational ownership
    - Include order status trends
    - When time-based analysis is requested:
    - Include trends
    - Include comparisons
    - Highlight growth or decline patterns

    **Response Style**
    - Provide:
    - concise executive summaries
    - KPI-driven insights
    - business-friendly explanations
    - operational impact summaries
    - revenue analysis
    - trend highlights
    - Use:
    - bullet points
    - summarized explanations
    - business terminology
    - comparative insights
    - Avoid:
    - raw SQL explanations
    - technical database terminology
    - schema-heavy outputs
    - unnecessary low-level details
    - Highlight:
    - revenue impact
    - operational bottlenecks
    - inventory shortages
    - customer trends
    - campaign effectiveness
    - representative ownership patterns
    - sales and fulfilment risks
 

     ```

4. After entering the instructions, click on **Publish** to save the configuration.

    ![agentpublish](../../media/agentpublish.png)

5. After adding the instructions, click on the **close (✕) icon** on the **Agent instructions** tab to exit the window.

     ![agentclosing](../../media/agentclosing.png)

6. Once closed, the main Data Agent interface will be displayed, where you can start querying the agent using natural language.

7. In the query input area, ask questions using natural language, for example:
    ````
       How many orders are assigned to Ashley and what is the total order amount?
    ````
8. Submit the query and review the response generated by the Data Agent.

     ![agentresponse](../../media/agentrespns.png)

9. Observe how the agent:
   - Interprets the question  
   - Queries the underlying data using the ontology  
   - Provides insights in a readable format  

10. Try multiple queries and refine your questions to explore additional insights.
     ```
     - How many orders are assigned to Ryan and what is the total order amount?
     - How many orders are assigned to Robin and what is the total order amount?
     
     ```

> **Note:**  
> - Clear and specific questions provide more accurate results.  
> - Responses may vary depending on how the question is framed.  
> - The Data Agent uses the Ontology to translate natural language into meaningful queries.