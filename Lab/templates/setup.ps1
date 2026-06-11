param(
    [string]$ResourceGroup = "",
    [string]$RGLocation    = ""
)

function Load-DotEnv {
    param([Parameter(Mandatory = $true)][string]$Path)

    if (-not (Test-Path -LiteralPath $Path)) {
        throw ".env file not found at '$Path'. Copy '.env.example' to '.env' and set all required values."
    }

    Get-Content -LiteralPath $Path | ForEach-Object {
        $line = $_.Trim()
        if ([string]::IsNullOrWhiteSpace($line) -or $line.StartsWith("#")) {
            return
        }

        $delimiterIndex = $line.IndexOf("=")
        if ($delimiterIndex -lt 1) {
            return
        }

        $key = $line.Substring(0, $delimiterIndex).Trim()
        $value = $line.Substring($delimiterIndex + 1).Trim()

        if (($value.StartsWith('"') -and $value.EndsWith('"')) -or ($value.StartsWith("'") -and $value.EndsWith("'"))) {
            $value = $value.Substring(1, $value.Length - 2)
        }

        Set-Item -Path "Env:$key" -Value $value
    }
}

function Get-RequiredEnvValue {
    param([Parameter(Mandatory = $true)][string]$Name)

    $value = [Environment]::GetEnvironmentVariable($Name)
    if ([string]::IsNullOrWhiteSpace($value)) {
        throw "Missing required .env value: $Name"
    }
    return $value
}

function Get-EnvValueOrDefault {
    param(
        [Parameter(Mandatory = $true)][string]$Name,
        [Parameter(Mandatory = $true)][string]$DefaultValue
    )

    $value = [Environment]::GetEnvironmentVariable($Name)
    if ([string]::IsNullOrWhiteSpace($value)) {
        return $DefaultValue
    }
    return $value
}

function Get-EnvIntOrDefault {
    param(
        [Parameter(Mandatory = $true)][string]$Name,
        [Parameter(Mandatory = $true)][int]$DefaultValue
    )

    $raw = [Environment]::GetEnvironmentVariable($Name)
    if ([string]::IsNullOrWhiteSpace($raw)) {
        return $DefaultValue
    }

    $parsed = 0
    if ([int]::TryParse($raw, [ref]$parsed)) {
        return $parsed
    }
    throw "Invalid integer value for $Name in .env: '$raw'"
}

function Get-EnvListOrDefault {
    param(
        [Parameter(Mandatory = $true)][string]$Name,
        [Parameter(Mandatory = $true)][string[]]$DefaultValues
    )

    $raw = [Environment]::GetEnvironmentVariable($Name)
    if ([string]::IsNullOrWhiteSpace($raw)) {
        return $DefaultValues
    }

    $values = $raw.Split(",") | ForEach-Object { $_.Trim() } | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }
    if ($values.Count -eq 0) {
        return $DefaultValues
    }

    return $values
}

$envPath = Join-Path $PSScriptRoot ".env"
Load-DotEnv -Path $envPath

$SourceReturnPolicyUrl = Get-RequiredEnvValue -Name "BLOB_SOURCE_RETURN_POLICY_URL"
$SourceProductCatalogUrl = Get-RequiredEnvValue -Name "BLOB_SOURCE_PRODUCT_CATALOG_URL"
$CosmosAccountEndpointTemplate = Get-RequiredEnvValue -Name "COSMOS_ACCOUNT_ENDPOINT_TEMPLATE"
$SearchServiceEndpointTemplate = Get-RequiredEnvValue -Name "SEARCH_SERVICE_ENDPOINT_TEMPLATE"
$AzureSearchApiVersion = Get-RequiredEnvValue -Name "AZURE_SEARCH_API_VERSION"

$ARM_TEMPLATE = Get-EnvValueOrDefault -Name "ARM_TEMPLATE_PATH" -DefaultValue "./main_template.json"
$ArmTemplateLabel = [System.IO.Path]::GetFileName($ARM_TEMPLATE)

$DefaultResourceGroupLocation = Get-EnvValueOrDefault -Name "RESOURCE_GROUP_LOCATION" -DefaultValue "eastus"
if ([string]::IsNullOrWhiteSpace($RGLocation)) {
    $RGLocation = $DefaultResourceGroupLocation
}

$AutoResourceGroupPrefix = Get-EnvValueOrDefault -Name "AUTO_RESOURCE_GROUP_PREFIX" -DefaultValue "rg-fabriciqlab-"
$AutoResourceGroupRandomMax = Get-EnvIntOrDefault -Name "AUTO_RESOURCE_GROUP_RANDOM_MAX" -DefaultValue 9999

$ReturnPolicyTempFileName = Get-EnvValueOrDefault -Name "RETURN_POLICY_TEMP_FILE_NAME" -DefaultValue "returnpolicy.docx"
$ReturnPolicyContainerName = Get-EnvValueOrDefault -Name "TARGET_RETURN_POLICY_CONTAINER_NAME" -DefaultValue "returnpolicy"
$ReturnPolicyBlobName = Get-EnvValueOrDefault -Name "TARGET_RETURN_POLICY_BLOB_NAME" -DefaultValue "Zava Black Friday Return Policy.docx"

