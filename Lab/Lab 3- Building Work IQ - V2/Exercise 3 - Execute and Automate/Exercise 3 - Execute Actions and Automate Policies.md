## Inventory Optimization Review – Execution Walkthrough

## Summary

This exercise highlights stockout risks are identified across stores, followed by an Inventory Optimization Review where transfer decisions are finalized and inventory movements are initiated, with the current status tracked as in progress.

### Task 3.1 Validate the workflow for executing inventory transfer actions

**Note:** This section demonstrates how individual agents are invoked and how they operate.
Note: Before validating the workflow, test the individual agents and approve the tools. Tool approval cannot be completed within the workflow preview and may result in errors. Also, this feature is currently in preview.

1. Navigate to Workflow, then click on **Preview**.

![Step 1.png](../media/image69.png)

2. Enter prompt `What actions were taken after the Inventory Optimization Review call with Ashley, and what is the current status?` then click on **Send button**.

  ![Step 1.png](../media/image24.png)

3. The **response** of the agents can be seen on the right side (See image pointer/box 1). You can also see the **called Agents** during the process on the right side and in the workflow (See image pointers/boxes 2 and 3).

> It might take few seconds to get response.

> The response identifies products at risk of stockout across stores and outlines the approved inter-store transfer actions, along with the current in-progress status of inventory movement.

  ![Step 3.png](../media/image25.png)


### What We Learned
- Inventory transfer decisions were finalized during the Inventory Optimization Review.
- Specific product-store mappings were approved for inter-store redistribution.
- Execution status confirms that approved transfers are currently in progress.
