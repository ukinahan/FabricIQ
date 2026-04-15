param(
    [Parameter(Mandatory=$true)]
    [string] $RG,
    [Parameter(Mandatory=$false)]
    [string] $Location = "",
    [Parameter(Mandatory=$false)]
    [string] $ChatModel = ""
)

function Get-LocationPrompt {
    param([string]$PromptMessage, [string]$DefaultLoc)
    Write-Host "`n$PromptMessage" -ForegroundColor Cyan
    $options = @(
        "eastus", "eastus2", "westus", "westus2", "westus3",
        "northcentralus", "southcentralus", "canadacentral",
        "canadaeast", "brazilsouth", "northeurope", "westeurope",
        "uksouth", "francecentral", "swedencentral", "japaneast",
        "koreacentral", "uaenorth"
    )
    $line = ""
    for ($i = 0; $i -lt $options.Count; $i++) {
        $line += "[$i] $($options[$i])".PadRight(22)
        if (($i + 1) % 4 -eq 0 -or $i -eq ($options.Count - 1)) {
            Write-Host $line
            $line = ""
        }
    }
    $pick = Read-Host "`nEnter the number (default is $DefaultLoc)"
    if ([string]::IsNullOrWhiteSpace($pick)) { return $DefaultLoc }
    if ($pick -match '^\d+$' -and [int]$pick -ge 0 -and [int]$pick -lt $options.Count) {
        return $options[[int]$pick]
    }
    Write-Host "That didn't match anything, going with $DefaultLoc." -ForegroundColor Yellow
    return $DefaultLoc
}

$global:visionModels = @(
    "gpt-4o",
    "gpt-4o-mini",
    "gpt-4-turbo",
    "gpt-4",
    "gpt-4-vision-preview"
)

function Get-ModelPrompt {
    param([string]$PromptMessage, [string]$DefaultModel, [string[]]$ExcludeModels = @())
    Write-Host "`n$PromptMessage" -ForegroundColor Cyan
    $availableModels = @($global:visionModels | Where-Object { $_ -notin $ExcludeModels })
    $mLine = ""
    for ($i = 0; $i -lt $availableModels.Count; $i++) {
        $mLine += "[$i] $($availableModels[$i])".PadRight(26)
        if (($i + 1) % 3 -eq 0 -or $i -eq ($availableModels.Count - 1)) {
            Write-Host $mLine
            $mLine = ""
        }
    }
    if ($DefaultModel -in $ExcludeModels -and $availableModels.Count -gt 0) {
        $DefaultModel = $availableModels[0]
    }
    $mPick = Read-Host "`nEnter the number (default is $DefaultModel)"
    if ([string]::IsNullOrWhiteSpace($mPick)) { return $DefaultModel }
    if ($mPick -match '^\d+$' -and [int]$mPick -ge 0 -and [int]$mPick -lt $availableModels.Count) {
        return $availableModels[[int]$mPick]
    }
    Write-Host "Invalid, falling back to $DefaultModel." -ForegroundColor Yellow
    return $DefaultModel
}

function Invoke-AzWithTimeout {
    param([string]$CmdString, [int]$TimeoutSec = 60)
    $job = Start-Job -ScriptBlock {
        param($cmd)
        $out = Invoke-Expression "$cmd 2>&1"
        return @{
            Out  = ($out | Out-String).Trim()
            Code = if ($null -ne $LASTEXITCODE) { $LASTEXITCODE } else { 0 }
        }
    } -ArgumentList $CmdString
    Wait-Job $job -Timeout $TimeoutSec | Out-Null
    if ($job.State -ne 'Completed') {
        Stop-Job $job | Out-Null
        Remove-Job $job | Out-Null
        $global:LASTEXITCODE = 1
        return "Timed out after $TimeoutSec seconds."
    }
    $res = Receive-Job $job
    Remove-Job $job | Out-Null
    $global:LASTEXITCODE = $res.Code
    return $res.Out
}