$ProductCatalogTempFileName = Get-EnvValueOrDefault -Name "PRODUCT_CATALOG_TEMP_FILE_NAME" -DefaultValue "product-catalog.csv"
$CosmosRestApiVersion = Get-EnvValueOrDefault -Name "COSMOS_REST_API_VERSION" -DefaultValue "2018-12-31"

$SearchIndexName = Get-EnvValueOrDefault -Name "SEARCH_INDEX_NAME" -DefaultValue "product-catalog-index"
$SearchDatasourceName = Get-EnvValueOrDefault -Name "SEARCH_DATASOURCE_NAME" -DefaultValue "product-catalog-datasource"
$SearchIndexerName = Get-EnvValueOrDefault -Name "SEARCH_INDEXER_NAME" -DefaultValue "product-catalog-indexer"
$SearchIndexerScheduleInterval = Get-EnvValueOrDefault -Name "SEARCH_INDEXER_SCHEDULE_INTERVAL" -DefaultValue "PT24H"
$SearchSemanticConfigurationName = Get-EnvValueOrDefault -Name "SEARCH_SEMANTIC_CONFIGURATION_NAME" -DefaultValue "product-catalog"
$SearchSemanticTitleField = Get-EnvValueOrDefault -Name "SEARCH_SEMANTIC_TITLE_FIELD" -DefaultValue "Category"
$SearchSemanticContentFields = Get-EnvListOrDefault -Name "SEARCH_SEMANTIC_CONTENT_FIELDS" -DefaultValues @("ProductId", "ProductName", "Category")
$SearchSemanticKeywordFields = Get-EnvListOrDefault -Name "SEARCH_SEMANTIC_KEYWORD_FIELDS" -DefaultValues @("Brand", "Subcategory")
$IndexerStatusWaitSeconds = Get-EnvIntOrDefault -Name "INDEXER_STATUS_WAIT_SECONDS" -DefaultValue 15

$LocalNotebookPath = Get-EnvValueOrDefault -Name "LOCAL_NOTEBOOK_PATH" -DefaultValue "C:\FabricIQLab\Notebooks"
$LocalOntologyPath = Get-EnvValueOrDefault -Name "LOCAL_ONTOLOGY_PATH" -DefaultValue "C:\FabricIQLab\Ontology"

$NotebookCreateOntologyFileName = Get-EnvValueOrDefault -Name "NOTEBOOK_CREATE_ONTOLOGY_FILE_NAME" -DefaultValue "Create Ontology from Package.ipynb"
$NotebookGenerateOntologyDataFileName = Get-EnvValueOrDefault -Name "NOTEBOOK_GENERATE_ONTOLOGY_DATA_FILE_NAME" -DefaultValue "Generate Ontology Data.ipynb"
$OntologyAcceleratorFileName = Get-EnvValueOrDefault -Name "ONTOLOGY_ACCELERATOR_FILE_NAME" -DefaultValue "fabriciq_ontology_accelerator-0.1.0-py3-none-any.whl"
$OntologyRetailPackageFileName = Get-EnvValueOrDefault -Name "ONTOLOGY_RETAIL_PACKAGE_FILE_NAME" -DefaultValue "retail_ontology_package.iq.zip"
$OntologyReturnPolicyFileName = Get-EnvValueOrDefault -Name "ONTOLOGY_RETURN_POLICY_FILE_NAME" -DefaultValue "Zava Black Friday Return Policy.docx"

