# Exercise 1: Creating Fabric Lakehouse for Foundry IQ
A dedicated **Microsoft Fabric** workspace is established to serve as the centralized foundation for all **Fabric IQ** capabilities, enabling seamless integration of data, analytics, and AI-driven insights. **Lakehouse** will created in Fabric workspace to build  **Foundry IQ** agent.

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

    ![MouseoverUploadFiles](../../media/MouseoverUploadFiles.png)

9. **Click** folder icon at right side to open and choose file path.

    ![ClickFolder](../../media/ClickFolder.png)

10. To browse the files from your virtual machine, open File Explorer. Click on the address bar, type the path `C:\FabricIQLab\ReturnPolicy`.

    ![ReturnPolicyFolder](../../media/ReturnPolicyFolder.png)

11. Select **retail_ontology_package.iq** file and click **Upload**

    > Select return policy file/s and upload

12. Now, the **Files** section of the Lakehosue will how both files.