if (-not $Location) {
    $Location = Get-LocationPrompt -PromptMessage "Select ORIGINAL Azure Region:" -DefaultLoc "eastus"
} else {
    $Location = $Location.ToLower()
}
$GlobalLocation = $Location

if (-not $ChatModel) {
    $ChatModel = Get-ModelPrompt -PromptMessage "Select Vision-Capable LLM Chat Model:" -DefaultModel "gpt-4o"
}

$storageLocation = $GlobalLocation
$oaiLocation     = $GlobalLocation
$searchLocation  = $GlobalLocation

$modelVersions = @{
    "gpt-4o"               = "2024-11-20"
    "gpt-4o-mini"          = "2024-07-18"
    "gpt-4-turbo"          = "2024-04-09"
    "gpt-4"                = "turbo-2024-04-09"
    "gpt-4-vision-preview" = "vision-preview"
}
$embedModel = "text-embedding-ada-002"

$suffix      = ([guid]::NewGuid().ToString() -replace '-').Substring(0, 5).ToLower()
$safeRg      = ($RG -replace '[^a-z0-9]', '').ToLower()
$maxRgLen    = 24 - 7
if ($safeRg.Length -gt $maxRgLen) { $safeRg = $safeRg.Substring(0, $maxRgLen) }

$storageNameBase = "st${safeRg}${suffix}"
if ($storageNameBase.Length -gt 23) { $storageNameBase = $storageNameBase.Substring(0, 23) }

$container  = "fabric-foundry-md"
$searchSvc  = "srch-${safeRg}-${suffix}"
$oaiName    = "oai-${safeRg}-${suffix}"
$indexName  = "lab-proctor-index"
$datasource = "lab-proctor-datasource"
$skillset   = "lab-proctor-skillset"
$indexer    = "lab-proctor-indexer"
$mdPath     = Join-Path $PSScriptRoot "Markdown-Files"

Write-Host "`nKicking off setup for: $RG" -ForegroundColor Cyan
Write-Host "Region: $GlobalLocation | Suffix: $suffix"

if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
    Write-Host "Azure CLI isn't installed. Grab it from https://aka.ms/installazurecli" -ForegroundColor Red
    exit 1
}

$hasMl = az extension list --query "[?name=='ml'].name" -o tsv 2>$null
if ([string]::IsNullOrWhiteSpace($hasMl)) {
    Write-Host "Installing az ml extension..." -NoNewline
    az extension add --name ml --yes 2>$null
    Write-Host " done" -ForegroundColor Green
}

$rgCheck = az group exists --name $RG
if ($rgCheck -ne "true") {
    Write-Host "Can't find resource group '$RG'. Check the name and try again." -ForegroundColor Red
    exit 1
}

if (-not (Test-Path $mdPath)) {
    Write-Host "No Markdown-Files folder at $mdPath" -ForegroundColor Red
    exit 1
}

$mdFiles = Get-ChildItem -Path $mdPath -Filter "*.md"
Write-Host "Found $($mdFiles.Count) markdown files" -ForegroundColor Green