$ArmParameterMap = [ordered]@{
    "aiLocation" = (Get-EnvValueOrDefault -Name "ARM_AI_LOCATION" -DefaultValue "eastus")
    "cosmosLocation" = (Get-EnvValueOrDefault -Name "ARM_COSMOS_LOCATION" -DefaultValue "eastus2")
    "storageAccountPrefix" = (Get-EnvValueOrDefault -Name "ARM_STORAGE_ACCOUNT_PREFIX" -DefaultValue "stfiqlab")
    "searchServicePrefix" = (Get-EnvValueOrDefault -Name "ARM_SEARCH_SERVICE_PREFIX" -DefaultValue "srch-foundry-iq-lab-")
    "cosmosAccountPrefix" = (Get-EnvValueOrDefault -Name "ARM_COSMOS_ACCOUNT_PREFIX" -DefaultValue "cosmos-foundry-iq-lab-")
    "aiFoundryPrefix" = (Get-EnvValueOrDefault -Name "ARM_AI_FOUNDRY_PREFIX" -DefaultValue "foundry-iq-lab-")
    "aiFoundryProjectPrefix" = (Get-EnvValueOrDefault -Name "ARM_AI_FOUNDRY_PROJECT_PREFIX" -DefaultValue "proj-foundry-iq-lab-")
    "storageSkuName" = (Get-EnvValueOrDefault -Name "ARM_STORAGE_SKU_NAME" -DefaultValue "Standard_LRS")
    "storageKind" = (Get-EnvValueOrDefault -Name "ARM_STORAGE_KIND" -DefaultValue "StorageV2")
    "storageIsHnsEnabled" = (Get-EnvValueOrDefault -Name "ARM_STORAGE_IS_HNS_ENABLED" -DefaultValue "true")
    "storageAllowBlobPublicAccess" = (Get-EnvValueOrDefault -Name "ARM_STORAGE_ALLOW_BLOB_PUBLIC_ACCESS" -DefaultValue "false")
    "storageMinimumTlsVersion" = (Get-EnvValueOrDefault -Name "ARM_STORAGE_MINIMUM_TLS_VERSION" -DefaultValue "TLS1_2")
    "storagePrimaryContainerName" = (Get-EnvValueOrDefault -Name "ARM_STORAGE_PRIMARY_CONTAINER_NAME" -DefaultValue "fabriciqlabdata")
    "storageReturnPolicyContainerName" = (Get-EnvValueOrDefault -Name "ARM_STORAGE_RETURN_POLICY_CONTAINER_NAME" -DefaultValue "returnpolicy")
    "storageContainerPublicAccess" = (Get-EnvValueOrDefault -Name "ARM_STORAGE_CONTAINER_PUBLIC_ACCESS" -DefaultValue "None")
    "searchSkuName" = (Get-EnvValueOrDefault -Name "ARM_SEARCH_SKU_NAME" -DefaultValue "basic")
    "searchReplicaCount" = (Get-EnvValueOrDefault -Name "ARM_SEARCH_REPLICA_COUNT" -DefaultValue "1")
    "searchPartitionCount" = (Get-EnvValueOrDefault -Name "ARM_SEARCH_PARTITION_COUNT" -DefaultValue "1")
    "searchHostingMode" = (Get-EnvValueOrDefault -Name "ARM_SEARCH_HOSTING_MODE" -DefaultValue "default")
    "searchPublicNetworkAccess" = (Get-EnvValueOrDefault -Name "ARM_SEARCH_PUBLIC_NETWORK_ACCESS" -DefaultValue "enabled")
    "cosmosKind" = (Get-EnvValueOrDefault -Name "ARM_COSMOS_KIND" -DefaultValue "GlobalDocumentDB")
    "cosmosDatabaseAccountOfferType" = (Get-EnvValueOrDefault -Name "ARM_COSMOS_DATABASE_ACCOUNT_OFFER_TYPE" -DefaultValue "Standard")
    "cosmosDefaultConsistencyLevel" = (Get-EnvValueOrDefault -Name "ARM_COSMOS_DEFAULT_CONSISTENCY_LEVEL" -DefaultValue "Session")
    "cosmosIsZoneRedundant" = (Get-EnvValueOrDefault -Name "ARM_COSMOS_IS_ZONE_REDUNDANT" -DefaultValue "false")
    "cosmosEnableAutomaticFailover" = (Get-EnvValueOrDefault -Name "ARM_COSMOS_ENABLE_AUTOMATIC_FAILOVER" -DefaultValue "false")
    "cosmosEnableMultipleWriteLocations" = (Get-EnvValueOrDefault -Name "ARM_COSMOS_ENABLE_MULTIPLE_WRITE_LOCATIONS" -DefaultValue "false")
    "cosmosDisableLocalAuth" = (Get-EnvValueOrDefault -Name "ARM_COSMOS_DISABLE_LOCAL_AUTH" -DefaultValue "false")
    "cosmosEnableServerless" = (Get-EnvValueOrDefault -Name "ARM_COSMOS_ENABLE_SERVERLESS" -DefaultValue "true")
    "cosmosDatabaseName" = (Get-EnvValueOrDefault -Name "ARM_COSMOS_DATABASE_NAME" -DefaultValue "ProductCatalogDB")
    "cosmosContainerName" = (Get-EnvValueOrDefault -Name "ARM_COSMOS_CONTAINER_NAME" -DefaultValue "ProductCatalog")
    "cosmosPartitionKeyPath" = (Get-EnvValueOrDefault -Name "ARM_COSMOS_PARTITION_KEY_PATH" -DefaultValue "/id")
    "cosmosIndexingMode" = (Get-EnvValueOrDefault -Name "ARM_COSMOS_INDEXING_MODE" -DefaultValue "consistent")
    "cosmosIndexingAutomatic" = (Get-EnvValueOrDefault -Name "ARM_COSMOS_INDEXING_AUTOMATIC" -DefaultValue "true")
    "cosmosIndexingIncludedPath" = (Get-EnvValueOrDefault -Name "ARM_COSMOS_INDEXING_INCLUDED_PATH" -DefaultValue "/*")
    "cosmosIndexingExcludedPath" = (Get-EnvValueOrDefault -Name "ARM_COSMOS_INDEXING_EXCLUDED_PATH" -DefaultValue "/\"_etag\"/?")
    "aiFoundryKind" = (Get-EnvValueOrDefault -Name "ARM_AI_FOUNDRY_KIND" -DefaultValue "AIServices")
    "aiFoundrySkuName" = (Get-EnvValueOrDefault -Name "ARM_AI_FOUNDRY_SKU_NAME" -DefaultValue "S0")
    "aiFoundryIdentityType" = (Get-EnvValueOrDefault -Name "ARM_AI_FOUNDRY_IDENTITY_TYPE" -DefaultValue "SystemAssigned")
    "aiFoundryPublicNetworkAccess" = (Get-EnvValueOrDefault -Name "ARM_AI_FOUNDRY_PUBLIC_NETWORK_ACCESS" -DefaultValue "Enabled")
    "aiFoundryDisableLocalAuth" = (Get-EnvValueOrDefault -Name "ARM_AI_FOUNDRY_DISABLE_LOCAL_AUTH" -DefaultValue "false")
    "aiFoundryAllowProjectManagement" = (Get-EnvValueOrDefault -Name "ARM_AI_FOUNDRY_ALLOW_PROJECT_MANAGEMENT" -DefaultValue "true")
    "aiFoundryProjectIdentityType" = (Get-EnvValueOrDefault -Name "ARM_AI_FOUNDRY_PROJECT_IDENTITY_TYPE" -DefaultValue "SystemAssigned")
}

Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  FabricIQ Lab - Azure Resource Setup  v3.0" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan

# ============================================================
# STEP 0: Verify ARM template exists locally
# ============================================================
Write-Host ""
Write-Host "[0/7] Verifying $ArmTemplateLabel..." -ForegroundColor Cyan

if (-not (Test-Path $ARM_TEMPLATE)) {
    Write-Host "[FAIL] $ArmTemplateLabel not found in current directory." -ForegroundColor Red
    Write-Host "       Place $ArmTemplateLabel alongside setup.ps1 and re-run." -ForegroundColor Red
    exit 1
}
Write-Host "[OK] $ArmTemplateLabel found" -ForegroundColor Green

# ============================================================
# STEP 1: Resolve Resource Group
# ============================================================
Write-Host ""
Write-Host "[1/7] Resolving resource group..." -ForegroundColor Cyan

if ($ResourceGroup) {
    $rgExists = az group exists --name $ResourceGroup
    if ($rgExists -eq "true") {
        Write-Host "[OK] Using existing resource group: $ResourceGroup" -ForegroundColor Green
        $RG = $ResourceGroup
    } else {
        Write-Host "     '$ResourceGroup' not found. Creating in $RGLocation..." -ForegroundColor Yellow
        az group create --name $ResourceGroup --location $RGLocation --output none
        Write-Host "[OK] Created resource group: $ResourceGroup" -ForegroundColor Green
        $RG = $ResourceGroup
    }
} else {
    $existingRGs = az group list --query "[].name" -o tsv
    $rgList = $existingRGs -split "`n" | Where-Object { $_.Trim() -ne "" }

    if ($rgList.Count -eq 0) {
        $RG = "$AutoResourceGroupPrefix$(Get-Random -Maximum $AutoResourceGroupRandomMax)"
        Write-Host "     No resource groups found. Auto-creating: $RG" -ForegroundColor Yellow
        az group create --name $RG --location $RGLocation --output none
        Write-Host "[OK] Created resource group: $RG" -ForegroundColor Green
    } elseif ($rgList.Count -eq 1) {
        $RG = $rgList[0].Trim()
        Write-Host "[OK] Using existing resource group: $RG" -ForegroundColor Green
    } else {
        Write-Host "     Multiple resource groups found:" -ForegroundColor Yellow
        for ($i = 0; $i -lt $rgList.Count; $i++) {
            Write-Host "     [$($i+1)] $($rgList[$i])"
        }
        $choice = Read-Host "     Enter number to select"
        $index  = [int]$choice - 1
        if ($index -ge 0 -and $index -lt $rgList.Count) {
            $RG = $rgList[$index].Trim()
            Write-Host "[OK] Using resource group: $RG" -ForegroundColor Green
        } else {
            Write-Host "[FAIL] Invalid selection." -ForegroundColor Red
            exit 1
        }
    }
}

# ============================================================
# STEP 2: Deploy ARM template and fetch keys
# ============================================================
Write-Host ""
Write-Host "[2/7] Deploying Azure infrastructure via $ArmTemplateLabel (3-5 mins)..." -ForegroundColor Cyan

$armParameterArgs = @()
foreach ($entry in $ArmParameterMap.GetEnumerator()) {
    $armParameterArgs += "$($entry.Key)=$($entry.Value)"
}

