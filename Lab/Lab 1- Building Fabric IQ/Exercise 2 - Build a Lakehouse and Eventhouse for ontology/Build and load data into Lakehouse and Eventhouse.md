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

#### Understanding the Uploaded Files

> **Note:** `retail_ontology_package.iq` is a ZIP-based package. The `.iq` extension is added so the Fabric IQ workflow can recognize it as an ontology package.

`retail_ontology_package.iq` is the packaged retail ontology bundle used in this lab. It contains the ontology definitions, source bindings, static business data for the **Lakehouse**, and time-series operational data that will later be loaded into the **Eventhouse**.

`fabriciq_ontology_accelerator-0.1.0-py3-none-any.whl` is a Python helper library used by the notebook workflow. It provides the execution logic required to read the ontology package, process the packaged files, create the required **KQL/Eventhouse** structures, and load the packaged event data.

**What is inside `retail_ontology_package.iq`?**

The package is organized into four folders: `definition`, `binding`, `instance_data`, and `events_data`.

- **`definition/`**
  - `entity_types.csv` (130 rows, 6 columns): Defines the ontology entity types and their properties, including identifier, display-name, and time-series flags. Columns: `EntityTypeName, PropertyName, PropertyDataType, IsIdentifier, IsDisplayName, IsTimeseries`
  - `relationship_types.csv` (24 rows, 3 columns): Defines the logical relationships between entity types. Columns: `RelationshipName, SourceEntityTypeName, TargetEntityTypeName`

- **`binding/`**
  - `binding_entity_types.csv` (139 rows, 16 columns): Maps ontology properties to the physical source tables and columns in the Lakehouse or Eventhouse, including time-series binding details. Columns: `EntityTypeName, PropertyName, PropertyDataType, IsIdentifier, IsDisplayName, IsTimeseries, SourceTableName, BindingSourceColumnName, DataBindingType, SourceType, TimestampColumnName, ClusterUri, DatabaseName, WorkspaceId, SourceItemId, SourceSchema`
  - `binding_relationship_types.csv` (24 rows, 9 columns): Maps ontology relationships to the source tables and join keys used to connect entities. Columns: `RelationshipName, SourceEntityTypeName, TargetEntityTypeName, SourceKeyColumnNames, TargetKeyColumnNames, SourceTableName, WorkspaceId, ItemId, SourceSchema`

- **`instance_data/`**
  - These files contain the static and transactional retail datasets that are loaded into the **Lakehouse**.
  - `carriers.csv` (7 rows, 5 columns): Carrier master data such as carrier name, service level, cold-chain capability, and support phone number. Columns: `car_id, car_name, serv_level, has_cold_chain_capa, supp_ph`
  - `customers.csv` (500 rows, 7 columns): Customer profile and regional assignment data. Columns: `cust_id, reg_id, cust_email, loya_tier, is_active_cust, sign_up_dt, life_val_amt`
  - `demand_signals.csv` (2500 rows, 5 columns): Demand signal reference records by product and region. Columns: `dem_signal_id, prod_id, reg_id, dem_chn, signal_src_sys`
  - `forecasts.csv` (2500 rows, 6 columns): Forecast definition records tied to products, regions, and demand signals. Columns: `fcst_id, prod_id, reg_id, dem_signal_id, fcst_hor_days, fcst_mdl_name`
  - `inventories.csv` (2400 rows, 7 columns): Inventory planning records by product, warehouse, and region. Columns: `inv_id, prod_id, wh_id, reg_id, sfty_stock_qty, reord_pt_qty, lead_t_days`
  - `orders.csv` (1800 rows, 8 columns): Order header data including customer, region, order status, and payment method. Columns: `ord_id, cust_id, reg_id, ord_dt, ord_status, is_expe, ord_total_amt, paym_method_type`
  - `order_lines.csv` (5400 rows, 6 columns): Order line items for each order. Columns: `ord_ln_id, ord_id, prod_id, qty, unit_price_amt, ln_total_amt`
  - `product_categories.csv` (18 rows, 5 columns): Product category reference data. Columns: `prod_cat_id, cat_name, depa_name, is_peri, shelf_life_days`
  - `products.csv` (800 rows, 8 columns): Product master data including category, SKU, brand, launch date, and unit cost. Columns: `prod_id, prod_cat_id, sku, prod_name, brand_name, is_disc, launch_dt, unit_cost_amt`
  - `promotions.csv` (160 rows, 8 columns): Promotion records by product and region. Columns: `promo_id, prod_id, reg_id, promo_name, start_dt, end_dt, disc_pct, is_active_promo`
  - `regions.csv` (8 rows, 5 columns): Region reference data and cold-chain requirement flag. Columns: `reg_id, reg_name, coun_code, time_name, is_cold_chain_requ`
  - `returns.csv` (220 rows, 6 columns): Product return records linked to orders and products. Columns: `rtn_id, ord_id, prod_id, rtn_dt, rtn_rsn, rfnd_amt`
  - `shipments.csv` (1600 rows, 10 columns): Shipment transaction data including carrier, warehouse, region, shipment status, and delivery milestones. Columns: `shp_id, ord_id, car_id, wh_id, reg_id, trac_num, shp_status, ship_dt, est_deli_dt, act_deli_dt`
  - `stores.csv` (60 rows, 5 columns): Store master data by region and store type. Columns: `str_id, reg_id, str_name, str_type, open_dt`
  - `warehouses.csv` (10 rows, 8 columns): Warehouse master and location data. Columns: `wh_id, reg_id, wh_name, addr_line1, city_name, state_or_prov, postal_code, is_cross_dock`