$storageSuccess  = $false
$storageRetryIdx = 0
do {
    $curStorageName = if ($storageRetryIdx -eq 0) { $storageNameBase } else { "$storageNameBase$storageRetryIdx" }
    Write-Host "`nStorage in $storageLocation..." -ForegroundColor Cyan

    $cmd = "az storage account create --name $curStorageName --resource-group $RG --location $storageLocation --sku Standard_LRS --kind StorageV2 --allow-blob-public-access false -o none"
    $storageResult = Invoke-AzWithTimeout -CmdString $cmd -TimeoutSec 60

    if ($LASTEXITCODE -eq 0 -or $storageResult -match "already exists") {
        Write-Host "  Storage account: $curStorageName [OK]" -ForegroundColor Green

        $storageKey = (az storage account keys list --account-name $curStorageName --resource-group $RG --query "[0].value" -o tsv) | Select-Object -Last 1
        if ([string]::IsNullOrWhiteSpace($storageKey)) {
            Write-Host "Couldn't pull storage key" -ForegroundColor Red
            $storageLocation = Get-LocationPrompt -PromptMessage "Key retrieval failed. Pick a different region for Storage:" -DefaultLoc $storageLocation
            $storageRetryIdx++
            continue
        }
        $storageKey  = $storageKey.Trim()
        $connString  = "DefaultEndpointsProtocol=https;AccountName=$curStorageName;AccountKey=$storageKey;EndpointSuffix=core.windows.net"

        az storage container create --name $container --account-name $curStorageName --account-key $storageKey -o none 2>&1 | Out-Null
        Write-Host "  Container: $container [OK]" -ForegroundColor Green

        Write-Host "  Uploading markdown files..." -NoNewline
        $failed = 0
        foreach ($f in $mdFiles) {
            az storage blob upload --account-name $curStorageName --account-key $storageKey --container-name $container --name $f.Name --file $f.FullName --overwrite $true -o none 2>&1 | Out-Null
            if ($LASTEXITCODE -ne 0) { $failed++ }
        }
        if ($failed -eq 0) {
            Write-Host " $($mdFiles.Count) files uploaded [OK]" -ForegroundColor Green
        } else {
            Write-Host " $failed file(s) didn't make it" -ForegroundColor Yellow
        }
        $storageName    = $curStorageName
        $storageSuccess = $true
    } else {
        Write-Host " [FAIL]" -ForegroundColor Red
        Write-Host " $storageResult" -ForegroundColor Yellow
        $storageLocation = Get-LocationPrompt -PromptMessage "Storage creation failed. Pick a different region:" -DefaultLoc $storageLocation
        $storageRetryIdx++
    }
} while (-not $storageSuccess)