$deployRaw = az deployment group create `
    --resource-group $RG `
    --template-file  $ARM_TEMPLATE `
    --parameters     $armParameterArgs `
    --query          "properties.outputs" `
    -o json 2>&1

$deployOutput = $deployRaw | ConvertFrom-Json

if (-not $deployOutput) {
    Write-Host "[FAIL] ARM deployment failed." -ForegroundColor Red
    Write-Host $deployRaw -ForegroundColor Red
    exit 1
}

$STORAGE_ACCOUNT  = $deployOutput.storageAccountName.value
$SEARCH_SERVICE   = $deployOutput.searchServiceName.value
$COSMOS_ACCOUNT   = $deployOutput.cosmosAccountName.value
$COSMOS_DB        = $deployOutput.cosmosDatabaseName.value
$COSMOS_CONTAINER = $deployOutput.cosmosContainerName.value
$AI_FOUNDRY       = $deployOutput.aiFoundryName.value

Write-Host "[OK] Infrastructure deployed:" -ForegroundColor Green
Write-Host "     Storage:    $STORAGE_ACCOUNT"
Write-Host "     Search:     $SEARCH_SERVICE"
Write-Host "     Cosmos DB:  $COSMOS_ACCOUNT"
Write-Host "     AI Foundry: $AI_FOUNDRY"

# ── Fetch storage key ────────────────────────────────────────────────────────
# NOTE: No 2>&1 here. az CLI warnings go to stderr (not captured).
#       Only the actual key value goes to stdout (captured cleanly).
#       Select-Object -Last 1 picks the last output line as a safety net.
Write-Host "     Fetching storage key..." -NoNewline

$targetStorageKey = (az storage account keys list `
    --account-name   $STORAGE_ACCOUNT `
    --resource-group $RG `
    --query          "[0].value" `
    -o tsv) | Select-Object -Last 1

if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($targetStorageKey)) {
    Write-Host " [FAIL]" -ForegroundColor Red
    Write-Host "[FAIL] Could not retrieve storage key for $STORAGE_ACCOUNT" -ForegroundColor Red
    exit 1
}
$targetStorageKey = $targetStorageKey.Trim()
Write-Host " [OK]" -ForegroundColor Green

# ── Fetch Cosmos DB key ───────────────────────────────────────────────────────
Write-Host "     Fetching Cosmos DB key..." -NoNewline

$cosmosKey = (az cosmosdb keys list `
    --name           $COSMOS_ACCOUNT `
    --resource-group $RG `
    --query          "primaryMasterKey" `
    -o tsv) | Select-Object -Last 1

if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($cosmosKey)) {
    Write-Host " [FAIL]" -ForegroundColor Red
    Write-Host "[FAIL] Could not retrieve Cosmos DB key for $COSMOS_ACCOUNT" -ForegroundColor Red
    exit 1
}
$cosmosKey = $cosmosKey.Trim()
Write-Host " [OK]" -ForegroundColor Green

# ── Validate Cosmos key is proper Base64 before proceeding ───────────────────
try {
    $null = [Convert]::FromBase64String($cosmosKey)
} catch {
    Write-Host "[FAIL] Cosmos key is not valid Base64. Raw value: '$cosmosKey'" -ForegroundColor Red
    Write-Host "       This usually means az CLI output contained warnings mixed in." -ForegroundColor Red
    exit 1
}

# ── Build connection strings ─────────────────────────────────────────────────
$cosmosEndpointBase = [string]::Format($CosmosAccountEndpointTemplate, $COSMOS_ACCOUNT)
$TARGET_STORAGE_CONNSTR = "DefaultEndpointsProtocol=https;AccountName=$STORAGE_ACCOUNT;AccountKey=$targetStorageKey;EndpointSuffix=core.windows.net"
$COSMOS_CONNSTR         = "AccountEndpoint=$cosmosEndpointBase/;AccountKey=$cosmosKey;Database=$COSMOS_DB"
$COSMOS_ENDPOINT        = $cosmosEndpointBase

Write-Host "[OK] All connection strings ready" -ForegroundColor Green

# ============================================================
# STEP 3: Upload return policy document
# ============================================================
Write-Host ""
Write-Host "[3/7] Uploading return policy document..." -ForegroundColor Cyan

$tempReturn = [System.IO.Path]::Combine([System.IO.Path]::GetTempPath(), $ReturnPolicyTempFileName)

az storage blob download `
    --blob-url $SourceReturnPolicyUrl `
    --file     $tempReturn `
    --output none 2>&1 | Out-Null

if (Test-Path $tempReturn) {
    az storage blob upload `
        --connection-string $TARGET_STORAGE_CONNSTR `
        --container-name    $ReturnPolicyContainerName `
        --name              $ReturnPolicyBlobName `
        --file              $tempReturn `
        --overwrite `
        --output none 2>&1 | Out-Null

    Remove-Item $tempReturn -Force -ErrorAction SilentlyContinue

    if ($LASTEXITCODE -eq 0) {
        Write-Host "[OK] Return policy uploaded to $ReturnPolicyContainerName container" -ForegroundColor Green
    } else {
        Write-Host "[WARN] Return policy upload to target failed" -ForegroundColor Yellow
    }
} else {
    Write-Host "[WARN] Could not download return policy from source" -ForegroundColor Yellow
    Write-Host "       Expected: $ReturnPolicyContainerName/$ReturnPolicyBlobName" -ForegroundColor Yellow
}

