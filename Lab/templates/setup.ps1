param(
    [string]$ResourceGroup = "",
    [string]$RGLocation    = "eastus"
)

function Get-TemplateEnvMap {
    param([Parameter(Mandatory = $true)] [string]$Path)

    if (-not (Test-Path -LiteralPath $Path)) {
        throw "Missing required env file at '$Path'."
    }

    $values = @{}
    foreach ($line in Get-Content -LiteralPath $Path) {
        $trimmed = $line.Trim()
        if ([string]::IsNullOrWhiteSpace($trimmed) -or $trimmed.StartsWith("#")) {
            continue
        }

        $separatorIndex = $trimmed.IndexOf("=")
        if ($separatorIndex -le 0) {
            continue
        }

        $key = $trimmed.Substring(0, $separatorIndex).Trim()
        $value = $trimmed.Substring($separatorIndex + 1).Trim()

        if (($value.StartsWith('"') -and $value.EndsWith('"')) -or ($value.StartsWith("'") -and $value.EndsWith("'"))) {
            $value = $value.Substring(1, $value.Length - 2)
        }

        $values[$key] = $value
    }

    return $values
}

function Get-TemplateEnvValue {
    param([Parameter(Mandatory = $true)] [string]$Name)

    if (-not $script:TemplateEnv.ContainsKey($Name) -or [string]::IsNullOrWhiteSpace([string]$script:TemplateEnv[$Name])) {
        throw "Missing required value '$Name' in templates/.env."
    }

    return [string]$script:TemplateEnv[$Name]
}

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$templateEnvPath = Join-Path $scriptDir ".env"
$script:TemplateEnv = Get-TemplateEnvMap -Path $templateEnvPath

# Source storage blob URLs loaded from templates/.env
$SourceReturnPolicyUrl   = Get-TemplateEnvValue -Name "BLOB_SOURCE_RETURN_POLICY_URL"
$SourceProductCatalogUrl = Get-TemplateEnvValue -Name "BLOB_SOURCE_PRODUCT_CATALOG_URL"
$ARM_TEMPLATE = Get-TemplateEnvValue -Name "ARM_TEMPLATE_PATH"
$TEMP_RETURN_POLICY_FILENAME = Get-TemplateEnvValue -Name "TEMP_RETURN_POLICY_FILENAME"
$TEMP_PRODUCT_CATALOG_FILENAME = Get-TemplateEnvValue -Name "TEMP_PRODUCT_CATALOG_FILENAME"
$RETURN_POLICY_CONTAINER_NAME = Get-TemplateEnvValue -Name "RETURN_POLICY_CONTAINER_NAME"
$RETURN_POLICY_BLOB_NAME = Get-TemplateEnvValue -Name "RETURN_POLICY_BLOB_NAME"
$COSMOS_REST_API_VERSION = Get-TemplateEnvValue -Name "COSMOS_REST_API_VERSION"
$SEARCH_API_VERSION = Get-TemplateEnvValue -Name "SEARCH_API_VERSION"
$SEARCH_INDEX_NAME = Get-TemplateEnvValue -Name "SEARCH_INDEX_NAME"
$SEARCH_DATASOURCE_NAME = Get-TemplateEnvValue -Name "SEARCH_DATASOURCE_NAME"
$SEARCH_INDEXER_NAME = Get-TemplateEnvValue -Name "SEARCH_INDEXER_NAME"
$SEARCH_INDEXER_INTERVAL = Get-TemplateEnvValue -Name "SEARCH_INDEXER_INTERVAL"
$INDEXER_STATUS_WAIT_SECONDS = [int](Get-TemplateEnvValue -Name "INDEXER_STATUS_WAIT_SECONDS")
$NOTEBOOKS_TARGET_PATH = Get-TemplateEnvValue -Name "NOTEBOOKS_TARGET_PATH"
$ONTOLOGY_TARGET_PATH = Get-TemplateEnvValue -Name "ONTOLOGY_TARGET_PATH"


Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  FabricIQ Lab - Azure Resource Setup  v3.0" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan

# ============================================================
# STEP 0: Verify deploy.json exists locally
# ============================================================
Write-Host ""
Write-Host "[0/7] Verifying deploy.json..." -ForegroundColor Cyan

if (-not (Test-Path $ARM_TEMPLATE)) {
    Write-Host "[FAIL] deploy.json not found in current directory." -ForegroundColor Red
    Write-Host "       Place deploy.json alongside setup.ps1 and re-run." -ForegroundColor Red
    exit 1
}
Write-Host "[OK] deploy.json found" -ForegroundColor Green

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
        $RG = "rg-fabriciqlab-$(Get-Random -Maximum 9999)"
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
Write-Host "[2/7] Deploying Azure infrastructure via deploy.json (3-5 mins)..." -ForegroundColor Cyan

$deployRaw = az deployment group create `
    --resource-group $RG `
    --template-file  $ARM_TEMPLATE `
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
$TARGET_STORAGE_CONNSTR = "DefaultEndpointsProtocol=https;AccountName=$STORAGE_ACCOUNT;AccountKey=$targetStorageKey;EndpointSuffix=core.windows.net"
$COSMOS_CONNSTR         = "AccountEndpoint=https://$COSMOS_ACCOUNT.documents.azure.com:443/;AccountKey=$cosmosKey;Database=$COSMOS_DB"
$COSMOS_ENDPOINT        = "https://$COSMOS_ACCOUNT.documents.azure.com:443"

Write-Host "[OK] All connection strings ready" -ForegroundColor Green

# ============================================================
# STEP 3: Upload return policy document
# ============================================================
Write-Host ""
Write-Host "[3/7] Uploading return policy document..." -ForegroundColor Cyan

$tempReturn = [System.IO.Path]::Combine([System.IO.Path]::GetTempPath(), "$TEMP_RETURN_POLICY_FILENAME")

az storage blob download `
    --blob-url $SourceReturnPolicyUrl `
    --file     $tempReturn `
    --output none 2>&1 | Out-Null

if (Test-Path $tempReturn) {
    az storage blob upload `
        --connection-string $TARGET_STORAGE_CONNSTR `
        --container-name    $RETURN_POLICY_CONTAINER_NAME `
        --name              $RETURN_POLICY_BLOB_NAME `
        --file              $tempReturn `
        --overwrite `
        --output none 2>&1 | Out-Null

    Remove-Item $tempReturn -Force -ErrorAction SilentlyContinue

    if ($LASTEXITCODE -eq 0) {
        Write-Host "[OK] Return policy uploaded to returnpolicy container" -ForegroundColor Green
    } else {
        Write-Host "[WARN] Return policy upload to target failed" -ForegroundColor Yellow
    }
} else {
    Write-Host "[WARN] Could not download return policy from source" -ForegroundColor Yellow
    Write-Host "       Expected: Retunpolicy/Zava Black Friday Return Policy.docx" -ForegroundColor Yellow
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

$tempCsv = [System.IO.Path]::Combine([System.IO.Path]::GetTempPath(), "$TEMP_PRODUCT_CATALOG_FILENAME")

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
            "x-ms-version"                 = $COSMOS_REST_API_VERSION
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

$searchEndpoint = "https://$SEARCH_SERVICE.search.windows.net"
$searchHeaders  = @{
    "Content-Type" = "application/json"
    "api-key"      = $searchKey
}

# ── Create Index ──────────────────────────────────────────────────────────────
Write-Host "  Creating search index..." -NoNewline

$indexBody = @{
    name   = $SEARCH_INDEX_NAME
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
        defaultConfiguration = "product-catalog"
        configurations = @(
            @{
                name             = "product-catalog"
                prioritizedFields = @{
                    titleField = @{
                        fieldName = "Category"
                    }
                    prioritizedContentFields = @(
                        @{ fieldName = "ProductId"   }
                        @{ fieldName = "ProductName" }
                        @{ fieldName = "Category"    }
                    )
                    prioritizedKeywordsFields = @(
                        @{ fieldName = "Brand"       }
                        @{ fieldName = "Subcategory" }
                    )
                }
            }
        )
    }
} | ConvertTo-Json -Depth 10