$oaiSuccess  = $false
$oaiRetryIdx = 0
$modelRetry  = 0
do {
    $curOaiName = if ($oaiRetryIdx -eq 0) { $oaiName } else { "$oaiName-$oaiRetryIdx" }
    Write-Host "`nOpenAI resource $curOaiName in $oaiLocation..." -ForegroundColor Cyan

    $cmdOai    = "az cognitiveservices account create --name $curOaiName --resource-group $RG --location $oaiLocation --kind OpenAI --sku S0 --custom-domain $curOaiName --yes -o none"
    $oaiResult = Invoke-AzWithTimeout -CmdString $cmdOai -TimeoutSec 60

    if ($LASTEXITCODE -ne 0 -and $oaiResult -notmatch "already exists") {
        Write-Host " [FAIL]" -ForegroundColor Red
        Write-Host " $oaiResult" -ForegroundColor Yellow
        $oaiLocation = Get-LocationPrompt -PromptMessage "OpenAI creation failed. Pick a different region:" -DefaultLoc $oaiLocation
        $oaiRetryIdx++
        continue
    }

    Write-Host "  Resource ready [OK]" -ForegroundColor Green
    $OPENAI_ENDPOINT = "https://$curOaiName.openai.azure.com"
    $OPENAI_KEY      = (az cognitiveservices account keys list --name $curOaiName --resource-group $RG --query "key1" -o tsv 2>$null).Trim()

    if ([string]::IsNullOrWhiteSpace($OPENAI_KEY)) {
        Write-Host "  Couldn't get the API key" -ForegroundColor Red
        $oaiLocation = Get-LocationPrompt -PromptMessage "Key retrieval failed. Pick a different region for OpenAI:" -DefaultLoc $oaiLocation
        $oaiRetryIdx++
        continue
    }

    Write-Host "  Deploying $ChatModel..." -NoNewline
    $ChatModelVersion = $modelVersions[$ChatModel]
    $cmdChat = "az cognitiveservices account deployment create --name $curOaiName --resource-group $RG --deployment-name $ChatModel --model-name $ChatModel --model-version $ChatModelVersion --model-format OpenAI --sku-capacity 10 --sku-name `"GlobalStandard`" -o none"
    $deployChat = Invoke-AzWithTimeout -CmdString $cmdChat -TimeoutSec 60

    if ($LASTEXITCODE -ne 0 -and $deployChat -notmatch "already exists") {
        Write-Host " [FAIL]" -ForegroundColor Red
        Write-Host "   $deployChat" -ForegroundColor Red
        $modelRetry++
        if ($modelRetry -eq 1) {
            $ChatModel = Get-ModelPrompt -PromptMessage "$ChatModel failed. Try a different model:" -DefaultModel "gpt-4o-mini" -ExcludeModels @($ChatModel)
            continue
        } else {
            Write-Host "Failed twice. This region probably doesn't support any of these models." -ForegroundColor Red
            $oaiLocation = Get-LocationPrompt -PromptMessage "Pick a different region for OpenAI:" -DefaultLoc $oaiLocation
            $ChatModel   = Get-ModelPrompt -PromptMessage "Pick a model for this region:" -DefaultModel "gpt-4o-mini"
            $modelRetry  = 0
            $oaiRetryIdx++
            continue
        }
    } else {
        Write-Host " done" -ForegroundColor Green
    }

    Write-Host "  Deploying $embedModel..." -NoNewline
    $cmdEmbed    = "az cognitiveservices account deployment create --name $curOaiName --resource-group $RG --deployment-name $embedModel --model-name `"text-embedding-ada-002`" --model-version `"2`" --model-format OpenAI --sku-capacity 120 --sku-name `"Standard`" -o none"
    $deployEmbed = Invoke-AzWithTimeout -CmdString $cmdEmbed -TimeoutSec 60

    if ($LASTEXITCODE -ne 0 -and $deployEmbed -notmatch "already exists") {
        Write-Host " [WARN] $deployEmbed" -ForegroundColor Yellow
    } else {
        Write-Host " done" -ForegroundColor Green
    }

    $oaiName    = $curOaiName
    $oaiSuccess = $true
} while (-not $oaiSuccess)

$searchSuccess  = $false
$searchRetryIdx = 0
do {
    $curSearchSvc = if ($searchRetryIdx -eq 0) { $searchSvc } else { "$searchSvc-$searchRetryIdx" }
    Write-Host "`nSearch service in $searchLocation..." -ForegroundColor Cyan

    $cmdSearch = "az search service create --name $curSearchSvc --resource-group $RG --location $searchLocation --sku basic -o none"
    $svcResult = Invoke-AzWithTimeout -CmdString $cmdSearch -TimeoutSec 60

    if ($LASTEXITCODE -ne 0 -and $svcResult -notmatch "already exists") {
        Write-Host " [FAIL]" -ForegroundColor Red
        Write-Host "  $svcResult" -ForegroundColor Yellow
        $searchLocation = Get-LocationPrompt -PromptMessage "Search creation failed. Pick a different region:" -DefaultLoc $searchLocation
        $searchRetryIdx++
        continue
    }

    $searchKey = (az search admin-key show --resource-group $RG --service-name $curSearchSvc --query "primaryKey" -o tsv) | Select-Object -Last 1
    if ([string]::IsNullOrWhiteSpace($searchKey)) {
        Write-Host "Couldn't get the search admin key" -ForegroundColor Red
        $searchLocation = Get-LocationPrompt -PromptMessage "Admin key failed. Pick a different region:" -DefaultLoc $searchLocation
        $searchRetryIdx++
        continue
    }

    $searchKey      = $searchKey.Trim()
    $searchEndpoint = "https://$curSearchSvc.search.windows.net"
    $headers        = @{ "Content-Type" = "application/json"; "api-key" = $searchKey }

    Write-Host "  Creating index: $indexName..." -NoNewline
    $indexDef = @{
        name   = $indexName
        fields = @(
            @{ name="id";             type="Edm.String";             key=$true;  searchable=$true;  filterable=$true;  retrievable=$true; stored=$true; sortable=$false; facetable=$false; analyzer="keyword" }
            @{ name="parent_id";      type="Edm.String";             key=$false; searchable=$false; filterable=$true;  retrievable=$true; stored=$true; sortable=$false; facetable=$false }
            @{ name="lab_file";       type="Edm.String";             key=$false; searchable=$false; filterable=$true;  retrievable=$true; stored=$true; sortable=$false; facetable=$true  }
            @{ name="chunk_seq";      type="Edm.Int32";              key=$false; searchable=$false; filterable=$true;  retrievable=$true; stored=$true; sortable=$true;  facetable=$false }
            @{ name="content";        type="Edm.String";             key=$false; searchable=$true;  filterable=$false; retrievable=$true; stored=$true; sortable=$false; facetable=$false; analyzer="en.lucene" }
            @{ name="heading";        type="Edm.String";             key=$false; searchable=$true;  filterable=$false; retrievable=$true; stored=$true; sortable=$false; facetable=$false; analyzer="en.lucene" }
            @{ name="content_vector"; type="Collection(Edm.Single)"; key=$false; searchable=$true;  filterable=$false; retrievable=$false; stored=$true; sortable=$false; facetable=$false; dimensions=1536; vectorSearchProfile="hnsw-profile" }
        )
        scoringProfiles = @()
        suggesters      = @()
        similarity      = @{ "@odata.type" = "#Microsoft.Azure.Search.BM25Similarity" }
        vectorSearch    = @{
            algorithms  = @( @{ name="hnsw-algo"; kind="hnsw"; hnswParameters=@{ metric="cosine"; m=4; efConstruction=400; efSearch=500 } } )
            profiles    = @( @{ name="hnsw-profile"; algorithm="hnsw-algo"; vectorizer="aoai-vectorizer" } )
            vectorizers = @(
                @{
                    name = "aoai-vectorizer"
                    kind = "azureOpenAI"
                    azureOpenAIParameters = @{ resourceUri=$OPENAI_ENDPOINT; deploymentId=$embedModel; apiKey=$OPENAI_KEY; modelName=$embedModel }
                }
            )
            compressions = @()
        }
    } | ConvertTo-Json -Depth 15

    $maxRetries  = 5
    $retryCount  = 0
    $indexCreated = $false

    while (-not $indexCreated -and $retryCount -lt $maxRetries) {
        try {
            Invoke-RestMethod -Uri "$searchEndpoint/indexes?api-version=2024-05-01-preview" -Method POST -Headers $headers -Body $indexDef -TimeoutSec 30 -ErrorAction Stop | Out-Null
            Write-Host " [OK]" -ForegroundColor Green
            $indexCreated = $true
        } catch {
            if ($null -ne $_.Exception.Response -and $_.Exception.Response.StatusCode.value__ -eq 409) {
                Write-Host " already exists, dropping and recreating..." -NoNewline
                try { Invoke-RestMethod -Uri "$searchEndpoint/indexes/$indexName?api-version=2024-05-01-preview" -Method DELETE -Headers $headers -TimeoutSec 30 -ErrorAction Stop | Out-Null } catch {}
                Start-Sleep -Seconds 3
                try {
                    Invoke-RestMethod -Uri "$searchEndpoint/indexes?api-version=2024-05-01-preview" -Method POST -Headers $headers -Body $indexDef -TimeoutSec 30 -ErrorAction Stop | Out-Null
                    Write-Host " [OK]" -ForegroundColor Green
                    $indexCreated = $true
                } catch {
                    Write-Host " [FAIL]" -ForegroundColor Red
                    break
                }
            } elseif ($_.Exception.Message -match "timed out|remote name|refused") {
                $retryCount++
                Write-Host " DNS still warming up, waiting 15s ($retryCount/$maxRetries)..." -ForegroundColor Yellow -NoNewline
                Start-Sleep -Seconds 15
            } else {
                Write-Host " [FAIL] $($_.Exception.Message)" -ForegroundColor Red
                break
            }
        }
    }

    if (-not $indexCreated) {
        Write-Host "Index creation gave up." -ForegroundColor Red
        $searchLocation = Get-LocationPrompt -PromptMessage "Search data-plane not responding. Pick a different region:" -DefaultLoc $searchLocation
        $searchRetryIdx++
        continue
    }

    Write-Host "  Creating datasource..." -NoNewline
    $dsDef = @{
        name        = $datasource
        type        = "azureblob"
        credentials = @{ connectionString = $connString }
        container   = @{ name = $container; query = $null }
        dataChangeDetectionPolicy = @{
            "@odata.type"          = "#Microsoft.Azure.Search.HighWaterMarkChangeDetectionPolicy"
            highWaterMarkColumnName = "metadata_storage_last_modified"
        }
    } | ConvertTo-Json -Depth 10
    try {
        Invoke-RestMethod -Uri "$searchEndpoint/datasources?api-version=2024-05-01-preview" -Method POST -Headers $headers -Body $dsDef -TimeoutSec 30 -ErrorAction Stop | Out-Null
        Write-Host " [OK]" -ForegroundColor Green
    } catch {
        if ($null -ne $_.Exception.Response -and $_.Exception.Response.StatusCode.value__ -eq 409) {
            Write-Host " [OK]" -ForegroundColor Green
        } else {
            Write-Host " [FAIL] $($_.Exception.Message)" -ForegroundColor Red
            $searchLocation = Get-LocationPrompt -PromptMessage "Datasource creation failed. Pick a different region:" -DefaultLoc $searchLocation
            $searchRetryIdx++
            continue
        }
    }

    Write-Host "  Creating skillset..." -NoNewline
    $skillsetDef = @{
        name        = $skillset
        description = "Chunk + embed with ada-002"
        skills      = @(
            @{
                "@odata.type"       = "#Microsoft.Skills.Text.SplitSkill"
                name                = "split-skill"
                context             = "/document"
                defaultLanguageCode = "en"
                textSplitMode       = "pages"
                maximumPageLength   = 400
                pageOverlapLength   = 50
                inputs              = @(@{ name="text"; source="/document/content" })
                outputs             = @(@{ name="textItems"; targetName="pages" })
            }
            @{
                "@odata.type" = "#Microsoft.Skills.Text.AzureOpenAIEmbeddingSkill"
                name          = "embedding-skill"
                context       = "/document/pages/*"
                resourceUri   = $OPENAI_ENDPOINT
                apiKey        = $OPENAI_KEY
                deploymentId  = $embedModel
                modelName     = $embedModel
                dimensions    = 1536
                inputs        = @(@{ name="text"; source="/document/pages/*" })
                outputs       = @(@{ name="embedding"; targetName="content_vector" })
            }
        )
        indexProjections = @{
            selectors  = @(
                @{
                    targetIndexName    = $indexName
                    parentKeyFieldName = "parent_id"
                    sourceContext      = "/document/pages/*"
                    mappings           = @(
                        @{ name="content";        source="/document/pages/*" }
                        @{ name="content_vector"; source="/document/pages/*/content_vector" }
                        @{ name="lab_file";       source="/document/metadata_storage_name" }
                        @{ name="heading";        source="/document/metadata_storage_name" }
                    )
                }
            )
            parameters = @{ projectionMode = "skipIndexingParentDocuments" }
        }
    } | ConvertTo-Json -Depth 15
    try {
        Invoke-RestMethod -Uri "$searchEndpoint/skillsets?api-version=2024-05-01-preview" -Method POST -Headers $headers -Body $skillsetDef -TimeoutSec 30 -ErrorAction Stop | Out-Null
        Write-Host " [OK]" -ForegroundColor Green
    } catch {
        if ($null -ne $_.Exception.Response -and $_.Exception.Response.StatusCode.value__ -eq 409) {
            Write-Host " [OK]" -ForegroundColor Green
        } else {
            Write-Host " [FAIL] $($_.Exception.Message)" -ForegroundColor Red
            $searchLocation = Get-LocationPrompt -PromptMessage "Skillset creation failed. Pick a different region:" -DefaultLoc $searchLocation
            $searchRetryIdx++
            continue
        }
    }

    Write-Host "  Creating indexer..." -NoNewline
    $indexerDef = @{
        name           = $indexer
        dataSourceName = $datasource
        skillsetName   = $skillset
        targetIndexName = $indexName
        schedule       = @{ interval = "PT24H" }
        parameters     = @{
            configuration = @{
                dataToExtract             = "contentAndMetadata"
                parsingMode               = "default"
                indexedFileNameExtensions = ".md,.txt"
            }
        }
        fieldMappings  = @( @{ sourceFieldName="metadata_storage_name"; targetFieldName="lab_file" } )
    } | ConvertTo-Json -Depth 10
    try {
        Invoke-RestMethod -Uri "$searchEndpoint/indexers?api-version=2024-05-01-preview" -Method POST -Headers $headers -Body $indexerDef -TimeoutSec 30 -ErrorAction Stop | Out-Null
        Write-Host " [OK]" -ForegroundColor Green
    } catch {
        if ($null -ne $_.Exception.Response -and $_.Exception.Response.StatusCode.value__ -eq 409) {
            Write-Host " [OK]" -ForegroundColor Green
        } else {
            Write-Host " [FAIL] $($_.Exception.Message)" -ForegroundColor Red
            $searchLocation = Get-LocationPrompt -PromptMessage "Indexer creation failed. Pick a different region:" -DefaultLoc $searchLocation
            $searchRetryIdx++
            continue
        }
    }

    $searchSvc     = $curSearchSvc
    $searchSuccess = $true
} while (-not $searchSuccess)
# ============================================================
# STEP 7: Push notebooks to VM
# ============================================================
$path = "C:\FabricIQLab\Notebooks"
New-Item -ItemType Directory -Path $path -Force | Out-Null
 