# ============================================================
# STEP 5: Load product catalog into Cosmos DB via REST API
#
# Uses direct HTTP (Invoke-RestMethod) with HMAC-SHA256 auth.
# This is the standard Cosmos DB data-plane REST API — no az CLI per-row,
# no process launch overhead. Fast (~15 sec for 68 rows).
# ============================================================
Write-Host ""
Write-Host "[4/7] Loading product catalog into Cosmos DB..." -ForegroundColor Cyan

function Get-CosmosAuthHeader {
    param(
        [string]$Verb,
        [string]$ResourceType,
        [string]$ResourceLink,
        [string]$Date,
        [string]$MasterKey
    )
    $keyBytes     = [Convert]::FromBase64String($MasterKey)
    $payload      = "$($Verb.ToLower())`n$($ResourceType.ToLower())`n$ResourceLink`n$($Date.ToLower())`n`n"
    $payloadBytes = [System.Text.Encoding]::UTF8.GetBytes($payload)
    $hmac         = New-Object System.Security.Cryptography.HMACSHA256
    $hmac.Key     = $keyBytes
    $sig          = [Convert]::ToBase64String($hmac.ComputeHash($payloadBytes))
    return [Uri]::EscapeDataString("type=master&ver=1.0&sig=$sig")
}

$tempCsv = [System.IO.Path]::Combine([System.IO.Path]::GetTempPath(), $ProductCatalogTempFileName)

az storage blob download `
    --blob-url $SourceProductCatalogUrl `
    --file     $tempCsv `
    --output none 2>&1 | Out-Null

if (-not (Test-Path $tempCsv)) {
    Write-Host "[WARN] Could not download product-catalog.csv from source" -ForegroundColor Yellow
} else {
    $csvData       = Import-Csv $tempCsv
    $uploadedCount = 0
    $failedCount   = 0
    $skippedCount  = 0
    $totalRows     = $csvData.Count

    Write-Host "     Found $totalRows rows to insert..." -ForegroundColor Cyan

    $resourceLink = "dbs/$COSMOS_DB/colls/$COSMOS_CONTAINER"
    $docsUrl      = "$COSMOS_ENDPOINT/$resourceLink/docs"

    foreach ($row in $csvData) {
        # Build document hashtable from CSV row
        $docObj = [ordered]@{}
        $row.PSObject.Properties | ForEach-Object { $docObj[$_.Name] = $_.Value }

        # Ensure id field is always a string (Cosmos partition key must be string)
        if (-not $docObj.Contains("id") -or [string]::IsNullOrWhiteSpace($docObj["id"])) {
            $docObj["id"] = [string]$docObj["ProductId"]
        } else {
            $docObj["id"] = [string]$docObj["id"]
        }

        $partitionKeyValue = $docObj["id"]

        # Generate fresh HMAC auth token (tokens are request-specific, cannot reuse)
        $utcDate = [DateTime]::UtcNow.ToString("R")
        $authHdr = Get-CosmosAuthHeader `
            -Verb         "POST" `
            -ResourceType "docs" `
            -ResourceLink $resourceLink `
            -Date         $utcDate `
            -MasterKey    $cosmosKey

        $headers = @{
            "Authorization"                = $authHdr
            "x-ms-date"                    = $utcDate
            "x-ms-version"                 = $CosmosRestApiVersion
            "x-ms-documentdb-partitionkey" = "[`"$partitionKeyValue`"]"
            "Content-Type"                 = "application/json"
        }

        $body = $docObj | ConvertTo-Json -Compress -Depth 5

        try {
            $null = Invoke-RestMethod `
                -Uri         $docsUrl `
                -Method      POST `
                -Headers     $headers `
                -Body        $body `
                -ErrorAction Stop
            $uploadedCount++
        } catch {
            $statusCode = $_.Exception.Response.StatusCode.value__
            if ($statusCode -eq 409) {
                # Document already exists (re-run) — treat as success
                $skippedCount++
                $uploadedCount++
            } else {
                $failedCount++
                if ($failedCount -le 3) {
                    Write-Host "  [WARN] id=$partitionKeyValue HTTP $statusCode" -ForegroundColor Yellow
                }
            }
        }
    }

    Remove-Item $tempCsv -Force -ErrorAction SilentlyContinue

    Write-Host "[OK] Loaded $uploadedCount/$totalRows documents into $COSMOS_DB/$COSMOS_CONTAINER" -ForegroundColor Green
    if ($skippedCount -gt 0) {
        Write-Host "     ($skippedCount already existed — skipped as duplicates)" -ForegroundColor Cyan
    }
    if ($failedCount -gt 0) {
        Write-Host "[WARN] $failedCount documents failed" -ForegroundColor Yellow
    }
}

# ============================================================
# STEP 6: Set up AI Search index, datasource, and indexer
# ============================================================
Write-Host ""
Write-Host "[5/7] Setting up AI Search index, datasource and indexer..." -ForegroundColor Cyan

$searchKey = (az search admin-key show `
    --resource-group $RG `
    --service-name   $SEARCH_SERVICE `
    --query          "primaryKey" `
    -o tsv) | Select-Object -Last 1

if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($searchKey)) {
    Write-Host "[FAIL] Could not retrieve AI Search admin key" -ForegroundColor Red
    exit 1
}
$searchKey = $searchKey.Trim()

