# Exercise 1: 🏗️ Provision the AI Foundry Foundation

This exercise focuses on provisioning the **AI Foundry Foundation**, including the creation of a **Foundry Hub** and **Project**, and deploying foundational AI models such as **GPT‑4o** and **text-embedding-ada-002**.

Miguel provisions the following core components within Microsoft Foundry:
- Microsoft Foundry environment  
- Foundry Agent Service  
- Secure identity and governance framework  

> *“Agents must be observable, auditable, and secure — from day one.”*

## ✅ Outcome
- Foundry Project successfully created  
- Base AI models deployed  
- Secure runtime environment ready for agent executio

### Task 1.1: Provision a Foundry Hub and Project 

Using a web browser of your choice, navigate to the [Azure Portal](https://portal.azure.com).

1. In the Azure Portal, search **resource groups** and click on Resource groups.
    ![Select step 1](../../media/image1.png)

2. Select and click on the **Resource group**

    ![Select RG](../../media/image2.png)

3.  In the search field enter `foundry` and select `foundry-iq-lab`.

    ![Creating Foundry Project](../../media/image3.png)


4. Click on **Go to Foundry portal** to navigate to the Foundry project.

    ![Step 6.png](../../media/image6.png)

> ⚠️ **Popup Notice:** If the screen displays **"The AI App and Agent Factory"**, please click on **Sign in to get started** to proceed.

6. Click on **Build** to create agents, deploy models, and build workflows.

> **Note:** Make sure the **New Foundry** toggle is turned On.
>
> This setting is required to use the latest Foundry portal UI.

![Step 7 Image](../../media/image7.png)



### Task 1.2: Deploy LLM and embedding models

 In this task, you will deploy a reasoning model and an embedding model in Foundry.

1. On the Microsoft Foundry page, click on **Models**, then click on **Deploy base models**.

    ![Select Models](../../media/image8.png)

2. Search for **gpt-4o** then click on **gpt-4o**.

    ![Deploy gpt-4o](../../media/image9.png)

3. Click on the **Deploy** dropdown and select **Default settings**.

    ![Deploy model](../../media/image11.png)

    - Note: If **Select a project to deploy GPT-4o** pop-up appears, in the **Available Regions** dropdown, select the region where Foundry is deployed. To identify the correct region, navigate back to your **Azure resource** and check its **Location**,this will be your **region**. Then, in the **Project** dropdown, select the **available project**.

4. Once the model is deployed, open the model **playground**.
   
   ![View Deployed model](../../media/image97.png)

5. Click on **Details** tab to view the **key**, **endpoint**, and **other model information**.

   ![View model information](../../media/image98.png)

6. Again navigate to **Models** section to deploy embedding model, then click on **Deploy base models**.

    ![Select Models](../../media/image8.png)

7. Search **text-embedding-ada** then click on **text-embedding-ada-002**.

    ![Step 5.png](../../media/image12.png)

8. Click on the **Deploy** dropdown and select **Default settings**.

    ![Step 6.png](../../media/image13.png)





### What We Learned

- How to access the Azure Portal and navigate to the Foundry portal.
- How to deploy LLM and embedding models in Foundry using default settings.

### Next Exercise

In the next exercise, we will learn how to integrate enterprise knowledge using Foundry IQ, including setting up indexed sources for unstructured files and connecting to Microsoft Fabric Lakehouse for real-time structured data retrieval.
