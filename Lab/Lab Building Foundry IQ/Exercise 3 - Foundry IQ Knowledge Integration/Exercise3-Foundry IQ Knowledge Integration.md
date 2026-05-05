 # Exercise 3: Foundry IQ Knowledge Integration
 
This exercise focuses on integrating enterprise knowledge using **Foundry IQ** by enabling indexed sources for unstructured data and federated sources for real-time structured data retrieval, along with connectivity to the **Microsoft Fabric Lakehouse**.
**Ryan** (Customer) asks detailed product-related questions during an engagement.

To enable accurate and context-aware responses, Miguel integrates enterprise content sources such as:
- SharePoint Product Guides  
- Internal Policy Documents  
- Campaign and Marketing Materials  

**Foundry IQ** provides permission-aware, citation-backed grounding by connecting to these knowledge sources - ensuring that agent responses are both secure and traceable.

## ✅ Outcome
- Foundry IQ Knowledge Base configured  
- Multi-source enterprise grounding enabled  
- No custom RAG code required for knowledge integration

### Task 3.1: Set up indexed sources for unstructured files and federated sources for real-time structured data retrieval. 

1. Click on Build in the Foundry portal. On the left side, click on **Knowledge** to configure Foundry IQ.

    ![Select step 1](../../media/image14.png)

2. Click on drop down of **Connection**, then click on **Connect a resource**.

    ![Select step 2](../../media/image15.png)

3. Click on the dropdown for the **Azure AI Search** field, select the Search resource named **srch-foundry-iq-lab-xxxxx**, select **API Key** and then click on **Connect**. 

    ![Select step 3](../../media/image16.png)

4. Click on **Create a knowledge base**.

    ![Step 4.png](../../media/image17.png)

5. Click on **Azure Blob Storage** to index customer loyalty data, then click on **Connect**.

    ![Step 5.png](../../media/image18.png)

6. Paste **customer-loyalty-data** in the Name field. From the dropdown, select the **storage account** you want to use, then select the container **customersloyalty**. Then click on **Create**.

**Note:** If you get **A knowledge source with this name already exists** error change the name. 
    ![Step 6 Image](../../media/image92.png)

8. In the same **Knowledge base** page, in the **Knowledge sources** section, click on **Create new** and then click on **Azure AI Search Index**.

**Note:** If you get **Knowledge sources option**, scroll down page. 
    ![Step 9.png](../../media/image23.png)

9. Paste **product-catalog** in the Name field. From the dropdown, select **product-catalog-index**, then click on **Create**.

    ![Step 10.png](../../media/image24.png)

### Task 3.2: Connect to a Microsoft Fabric Lakehouse to enable direct access to enterprise data

1. On the same **Knowledge base** page, in the **Knowledge source** section, click on **Create new** and then click on **Microsoft OneLake** to connect Lakehouse to enable direct access to enterprise data without the need for data movement.

    ![Step 1.png](../../media/image93.png)

2.  Enter name as **return-policy**, select the **Lakehouse name** and then click on **Create**

    ![Step 5.png](../../media/image95.png)

3. Review all the **Knowledge sources**, enter name as **foundry-lab-knowledgebase** in the Basic configuration section. For the **Chat completion model** field, select **gpt-4o**.  Click on **Save knowledge base**.

    ![Step 6.png](../../media/image96.png)

### What We Learned

- How to configure Foundry IQ by connecting to Azure AI Search and creating knowledge bases.
- How to index unstructured data from Azure Blob Storage and structured data from Azure AI Search indexes.
- How to connect to Microsoft Fabric Lakehouse for direct access to enterprise data.

### Next Exercise

In the next exercise, we will learn how to build intelligent agents with tool calling, including creating agent personas and implementing routing logic for user queries.