$searchEndpoint = [string]::Format($SearchServiceEndpointTemplate, $SEARCH_SERVICE)
$searchHeaders  = @{
    "Content-Type" = "application/json"
    "api-key"      = $searchKey
}

# ── Create Index ──────────────────────────────────────────────────────────────
Write-Host "  Creating search index..." -NoNewline

$indexBody = @{
    name   = $SearchIndexName
    fields = @(
        @{ name = "id";          type = "Edm.String"; key = $true;  searchable = $false; filterable = $true;  sortable = $true  }
        @{ name = "ProductId";   type = "Edm.String"; key = $false; searchable = $true;  filterable = $true;  sortable = $true  }
        @{ name = "ProductName"; type = "Edm.String"; key = $false; searchable = $true;  filterable = $true;  sortable = $true  }
        @{ name = "Category";    type = "Edm.String"; key = $false; searchable = $true;  filterable = $true;  sortable = $true  }
        @{ name = "Subcategory"; type = "Edm.String"; key = $false; searchable = $true;  filterable = $true;  sortable = $false }
        @{ name = "Brand";       type = "Edm.String"; key = $false; searchable = $true;  filterable = $true;  sortable = $false }
    )
    # Semantic configuration — auto-creates the "product-catalog" entry visible
    # under the Semantic configurations tab in Azure Portal.
    # Title field drives ranking relevance. Content fields are the main body
    # used for semantic re-ranking. Keyword fields boost exact matches.
    # NOTE: Azure AI Search REST API property is "semantic" (NOT "semanticSearch")
    # This single property name difference caused the 400 Bad Request on index creation.
    semantic = @{
        defaultConfiguration = $SearchSemanticConfigurationName
        configurations = @(
            @{
                name             = $SearchSemanticConfigurationName
                prioritizedFields = @{
                    titleField = @{
                        fieldName = $SearchSemanticTitleField
                    }
                    prioritizedContentFields = @($SearchSemanticContentFields | ForEach-Object { @{ fieldName = $_ } })
                    prioritizedKeywordsFields = @($SearchSemanticKeywordFields | ForEach-Object { @{ fieldName = $_ } })
                }
            }
        )
    }
} | ConvertTo-Json -Depth 10

try {
    $null = Invoke-RestMethod `
        -Uri     "$searchEndpoint/indexes?api-version=$AzureSearchApiVersion" `
        -Method  POST `
        -Headers $searchHeaders `
        -Body    $indexBody `
        -ErrorAction Stop
    Write-Host " [OK]" -ForegroundColor Green
} catch {
    if ($_.Exception.Response.StatusCode.value__ -eq 409) {
        Write-Host " [OK] already exists" -ForegroundColor Green
    } else {
        Write-Host " [WARN] $($_.Exception.Message)" -ForegroundColor Yellow
    }
}

# ── Create Datasource ─────────────────────────────────────────────────────────
Write-Host "  Creating search datasource..." -NoNewline

$dataSourceBody = @{
    name        = $SearchDatasourceName
    type        = "cosmosdb"
    credentials = @{ connectionString = $COSMOS_CONNSTR }
    container   = @{ name = $COSMOS_CONTAINER; query = $null }
    dataChangeDetectionPolicy = @{
        "@odata.type"           = "#Microsoft.Azure.Search.HighWaterMarkChangeDetectionPolicy"
        highWaterMarkColumnName = "_ts"
    }
} | ConvertTo-Json -Depth 10

try {
    $null = Invoke-RestMethod `
        -Uri     "$searchEndpoint/datasources?api-version=$AzureSearchApiVersion" `
        -Method  POST `
        -Headers $searchHeaders `
        -Body    $dataSourceBody `
        -ErrorAction Stop
    Write-Host " [OK]" -ForegroundColor Green
} catch {
    if ($_.Exception.Response.StatusCode.value__ -eq 409) {
        Write-Host " [OK] already exists" -ForegroundColor Green
    } else {
        Write-Host " [WARN] $($_.Exception.Message)" -ForegroundColor Yellow
    }
}

# ── Create Indexer ────────────────────────────────────────────────────────────
Write-Host "  Creating search indexer..." -NoNewline

$indexerBody = @{
    name            = $SearchIndexerName
    dataSourceName  = $SearchDatasourceName
    targetIndexName = $SearchIndexName
    schedule        = @{ interval = $SearchIndexerScheduleInterval }
} | ConvertTo-Json -Depth 10

