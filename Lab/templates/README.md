# WorkIQ Templates - Developer README

This folder contains:

- `deploy.ps1` - main deployment and setup orchestration
- `create_users.ps1` - Microsoft Entra user/role provisioning helper
- `main.bicep` - Azure AI Foundry hub/project infrastructure template
- `.env.example` - template config file
- `.env` - local runtime config file

## `.env` vs `.env.example`

- `.env.example` is a safe template committed to source control.
- `.env` is the file read by the scripts at runtime.
- Create `.env` from `.env.example` in this folder:

```powershell
cd Lab\templates
Copy-Item .env.example .env
```

- Keep blob URL keys as your real values.
- All other keys are optional parameters with defaults and can be changed as needed.

## What `deploy.ps1` does

`deploy.ps1`:

1. Loads `.env`.
2. Validates Azure CLI login and subscription.
3. Lets you select a resource group.
4. Deploys `main.bicep` (Foundry hub + project).
5. Deploys OpenAI model deployment in the Foundry hub.
6. Downloads notebook and ontology assets from blob URLs to local paths.
7. Optionally invokes `create_users.ps1` to create users and assign Foundry roles.

## What `create_users.ps1` does

`create_users.ps1`:

1. Loads `.env` (optional fallback when params are not passed).
2. Ensures Azure + Microsoft Graph login/token availability.
3. Creates or updates three lab users.
4. Sets manager relationships.
5. Assigns Foundry roles on hub and project scopes.

It can be run directly, or called by `deploy.ps1`.

## What `main.bicep` does

`main.bicep` deploys:

- `Microsoft.CognitiveServices/accounts` (Foundry hub)
- `Microsoft.CognitiveServices/accounts/projects` (Foundry project)

It outputs:

- `aiFoundryName`
- `aiFoundryProjectName`
- `aiFoundryEndpoint`

## Required blob URL keys

These must be set in `.env`:

- `BLOB_NOTEBOOK_GENERATE_LAKEHOUSE_DATA`
- `BLOB_ONTOLOGY_ACCELERATOR_WHL`
- `BLOB_ONTOLOGY_RETAIL_PACKAGE_ZIP`
- `BLOB_ONTOLOGY_ZAVA_RETURN_POLICY_DOCX`

## Run commands

Run full setup:

```powershell
cd Lab\templates
.\deploy.ps1
```

Run user provisioning only:

```powershell
.\create_users.ps1 -ResourceGroup "<rg>" -FoundryHubName "<hub>" -FoundryProjectName "<project>"
```

## Notes

- Blob URL functionality is unchanged; values are still sourced from `.env`.
- Scripts now support env-based parameter overrides for nearly all operational settings.
