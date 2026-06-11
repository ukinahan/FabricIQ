# Run Guide for `setup.ps1` and `fabric-capacity.bicep`

This guide explains:

1. How to run the setup locally using PowerShell
2. How to run the setup using Azure Cloud Shell
3. What the PowerShell script does internally
4. What the Bicep template deploys
5. Common prompts, validations, and troubleshooting steps

---

# What the Solution Does

The setup workflow performs the following operations:

1. Validates Azure CLI installation and login status
2. Validates Azure subscription access
3. Lets the user select or create a Resource Group
4. Lets the user select or create a Fabric Capacity
5. Deploys the Fabric Capacity using `fabric-capacity.bicep`
6. Downloads ontology and notebook lab assets automatically

---

# Quick Note on `.env` vs `.env.example`

- `.env.example` is a template file checked into source control. It shows all supported keys and safe defaults/placeholders.
- `.env` is your local runtime config file. `setup.ps1` reads this file at execution time.
- Copy once, then edit:

```powershell
Copy-Item .env.example .env
```

- Required values are the `BLOB_*` URLs.
- Other keys are optional tuning values (location/SKU, capacity template file, output paths, blob patterns, retry settings).

---

# Local Machine Setup (PowerShell)

This section explains the complete process for running the setup from a local Windows machine using PowerShell.

---

## Prerequisites for Local Machine

Before starting, make sure the following are installed and configured on your system:

- PowerShell 7+ (recommended)
- Azure CLI
- Git
- Internet access
- Azure subscription with required permissions

---

## Step 1 — Open PowerShell

Open:

- Windows PowerShell
OR
- PowerShell 7

It is recommended to run PowerShell as Administrator.
>
> ![alt text](image-1.png)

---

## Step 2 — Login to Azure

Run:

```powershell
az login
```

A browser window will open asking you to sign in to Azure.

After successful login, Azure CLI will show your subscriptions.

>
> *![alt text](image-2.png)*

---

## Step 3 — Clone the Repository

Run:

```powershell
git clone <your-repo-url>
```

Example:

```powershell
git clone https://github.com/<org>/<repo>.git
```
>
> *![alt text](image-4.png)*

---

## Step 4 — Navigate to the Script Folder

Move to the folder containing `setup.ps1`.

Example:

```powershell
cd Lab/templates
```
>
> *![alt text](image-8.png)*

---

## Step 5 — Allow Script Execution (If Required)

If PowerShell blocks the script, run:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

This only affects the current PowerShell session.
---

## Step 6 — Configure `.env`

Create a local `.env` file from the example in the same folder (`Lab/templates`):

```powershell
Copy-Item .env.example .env
```

Open `.env` and set the required blob URLs and any optional sensitive values (for example admin UPNs or custom output paths).

---

## Step 7 — Run the Script

Run:

```powershell
./setup.ps1
```

Optional parameters:

```powershell
./setup.ps1 -DefaultLocation eastus -DefaultSku F2
```

>
> *![alt text](image-9.png)*

---

## Step 7 — Interactive Prompts

During execution, the script may ask you to:

- Select an existing Resource Group
- Create a new Resource Group
- Select an existing Fabric Capacity
- Create a new Fabric Capacity
- Enter fallback region if deployment fails

>
> *![alt text](image-10.png)*

---

## Step 8 — Verify Downloaded Files

After successful execution, the script downloads lab assets into:

```text
C:\FabricIQLab\Notebooks
C:\FabricIQLab\Ontology
```

Verify files:

```powershell
Get-ChildItem C:\FabricIQLab\Notebooks
Get-ChildItem C:\FabricIQLab\Ontology
```


---

# Azure Cloud Shell Setup (PowerShell)

This section explains the complete process for running the setup using Azure Cloud Shell.

---

## Important Recommendation for Cloud Shell Users

If users want to visually verify the downloaded Ontology and Notebook files after execution, it is recommended to use an Azure Virtual Machine (VM) instead of standard Cloud Shell.

A VM provides:

- Full desktop/file explorer access
- Easier file validation
- Easier screenshot capture
- Better visibility of downloaded assets
- Without VM the file deployment will fail in Cloud Shell

---

## Prerequisites for Azure Cloud Shell

Before starting, make sure you have:

- Access to Azure Portal
- Azure subscription with required permissions
- Internet access
- Repository access

---

## Step 1 — Open Azure Portal

Go to:

```text
https://portal.azure.com
```

Sign in with your Azure account.

## Step 2 — Open Cloud Shell

In the Azure Portal top navigation bar, click the **Cloud Shell** icon.

>
> *![ ](image-11.png)*

---

## Step 3 — Select PowerShell

When Cloud Shell opens for the first time, Azure displays a dialog asking whether you want to use:

- Bash
OR
- PowerShell

Select:

```text
PowerShell
```
>
> *![alt text](image-12.png)*

---

## Step 4 — Mount Storage Account

Cloud Shell requires persistent storage.

Azure will ask you to:

1. Select Subscription
2. Select or Create Resource Group
3. Select or Create Storage Account
4. Select or Create File Share
5. Click Apply

This creates persistent storage for Cloud Shell files.

> *![alt text](image-13.png)*
> *![alt text](image-15.png)*
> *![alt text](image-17.png)*

---

  ## Step 5 — Clone the Repository

  Inside Cloud Shell, run:

  ```powershell
  git clone --branch FabricIQ-Automation --single-branch https://github.com/TechExperiences/Microsoft-Fabric-and-Foundry-IQ-v2.git
  ```

  Example:

  ```powershell
  git clone https://github.com/<org>/<repo>.git
  ```

  Then move into the repository:

  ```powershell
  cd Microsoft-Fabric-and-Foundry-IQ-v2
  cd Lab/templates
  ```
  >
  > *![alt text](image-19.png)*

  ---

  ## Step 6 — Configure `.env`

  Create a local `.env` file in `Lab/templates`:

  ```powershell
  cp .env.example .env
  ```

  Update `.env` with required blob URLs and optional deployment values.

  ---

  ## Step 7 — Run the Script

  Run:

  ```powershell
  ./setup.ps1
  ```

  Optional parameters:

  ```powershell
  ./setup.ps1 -DefaultLocation eastus -DefaultSku F2
  ```

  ## Step 8 — Interactive Prompts

  During execution, the script may ask you to:

  - Select an existing Resource Group
  - Create a new Resource Group
  - Select an existing Fabric Capacity
  - Create a new Fabric Capacity
  - Enter fallback region if deployment fails

  > *![alt text](image-20.png)*

  ---

  ## Step 9 — Verify Deployment

  Check Fabric capacities:

  ```powershell
  az resource list --resource-type "Microsoft.Fabric/capacities" -o table
  ```

  # What You Will See During Execution

  The script is interactive and guides the user throughout the deployment.

  Common prompts include:

  - Resource Group selection
  - Fabric Capacity selection
  - Region selection
  - Retry prompts for unsupported regions
  - Existing capacity reuse options

  ---

  # Line-by-Line Walkthrough of `setup.ps1`

  This section explains the PowerShell script in execution order.

  ---

  ## 1) Parameters

  ```powershell
  param(
      [string] $DefaultLocation = "eastus",
      [string] $DefaultSku = "F2"
  )
  ```

  Purpose:

  - Defines default deployment region
  - Defines default Fabric SKU

  ---

  ## 2) Global Error Handling

  ```powershell
  $ErrorActionPreference = "Stop"
  ```

  Purpose:

  - Stops execution immediately on errors

  ---

  ## 3) Script-Level Variables

  ```powershell
  $script:SubscriptionId = ""
  $script:SubscriptionName = ""
  ```

  Purpose:

  - Stores active Azure subscription details

  ---

  ## 4) Azure CLI Compatibility Handling

  ```powershell
  if (Get-Variable -Name PSNativeCommandUseErrorActionPreference -ErrorAction SilentlyContinue) {
      $PSNativeCommandUseErrorActionPreference = $false
  }
  ```

  Purpose:

  - Prevents unexpected Azure CLI native command failures

  ---

  ## 5) `New-AccessErrorMessage`

  Purpose:

  - Generates readable Azure permission errors

  The function explains:

  - Missing permissions
  - Required Azure roles
  - Subscription information

  ---

  ## 6) `Test-AzCli`

  Purpose:

  - Verifies Azure CLI installation
  - Verifies login status
  - Verifies active subscription status

  The function also:

  - Detects disabled subscriptions
  - Switches to another enabled subscription if available

  ---

  ## 7) `Test-SubscriptionAccess`

  Purpose:

  - Validates access to:
    - Resource Groups
    - Fabric Capacities

  Stops execution if permissions are insufficient.

  ---

  ## 8) `Get-ChoiceIndex`

  Purpose:

  - Handles menu-based numeric input safely

  Features:

  - Default values
  - Input validation
  - Safe fallback handling

  ---

  ## 9) `New-FabricCapacityName`

  Purpose:

  - Generates globally unique Fabric Capacity names

  The function:

  - Cleans invalid characters
  - Uses timestamps
  - Adds random numeric suffixes

  ---

  ## 10) `Get-ResourceGroups`

  Purpose:

  - Retrieves all Resource Groups in the subscription

  Uses:

  ```powershell
  az group list
  ```

  ---

  ## 11) `Get-AllFabricCapacities`

  Purpose:

  - Retrieves all Fabric Capacities from the subscription

  Uses:

  ```powershell
  az resource list --resource-type Microsoft.Fabric/capacities
  ```

  ---

  ## 12) `Get-FabricCapacities`

  Purpose:

  - Retrieves capacities within a specific Resource Group

  ---

  ## 13) `Select-OrCreateResourceGroup`

  Purpose:

  - Lets the user:
    - Select an existing Resource Group
    - Create a new Resource Group

  The function dynamically creates menus for user selection.

  ---

  ## 14) `Deploy-FabricCapacity`

  Purpose:

  - Main deployment logic

  Capabilities:

  - Reuse existing capacities
  - Create new capacities
  - Deploy Bicep templates
  - Handle deployment retries
  - Handle unsupported regions
  - Handle quota issues

  The deployment uses:

  ```powershell
  az deployment group create
  ```

  ---

  ## 15) Retry Logic

  Purpose:

  Handles failures such as:

  - Region not supported
  - Capacity already exists
  - SKU unavailable
  - Quota failures

  The script automatically retries deployment after user input.

  ---

  ## 16) Deployment Validation

  After deployment:

  - The script verifies that the Fabric Capacity exists
  - Retrieves deployment details
  - Confirms successful deployment

  ---

  ## 17) `Download-LabAssets`

  Purpose:

  Downloads:

  - Notebooks
  - Ontology files
  - Supporting assets

  Creates folders:

  ```text
  C:\FabricIQLab\Notebooks
  C:\FabricIQLab\Ontology
  ```

  Includes:

  - Retry logic
  - Automatic folder creation
  - Download validation

  ---

  ## 18) Main Execution Flow

  Execution order:

  1. Validate Azure CLI
  2. Validate subscription access
  3. Load Resource Groups
  4. Load Fabric Capacities
  5. Select/Create Resource Group
  6. Select/Create Fabric Capacity
  7. Deploy Bicep template
  8. Download lab assets
  9. Finish setup

  ---

  # Line-by-Line Walkthrough of `fabric-capacity.bicep`

  This Bicep file defines the Azure Fabric Capacity deployment.

  ---

  ## 1) Target Scope

  ```bicep
  targetScope = 'resourceGroup'
  ```

  Purpose:

  - Deploys resources at Resource Group scope

  ---

  ## 2) `capacityName`

  ```bicep
  param capacityName string
  ```

  Purpose:

  - Defines Fabric Capacity resource name

  ---

  ## 3) `capacityLocation`

  ```bicep
  param capacityLocation string
  ```

  Purpose:

  - Defines Azure deployment region

  ---

  ## 4) `skuName`

  ```bicep
  param skuName string = 'F2'
  ```

  Purpose:

  - Defines Fabric SKU size

  Examples:

  - F2
  - F4
  - F8

  ---

  ## 5) `administrators`

  ```bicep
  param administrators array = []
  ```

  Purpose:

  - Defines Fabric administrators

  The PowerShell script passes the signed-in user automatically.

  ---

  ## 6) Fabric Capacity Resource

  ```bicep
  resource fabricCapacity 'Microsoft.Fabric/capacities@2023-11-01' = {
    name: capacityName
    location: capacityLocation
    sku: {
      name: skuName
      tier: 'Fabric'
    }
    properties: {
      administration: {
        members: administrators
      }
    }
  }
  ```

  Purpose:

  Creates the actual Microsoft Fabric Capacity resource.

  ---

  ## 7) Output

  ```bicep
  output fabricCapacityId string = fabricCapacity.id
  ```

  Purpose:

  - Returns deployed Fabric Capacity Resource ID

  ---

  # Common Issues and Troubleshooting

  ---

  ## Azure CLI Not Logged In

  Run:

  ```powershell
  az login
  ```

  ---

  ## Permission Errors

  Examples:

  - AuthorizationFailed
  - PermissionDenied
  - LinkedAuthorizationFailed

  Cause:

  - Missing Contributor or Owner permissions

  ---

  ## Unsupported Region or SKU

  Examples:

  - SkuNotAvailable
  - quota errors
  - OperationNotAllowed

  Solution:

  - Try another Azure region

  ---

  ## No Enabled Subscription

  Cause:

  - Azure account has no active subscription

  Solution:

  - Switch to another subscription

  ---

  # Verification Commands

  ---

  ## Check Active Subscription

  ```powershell
  az account show -o json
  ```

  ---

  ## List Resource Groups

  ```powershell
  az group list -o table
  ```

  ---

  ## List Fabric Capacities

  ```powershell
  az resource list --resource-type "Microsoft.Fabric/capacities" -o table
  ```

  ---

  # Final Notes

  The setup workflow is designed to:

  - Support both existing and new Azure environments
  - Automate Fabric Capacity deployment
  - Automate ontology and notebook downloads
  - Handle deployment retries safely
  - Simplify onboarding for lab users

  The PowerShell script provides the deployment orchestration, while the Bicep template defines the actual Fabric infrastructure resources.