- **`events_data/`**
  - These files contain the time-series operational datasets that are loaded into the **Eventhouse** as **KQL tables**.
  - `carriers.csv` (210 rows, 4 columns): Carrier performance telemetry over time, including on-time delivery rate and fuel surcharge percentage. Columns: `car_id, on_t_deli_rate, fuel_surc_pct, ts`
  - `customers.csv` (15000 rows, 3 columns): Customer engagement metrics over time. Columns: `cust_id, cust_enga_score, ts`
  - `demand_signals.csv` (120000 rows, 4 columns): Time-series demand units and demand amount. Columns: `dem_signal_id, dem_units, dem_amt, ts`
  - `forecasts.csv` (75000 rows, 5 columns): Time-series forecast values and confidence levels. Columns: `fcst_id, fcst_units, fcst_amt, fcst_conf_pct, ts`
  - `inventories.csv` (115200 rows, 6 columns): Inventory telemetry such as on-hand quantity, available quantity, backorder quantity, and inventory value over time. Columns: `inv_id, on_hand_qty, avail_qty, bo_qty, inv_val_amt, ts`
  - `products.csv` (24000 rows, 4 columns): Product selling price and discount changes over time. Columns: `prod_id, sell_price_amt, disc_pct, ts`
  - `regions.csv` (240 rows, 3 columns): Regional disruption or weather-related signal over time. Columns: `reg_id, weat_disr_index, ts`
  - `shipments.csv` (76800 rows, 7 columns): Shipment telemetry such as temperature, humidity, current location, and delay over time. Columns: `shp_id, in_tran_temp_c, in_tran_hum_pct, cur_lat, cur_lon, delay_min, ts`
  - `stores.csv` (1800 rows, 4 columns): Store operational telemetry such as foot traffic and sales amount over time. Columns: `str_id, str_foot_traf, str_sales_amt, ts`

> In summary, the `.iq` file provides the **business model and packaged sample data**, while the `.whl` file provides the **execution logic** that processes that package and loads data into Fabric services. Together, these files are used with the **Eventhouse created in Task 2.2** to create and populate the required KQL/Eventhouse structures for the later ontology workflow.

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

6. Redirect to appropriate folder structure and select notebook **Generate Ontology Data** to upload.

7. After upload, notebook will be listed in the workspace area.

    ![NotebookList](../../media/NotebookList.png) 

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