try {
    $null = Invoke-RestMethod `
        -Uri     "$searchEndpoint/indexes?api-version=$SEARCH_API_VERSION" `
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
    name        = $SEARCH_DATASOURCE_NAME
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
        -Uri     "$searchEndpoint/datasources?api-version=$SEARCH_API_VERSION" `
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
    name            = $SEARCH_INDEXER_NAME
    dataSourceName  = $SEARCH_DATASOURCE_NAME
    targetIndexName = $SEARCH_INDEX_NAME
    schedule        = @{ interval = $SEARCH_INDEXER_INTERVAL }
} | ConvertTo-Json -Depth 10

try {
    $null = Invoke-RestMethod `
        -Uri     "$searchEndpoint/indexers?api-version=$SEARCH_API_VERSION" `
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
Write-Host "     Index:      $SEARCH_INDEX_NAME (6 fields)"
Write-Host "     Datasource: $SEARCH_DATASOURCE_NAME"
Write-Host "     Indexer:    $SEARCH_INDEXER_NAME (crawling Cosmos DB)"

# ============================================================
# STEP 7: Push notebooks to VM
# ============================================================
Write-Host ""
Write-Host "[6/7] Pushing notebooks and ontology to VM..." -ForegroundColor Cyan

$UrlMap = @{
    "Notebook/Create Ontology from Package.ipynb" = Get-TemplateEnvValue -Name "BLOB_NOTEBOOK_CREATE_ONTOLOGY_FROM_PACKAGE"
    "Notebook/Generate Ontology Data.ipynb"      = Get-TemplateEnvValue -Name "BLOB_NOTEBOOK_GENERATE_ONTOLOGY_DATA"
    "Ontology/fabriciq_ontology_accelerator-0.1.0-py3-none-any.whl" = Get-TemplateEnvValue -Name "BLOB_ONTOLOGY_ACCELERATOR_WHL"
    "Ontology/retail_ontology_package.iq.zip" = Get-TemplateEnvValue -Name "BLOB_ONTOLOGY_RETAIL_PACKAGE_ZIP"
    "Ontology/Zava Black Friday Return Policy.docx"= Get-TemplateEnvValue -Name "BLOB_ONTOLOGY_ZAVA_RETURN_POLICY_DOCX"
    }

$path = $NOTEBOOKS_TARGET_PATH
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

$path = $ONTOLOGY_TARGET_PATH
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

Start-Sleep -Seconds $INDEXER_STATUS_WAIT_SECONDS

try {
    $indexerStatus = Invoke-RestMethod `
        -Uri         "$searchEndpoint/indexers/$SEARCH_INDEXER_NAME/status?api-version=$SEARCH_API_VERSION" `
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
                Write-Host "     Check later: az search indexer show --service-name $SEARCH_SERVICE --resource-group $RG --name $SEARCH_INDEXER_NAME" -ForegroundColor Yellow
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
Write-Host "   $RETURN_POLICY_CONTAINER_NAME     -> $RETURN_POLICY_BLOB_NAME"
Write-Host " Cosmos DB:       $COSMOS_ACCOUNT"
Write-Host "   Database:        $COSMOS_DB"
Write-Host "   Container:       $COSMOS_CONTAINER (product catalog loaded)"
Write-Host " AI Search:       $SEARCH_SERVICE"
Write-Host "   Index:           $SEARCH_INDEX_NAME"
Write-Host "   Datasource:      $SEARCH_DATASOURCE_NAME"
Write-Host "   Indexer:         $SEARCH_INDEXER_NAME (crawling)"
Write-Host " AI Foundry:      $AI_FOUNDRY"
Write-Host " Notebooks:       $NOTEBOOKS_TARGET_PATH"
Write-Host " Ontology:        $ONTOLOGY_TARGET_PATH"
Write-Host "============================================================" -ForegroundColor Cyan
