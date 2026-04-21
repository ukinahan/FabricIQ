## Configure Microsoft Work IQ CLI

## Summary

This demo focuses on setting up and using the GitHub Copilot CLI with Microsoft Work IQ plugins. It covers installing the required plugins, authenticating through the CLI, and enabling tool integration.

Once configured, the agent interacts with the Work IQ tools to retrieve upcoming meetings, demonstrating how tool-calling works directly within the CLI environment.

### Task 2.1: Install and Configure Microsoft Work IQ CLI

1. Open a terminal, run `node --version` and then `npm --version` to confirm that Node.js is installed.

    ![Select step 1](../media/image13.png) 
    
2. Enter **copilot** and click **Enter** button 

    ![Select step 2](../media/image14.png)

3. Type your **username or email id**, then click on **Next**.

    ![Select step 3](../media/image15.png)

4. Type your **password**, then click on **Next**.

    ![Select step 3](../media/image16.png)

>**Note:** If the pop-up to enter your email ID and password does not appear, close all tabs, pop-up should appear.

6. Review the **GitHub Copilot CLI**

    ![Select step 3](../media/image17.png)

7. Enter the following commands one by one, pressing **Enter** after each command, then review response.
```bash
/plugin marketplace add github/copilot-plugins
/plugin install workiq@copilot-plugins

/plugin install microsoft-365-agents-toolkit@work-iq
/plugin install workiq-productivity@work-iq
```
![Select step 3](../media/image18.png)


## Task 2.1: Start use the plugin

1. Enter prompt  `What are my upcoming meetings today?`, then press **Enter**.

    ![Select step 1](../media/image19.png) 
    
2. Press **Enter** to use the work iq tool

    ![Select step 2](../media/image20.png)

3. Review the **response**

    ![Select step 3](../media/image21.png)


### What We Learned
- How to install and configure the Microsoft Work IQ CLI using Copilot CLI, including verifying Node.js and completing authentication.
- How to add and install required Work IQ plugins to enable productivity and Microsoft 365 agent capabilities.
- How to activate and use Work IQ tools from the CLI to interact with calendar data.
- How to trigger tool-calling using natural language prompts to retrieve upcoming meetings and validate responses.


### Next Exercise

In the next exercise, we will review how the approved inventory transfer actions are executed within the workflow and observe how the system tracks the in-progress status of stock movements across stores.

