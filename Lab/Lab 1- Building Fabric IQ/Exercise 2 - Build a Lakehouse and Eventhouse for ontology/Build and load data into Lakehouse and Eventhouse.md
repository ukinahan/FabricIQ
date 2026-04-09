# Exercise 2: Build a Lakehouse and Eventhouse for Ontology
Fabric **Lakehouse** and **Eventhouse** architecture integrates batch and real-time data into a unified platform. The Lakehouse scalable storage and the Eventhouse processes streaming data
enables **Ontology IQ** to understand business entities, metrics, and relationships for intelligent AI-driven analytics.

**EVA** ingests data from multiple enterprise and operational sources, including:
- **Store Inventory Systems**
- **Online Sales Platforms**  
- **Campaign Management Systems**  
- **Historical Stock-out Data**  

All ingested data is consolidated into **Microsoft OneLake**, eliminating data silos and enabling a unified data foundation for analytics and AI-driven insights.
## ✅ Outcome
- Lakehouse successfully created  
- Structured tables prepared for data modeling  
- Foundational layer established for business semantics

## Task 2.1: Building a Lakehouse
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

    ![MouseoverUploadFiles](../../media/MouseoverUploadFiles.png)

9. **Click** folder icon at right side to open and choose file path.

    ![ClickFolder](../../media/ClickFolder.png)

10. Below files should be present at appropriate **File Explorer** path.

    ![OntologyPackageFiles](../../media/OntologyPackageFiles.png)

11. Select **retail_ontology_package.iq** file and click **Upload**

    ![UploadFiles](../../media/UploadFiles.png)

    > Rename this file and remove .zip after all update completed.

12. Repeat point 11 to upload **fabriciq_ontology_accelerator-0.1.0-py3-none-any.whl** file

13. Close the upload window once both file uploaded.

    ![CurrentUpload](../../media/CurrentUpload.png)

14. Now, the **Files** section of the Lakehosue will how both files. 

    ![LakehouseWithFiles](../../media/LakehouseWithFiles.png)

    > Dont forget to rename **retail_ontology_package.iq.zip** file and remove .zip after all update completed.

## Task 2.2: Building a Eventhouse
In this section of the workshop, you will create an **Eventhouse**, ingest streaming events, and enable fast **KQL-based queries** to power live dashboards and support operational intelligence use cases.

**April (CEO)** requires real-time visibility into inventory performance during promotional campaigns.

To address this need, EVA enhances the data model with:
- Eventhouse for high-throughput event data storage  
- Streaming inventory updates  
- An Operations Agent to detect and monitor anomalies in real time  

> *“Don’t tell me about yesterday’s stock outs — tell me before they happen.”*

## ✅ Outcome
- Eventstream and Eventhouse successfully configured  
- Real-time inventory monitoring enabled  
- KQL-powered queries available for live dashboards  
- Proactive operational intelligence for promotion performance
- Operations Agent monitors inventory anomalies
- RTI dashboard supports live decisions

1. Follow the above steps to navigate and choose the appropriate Fabric Workspace.
2. Click **New Item** to create Eventhouse.

    ![Eventhouse Creation](../../media/EventhouseCreate.png)

3. Provide proper name and click the **Apply** button to create the Eventhouse

    ![Eventhouse Name](../../media/EventhouseName.png)

4. Wait for a few moments for the Eventhouse to be created. Once created, you will be redirect to the dashboard. KQL database will be created by default.

    ![Eventhouse Dashboard](../../media/EventhouseDashboard.png)

    > Currently we have empty database

5. Please navigate to right side to locate **Eventhouse Details**. Click the Copy icon for the **Query URI** and save it at safe place.

    ![EventhouseDetails](../../media/EventhouseDetails.png)

## Task 2.3: Loading data into Lakehouse and Eventhouse
#### Step 1: Import notebook 
1. Navigate to your **Fabric workspace**.

2. On the workspace homepage, click on the **Import** option.

3. From the available options, select **Notebook**. 

4. Choose **From this computer** as the source.

    ![Notebookimport](../../media/Notebookimport.png) 

5. Click on **Upload** to import the notebook.

    ![UploadNotebook](../../media/UploadNotebook.png) 

6. Redirect to appropriate folder structure and select both notebooks to upload.

7. After upload, both notebook will be listed in the workspace area.

    ![NotebookList](../../media/NotebookList.png) 

    >**Note:** Notebooks are:
    > - Generate Ontology Data 
    > - Create Ontology from Package

#### Step 2: Execute notebook
1. Click **Generate Ontology Data** notebook from the list.

2. Notebook will open in a different tab without binding with any datastore(Lakehouse)

    ![NotebookwithoutLakehouse](../../media/NotebookwithoutLakehouse.png) 

3. Click **Add data items** and select **From OneLake catalog** to open OneLake ares.

    ![ChooseOneLake](../../media/ChooseOneLake.png) 

4. Select above created Lakehosue and click **Add** to include in the notebook execution.

    ![LakehouseSelection](../../media/LakehouseSelection.png) 

5. Now, selected **Lakehouse** will be binded with Notebook.

    ![BindLakehouse](../../media/BindLakehouse.png) 

    >Now, we are good to run this notebook.

6. For the notebook configuration, please move to last cell(Create kusto tables) and replace the value for **eventhouse_cluster_uri** and **eventhouse_database**

    ![NotebookConfiguration](../../media/NotebookConfiguration.png) 

7. After configuration, click **Run all** button at top banner and execute entire notebook cell by cell.
    - First cell will install .wlh file to execute all refrerenced files.
    - Second cell will execute ontology package and load data in the Lakehouse

        ![LakehouseDataCreation](../../media/LakehouseDataCreation.png) 
    - Third and last cell will load data in the Eventhouse.
        ![EventhouseKustoTableCreation](../../media/EventhouseKustoTableCreation.png) 

8. Let's validate both Lakehouse and Eventhouse whether data is loaded or not.

9. Refresh **Tables** section in the Lakehouse to load all table under **dbo** schema.

    ![LakehouseData](../../media/LakehouseData.png) 

10. Refresh Eventhouse database to see **kusto** table.

    ![EventhouseData](../../media/EventhouseData.png) 