try {
    $null = Invoke-RestMethod `
        -Uri     "$searchEndpoint/indexers?api-version=$AzureSearchApiVersion" `
        -Method  POST `
        -Headers $searchHeaders `
        -Body    $indexerBody `
        -ErrorAction Stop
    Write-Host " [OK] Indexer created — crawl started" -ForegroundColor Green
} catch {
    if ($_.Exception.Response.StatusCode.value__ -eq 409) {
        Write-Host " [OK] already exists" -ForegroundColor Green
    } else {
        Write-Host " [WARN] $($_.Exception.Message)" -ForegroundColor Yellow
    }
}

Write-Host "[OK] AI Search fully configured:" -ForegroundColor Green
Write-Host "     Index:      $SearchIndexName (6 fields)"
Write-Host "     Datasource: $SearchDatasourceName"
Write-Host "     Indexer:    $SearchIndexerName (crawling Cosmos DB)"

# ============================================================
# STEP 7: Push notebooks to VM
# ============================================================
Write-Host ""
Write-Host "[6/7] Pushing notebooks and ontology to VM..." -ForegroundColor Cyan

$UrlMap = @{
    "Notebook/$NotebookCreateOntologyFileName" = (Get-RequiredEnvValue -Name "BLOB_NOTEBOOK_CREATE_ONTOLOGY_FROM_PACKAGE")
    "Notebook/$NotebookGenerateOntologyDataFileName" = (Get-RequiredEnvValue -Name "BLOB_NOTEBOOK_GENERATE_ONTOLOGY_DATA")
    "Ontology/$OntologyAcceleratorFileName" = (Get-RequiredEnvValue -Name "BLOB_ONTOLOGY_ACCELERATOR_WHL")
    "Ontology/$OntologyRetailPackageFileName" = (Get-RequiredEnvValue -Name "BLOB_ONTOLOGY_RETAIL_PACKAGE_ZIP")
    "Ontology/$OntologyReturnPolicyFileName" = (Get-RequiredEnvValue -Name "BLOB_ONTOLOGY_ZAVA_RETURN_POLICY_DOCX")
}

$path = $LocalNotebookPath
New-Item -ItemType Directory -Path $path -Force | Out-Null

$UrlMap.Keys | Where-Object { $_ -like "Notebook/*" } | ForEach-Object {
    $name = Split-Path $_ -Leaf
    $blobUrl = $UrlMap[$_] # Look up the unique URL

    az storage blob download `
        --blob-url $blobUrl `
        --file (Join-Path $path $name) `
        --only-show-errors 2>$null | Out-Null

    Write-Host "$name downloaded"
}

$path = $LocalOntologyPath
New-Item -ItemType Directory -Path $path -Force | Out-Null

$UrlMap.Keys | Where-Object { $_ -like "Ontology/*" } | ForEach-Object {
    $name = Split-Path $_ -Leaf
    $blobUrl = $UrlMap[$_] # Look up the unique URL

    az storage blob download `
        --blob-url $blobUrl `
        --file (Join-Path $path $name) `
        --only-show-errors 2>$null | Out-Null

    Write-Host "$name downloaded"
}
# ============================================================
# STEP 8: Verify indexer status
# ============================================================
Write-Host ""
Write-Host "[7/7] Verifying indexer status..." -ForegroundColor Cyan

Start-Sleep -Seconds $IndexerStatusWaitSeconds

try {
    $indexerStatus = Invoke-RestMethod `
        -Uri         "$searchEndpoint/indexers/$SearchIndexerName/status?api-version=$AzureSearchApiVersion" `
        -Method      GET `
        -Headers     $searchHeaders `
        -ErrorAction Stop

    $lastResult = $indexerStatus.lastResult
    if ($lastResult) {
        $status   = $lastResult.status
        $docCount = $lastResult.itemsProcessed
        switch ($status) {
            "success"    { Write-Host "[OK] Indexer completed — $docCount documents indexed" -ForegroundColor Green }
            "inProgress" {
                Write-Host "[OK] Indexer running — $docCount documents indexed so far" -ForegroundColor Yellow
                Write-Host "     Check later: az search indexer show --service-name $SEARCH_SERVICE --resource-group $RG --name $SearchIndexerName" -ForegroundColor Yellow
            }
            default      { Write-Host "[WARN] Indexer status: $status" -ForegroundColor Yellow }
        }
    } else {
        Write-Host "[OK] Indexer created — crawl will start within 1-2 minutes" -ForegroundColor Green
    }
} catch {
    Write-Host "[WARN] Could not retrieve indexer status: $($_.Exception.Message)" -ForegroundColor Yellow
}

# ============================================================
# Summary
# ============================================================
Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host " Setup Complete!" -ForegroundColor Green
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host " Resource Group:  $RG"
Write-Host " Storage:         $STORAGE_ACCOUNT"
Write-Host "   $ReturnPolicyContainerName     -> $ReturnPolicyBlobName"
Write-Host " Cosmos DB:       $COSMOS_ACCOUNT"
Write-Host "   Database:        $COSMOS_DB"
Write-Host "   Container:       $COSMOS_CONTAINER (product catalog loaded)"
Write-Host " AI Search:       $SEARCH_SERVICE"
Write-Host "   Index:           $SearchIndexName"
Write-Host "   Datasource:      $SearchDatasourceName"
Write-Host "   Indexer:         $SearchIndexerName (crawling)"
Write-Host " AI Foundry:      $AI_FOUNDRY"
Write-Host " Notebooks:       $LocalNotebookPath"
Write-Host " Ontology:        $LocalOntologyPath"
Write-Host "============================================================" -ForegroundColor Cyan