"Notebook/Create Ontology from Package.ipynb",
"Notebook/Generate Ontology Data.ipynb" | ForEach-Object {
 
    $name = Split-Path $_ -Leaf
 
    az storage blob download `
        --connection-string $SOURCE_CONNSTR `
        --container-name $SOURCE_CONTAINER `
        --name $_ `
        --file (Join-Path $path $name) `
        --only-show-errors 2>$null | Out-Null
 
    Write-Host "$name downloaded"
}
 
# ============================================================
# STEP 7: Push Ontology files to VM
# ============================================================
$path = "C:\FabricIQLab\Ontology"
New-Item -ItemType Directory -Path $path -Force | Out-Null
 
"Ontology/Create Ontology from Package.ipynb",
"Ontology/fabriciq_ontology_accelerator-0.1.0-py3-none-any.whl",
"Ontology/retail_ontology_package.iq.zip",
"Ontology/Generate Ontology Data.ipynb" | ForEach-Object {
 
    $name = Split-Path $_ -Leaf
 
    az storage blob download `
        --connection-string $SOURCE_CONNSTR `
        --container-name $SOURCE_CONTAINER `
        --name $_ `
        --file (Join-Path $path $name) `
        --only-show-errors 2>$null | Out-Null
 
    Write-Host "$name downloaded"
}

Write-Host "`nAll done.`n" -ForegroundColor Green
Write-Host "Resources in $RG :"
Write-Host "  Storage : $storageName ($storageLocation)"
Write-Host "  Search  : $searchSvc ($searchLocation)"
Write-Host "  OpenAI  : $oaiName ($oaiLocation)"
Write-Host "  Models  : $ChatModel, $embedModel"
Write-Host "  Portal  : https://oai.azure.com/portal/`n"

Write-Host "App settings to plug in:" -ForegroundColor Cyan
Write-Host "  AZURE_SEARCH_ENDPOINT   = $searchEndpoint"
Write-Host "  AZURE_SEARCH_INDEX_NAME = $indexName"
Write-Host "  AZURE_OPENAI_ENDPOINT   = $OPENAI_ENDPOINT"
Write-Host "  AZURE_OPENAI_KEY        = $OPENAI_KEY"
Write-Host "  CHAT_DEPLOYMENT         = $ChatModel"
Write-Host "  EMBEDDING_DEPLOYMENT    = $embedModel"