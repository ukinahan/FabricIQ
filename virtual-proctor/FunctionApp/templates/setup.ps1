param(
    [Parameter(Mandatory=$true)]
    [string] $RG,

    [Parameter(Mandatory=$false)]
    [string] $RepoUrl = "",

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
    $selection = Read-Host "`nEnter the number (default is $DefaultLoc)"
    if ([string]::IsNullOrWhiteSpace($selection)) { return $DefaultLoc }
    if ($selection -match '^\d+$' -and [int]$selection -ge 0 -and [int]$selection -lt $options.Count) {
        return $options[[int]$selection]
    }
    Write-Host "Invalid selection. Defaulting to $DefaultLoc." -ForegroundColor Yellow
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

    $mSelection = Read-Host "`nEnter the number (default is $DefaultModel)"
    if ([string]::IsNullOrWhiteSpace($mSelection)) { return $DefaultModel }
    if ($mSelection -match '^\d+$' -and [int]$mSelection -ge 0 -and [int]$mSelection -lt $availableModels.Count) {
        return $availableModels[[int]$mSelection]
    }
    Write-Host "Invalid selection. Defaulting to $DefaultModel." -ForegroundColor Yellow
    return $DefaultModel
}

function Invoke-AzWithTimeout {
    param([string]$CmdString, [int]$TimeoutSec = 60)
    $job = Start-Job -ScriptBlock {
        param($cmd)
        $out = Invoke-Expression "$cmd 2>&1"
        return @{
            Out = ($out | Out-String).Trim()
            Code = if ($null -ne $LASTEXITCODE) { $LASTEXITCODE } else { 0 }
        }
    } -ArgumentList $CmdString
    Wait-Job $job -Timeout $TimeoutSec | Out-Null
    if ($job.State -ne 'Completed') {
        Stop-Job $job | Out-Null
        Remove-Job $job | Out-Null
        $global:LASTEXITCODE = 1
        return "Command timed out after $TimeoutSec seconds."
    }
    $res = Receive-Job $job
    Remove-Job $job | Out-Null
    $global:LASTEXITCODE = $res.Code
    return $res.Out
}

function Invoke-GitHubApi {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Uri
    )

    $headers = @{
        "User-Agent" = "fabric-iq-lab-setup-script"
        "Accept" = "application/vnd.github+json"
        "X-GitHub-Api-Version" = "2022-11-28"
    }

    return Invoke-RestMethod -Uri $Uri -Headers $headers -ErrorAction Stop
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
$embedDimensions = 1536

$suffix = ([guid]::NewGuid().ToString() -replace '-').Substring(0, 5).ToLower()
$safeRg = ($RG -replace '[^a-z0-9]', '').ToLower()
$storageMaxRgLen = 24 - 7
if ($safeRg.Length -gt $storageMaxRgLen) { $safeRg = $safeRg.Substring(0, $storageMaxRgLen) }

$storageNameBase = "st${safeRg}${suffix}"
if ($storageNameBase.Length -gt 23) { $storageNameBase = $storageNameBase.Substring(0, 23) }
$container    = "fabric-foundry-md"
$searchSvc    = "srch-${safeRg}-${suffix}"
$oaiName      = "oai-${safeRg}-${suffix}"
$indexName    = "lab-proctor-index"
$datasource   = "lab-proctor-datasource"
$skillset     = "lab-proctor-skillset"
$indexer      = "lab-proctor-indexer"



$tmpRoot = if ($IsWindows) { $env:TEMP } else { "/tmp" }
$mdPath  = "$tmpRoot/Markdown-Files"

Write-Host "`nStarting setup for resource group: $RG" -ForegroundColor Cyan
Write-Host "Original Region: $GlobalLocation | Suffix: $suffix"

if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
    Write-Host "Azure CLI not found. Grab it from https://aka.ms/installazurecli" -ForegroundColor Red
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
    Write-Host "Resource group '$RG' not found. Double check the name." -ForegroundColor Red
    exit 1
}


if (-not $RepoUrl) {
    $RepoUrl = Read-Host "`nEnter the public GitHub Repository URL"
    if ([string]::IsNullOrWhiteSpace($RepoUrl)) {
        Write-Host "Repository URL is required." -ForegroundColor Red
        exit 1
    }
}

if ($RepoUrl -match "github\.com/([^/]+)/([^/\?#]+)") {
    $RepoOwner = $matches[1]
    $RepoName = $matches[2] -replace '\.git$', ''
    $RepoName = $RepoName.TrimEnd('/')
} else {
    Write-Host "Invalid GitHub URL format." -ForegroundColor Red
    exit 1
}

Write-Host "`nFetching repository information..." -ForegroundColor Cyan
try {
    $repoInfo = Invoke-GitHubApi -Uri "https://api.github.com/repos/$RepoOwner/$RepoName"
    $defaultBranch = $repoInfo.default_branch

    $branchInfo = Invoke-GitHubApi -Uri "https://api.github.com/repos/$RepoOwner/$RepoName/branches/$defaultBranch"
    $defaultBranchSha = $branchInfo.commit.sha

    $treeUrl = "https://api.github.com/repos/$RepoOwner/$RepoName/git/trees/$defaultBranchSha" + "?recursive=1"
    $treeInfo = Invoke-GitHubApi -Uri $treeUrl
    $allMdFiles = @($treeInfo.tree | Where-Object { $_.type -eq 'blob' -and $_.path -match '\.md$' })
} catch {
    $statusCode = $null
    $errorBody = $null
    if ($null -ne $_.Exception.Response) {
        $statusCode = $_.Exception.Response.StatusCode.value__
        try {
            $reader = [System.IO.StreamReader]::new($_.Exception.Response.GetResponseStream())
            $errorBody = $reader.ReadToEnd()
            $reader.Dispose()
        } catch {
            $errorBody = $null
        }
    }

    Write-Host "Failed to fetch repository data from GitHub API." -ForegroundColor Red
    if ($statusCode) { Write-Host "HTTP Status: $statusCode" -ForegroundColor Yellow }
    if ($errorBody) { Write-Host "GitHub response: $errorBody" -ForegroundColor Yellow }
    Write-Host "Ensure the repository is public and the URL is correct." -ForegroundColor Yellow
    exit 1
}

if ($allMdFiles.Count -eq 0) {
    Write-Host "No .md files found in the repository." -ForegroundColor Yellow
    exit 1
}

Write-Host "`nFound $($allMdFiles.Count) markdown files:"
for ($i = 0; $i -lt $allMdFiles.Count; $i++) {
    Write-Host "[$($i+1)] $($allMdFiles[$i].path)"
}

$selection = Read-Host "`nEnter files to sync (e.g. '1,3,5', '1-5') or 'all'"
$selectedIndices = @()

if ([string]::IsNullOrWhiteSpace($selection) -or $selection.Trim().ToLower() -eq 'all') {
    $selectedIndices = 1..$allMdFiles.Count
} else {
    $tokens = @($selection -split '[,;\s]+' | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
    foreach ($part in $tokens) {
        $part = $part.Trim()
        if ($part -match '^(\d+)\s*-\s*(\d+)$') {
            $start = [int]$matches[1]
            $end = [int]$matches[2]
            if ($start -le $end) { for ($j = $start; $j -le $end; $j++) { $selectedIndices += $j } }
             else { for ($j = $start; $j -ge $end; $j--) { $selectedIndices += $j } }
        } elseif ($part -match '^\d+$') {
            $selectedIndices += [int]$part
        }
    }
}

$validatedIndices = @()
foreach ($idx in $selectedIndices) {
    if ($idx -ge 1 -and $idx -le $allMdFiles.Count -and $idx -notin $validatedIndices) {
        $validatedIndices += $idx
    }
}
if ($validatedIndices.Count -eq 0) {
    Write-Host "No valid files selected." -ForegroundColor Red
    exit 1
}
Write-Host "Selected file numbers (in order): $($validatedIndices -join ', ')" -ForegroundColor Cyan

$selectedFiles = $validatedIndices | ForEach-Object { $allMdFiles[$_ - 1] }

Write-Host "`nFetching $($selectedFiles.Count) selected lab instruction files..." -ForegroundColor Cyan
if (-not (Test-Path $mdPath)) { New-Item -ItemType Directory -Path $mdPath -Force | Out-Null }

$downloadFailed = 0
$orderedDownloads = @()
for ($order = 0; $order -lt $selectedFiles.Count; $order++) {
    $item = $selectedFiles[$order]
    $orderNumber = $order + 1
    $safeLeaf = ((Split-Path $item.path -Leaf) -replace '[^\w\.\-]', '_')
    $blobName = "{0:D3}__{1}" -f $orderNumber, $safeLeaf
    $encodedPath = ($item.path -split '/' | ForEach-Object { [Uri]::EscapeDataString($_) }) -join '/'
    $rawUrl = "https://raw.githubusercontent.com/$RepoOwner/$RepoName/$defaultBranch/$encodedPath"
    $destFile = Join-Path $mdPath $blobName
   
    try {
        Invoke-WebRequest -Uri $rawUrl -OutFile $destFile -ErrorAction Stop
        Write-Host "  [OK] $blobName" -ForegroundColor Green
        $orderedDownloads += [pscustomobject]@{
            Order = $orderNumber
            BlobName = $blobName
            FilePath = $destFile
            SourcePath = $item.path
        }
    } catch {
        Write-Host "  [FAIL] $blobName - $($_.Exception.Message)" -ForegroundColor Red
        $downloadFailed++
    }
}

if ($downloadFailed -gt 0) {
    Write-Host "`n$downloadFailed file(s) could not be fetched. Check URL/connection and re-run." -ForegroundColor Red
    exit 1
}

Write-Host "Lab instruction files ready [$($orderedDownloads.Count) files] [OK]" -ForegroundColor Green

$storageSuccess = $false
$storageRetryIndex = 0
do {
    $currentStorageName = if ($storageRetryIndex -eq 0) { $storageNameBase } else { "$storageNameBase$storageRetryIndex" }
    Write-Host "`nSetting up storage in $storageLocation..." -ForegroundColor Cyan
    $cmd = "az storage account create --name $currentStorageName --resource-group $RG --location $storageLocation --sku Standard_LRS --kind StorageV2 --allow-blob-public-access false -o none"
    $storageResult = Invoke-AzWithTimeout -CmdString $cmd -TimeoutSec 60

    if ($LASTEXITCODE -eq 0 -or $storageResult -match "already exists") {
        Write-Host "  Storage account: $currentStorageName [OK]" -ForegroundColor Green
       
        $storageKey = (az storage account keys list --account-name $currentStorageName --resource-group $RG --query "[0].value" -o tsv) | Select-Object -Last 1
        if ([string]::IsNullOrWhiteSpace($storageKey)) {
            Write-Host "Couldn't get storage key" -ForegroundColor Red
            Write-Host "  Cleaning up failed storage account..." -ForegroundColor Yellow
            az storage account delete --name $currentStorageName --resource-group $RG --yes -o none 2>&1 | Out-Null
            $storageLocation = Get-LocationPrompt -PromptMessage "Storage key retrieval failed. Select a DIFFERENT Region for Storage:" -DefaultLoc $storageLocation
            $storageRetryIndex++
            continue
        }
        $storageKey = $storageKey.Trim()
        $connString = "DefaultEndpointsProtocol=https;AccountName=$currentStorageName;AccountKey=$storageKey;EndpointSuffix=core.windows.net"

        az storage container create --name $container --account-name $currentStorageName --account-key $storageKey -o none 2>&1 | Out-Null
        Write-Host "  Container: $container [OK]" -ForegroundColor Green

        Write-Host "  Uploading lab instruction files to storage..." -NoNewline
        $failed = 0
        foreach ($f in $orderedDownloads) {
            az storage blob upload --account-name $currentStorageName --account-key $storageKey --container-name $container --name $f.BlobName --file $f.FilePath --overwrite $true -o none 2>&1 | Out-Null
            if ($LASTEXITCODE -ne 0) { $failed++ }
        }
        if ($failed -eq 0) {
            Write-Host " $($orderedDownloads.Count) files stored [OK]" -ForegroundColor Green
        } else {
            Write-Host " $failed file(s) failed to upload" -ForegroundColor Yellow
        }
        $storageName = $currentStorageName
        $storageSuccess = $true
    } else {
        Write-Host " [FAIL]" -ForegroundColor Red
        Write-Host " Error: $storageResult" -ForegroundColor Yellow
        Write-Host "  Cleaning up failed storage account..." -ForegroundColor Yellow
        az storage account delete --name $currentStorageName --resource-group $RG --yes -o none 2>&1 | Out-Null
        $storageLocation = Get-LocationPrompt -PromptMessage "Storage creation failed or timed out. Select a DIFFERENT Region for Storage:" -DefaultLoc $storageLocation
        $storageRetryIndex++
    }
} while (-not $storageSuccess)

$oaiSuccess = $false
$oaiRetryIndex = 0
$modelRetry = 0

do {
    $currentOaiName = if ($oaiRetryIndex -eq 0) { $oaiName } else { "$oaiName-$oaiRetryIndex" }
    Write-Host "`nSetting up Azure OpenAI resource $currentOaiName in $oaiLocation..." -ForegroundColor Cyan
   
    $cmdOai = "az cognitiveservices account create --name $currentOaiName --resource-group $RG --location $oaiLocation --kind OpenAI --sku S0 --custom-domain $currentOaiName --yes -o none"
    $oaiResult = Invoke-AzWithTimeout -CmdString $cmdOai -TimeoutSec 60

    if ($LASTEXITCODE -ne 0 -and $oaiResult -notmatch "already exists") {
        Write-Host " [FAIL]" -ForegroundColor Red
        Write-Host " Error: $oaiResult" -ForegroundColor Yellow
        Write-Host "  Cleaning up failed OpenAI resource..." -ForegroundColor Yellow
        az cognitiveservices account delete --name $currentOaiName --resource-group $RG --yes -o none 2>&1 | Out-Null
        az cognitiveservices account purge --name $currentOaiName --location $oaiLocation -o none 2>&1 | Out-Null
        $oaiLocation = Get-LocationPrompt -PromptMessage "OpenAI resource creation failed or timed out. Select a DIFFERENT Region for Azure OpenAI:" -DefaultLoc $oaiLocation
        $oaiRetryIndex++
        continue
    }

    Write-Host "  Resource Created/Exists [OK]" -ForegroundColor Green
    $OPENAI_ENDPOINT = "https://$currentOaiName.openai.azure.com"
    $OPENAI_KEY = (az cognitiveservices account keys list --name $currentOaiName --resource-group $RG --query "key1" -o tsv 2>$null).Trim()
   
    if ([string]::IsNullOrWhiteSpace($OPENAI_KEY)) {
        Write-Host "  Couldn't get key from $currentOaiName" -ForegroundColor Red
        Write-Host "  Cleaning up failed OpenAI resource..." -ForegroundColor Yellow
        az cognitiveservices account delete --name $currentOaiName --resource-group $RG --yes -o none 2>&1 | Out-Null
        az cognitiveservices account purge --name $currentOaiName --location $oaiLocation -o none 2>&1 | Out-Null
        $oaiLocation = Get-LocationPrompt -PromptMessage "Failed retrieving API key. Select a DIFFERENT Region for Azure OpenAI:" -DefaultLoc $oaiLocation
        $oaiRetryIndex++
        continue
    }

    Write-Host "  Deploying $ChatModel..." -NoNewline
    $ChatModelVersion = $modelVersions[$ChatModel]
    $cmdChat = "az cognitiveservices account deployment create --name $currentOaiName --resource-group $RG --deployment-name $ChatModel --model-name $ChatModel --model-version $ChatModelVersion --model-format OpenAI --sku-capacity 10 --sku-name `"GlobalStandard`" -o none"
    $deployChat = Invoke-AzWithTimeout -CmdString $cmdChat -TimeoutSec 60

    if ($LASTEXITCODE -ne 0 -and $deployChat -notmatch "already exists") {
        Write-Host " [FAIL]" -ForegroundColor Red
        Write-Host "   Azure Error: $deployChat" -ForegroundColor Red
       
        $modelRetry++
        if ($modelRetry -eq 1) {
            $exclude = @($ChatModel)
            $ChatModel = Get-ModelPrompt -PromptMessage "Deploying $ChatModel failed. Select a DIFFERENT Model to try:" -DefaultModel "gpt-4o-mini" -ExcludeModels $exclude
            continue
        } else {
            Write-Host "Model deployment failed twice. Your selected location does not support these models." -ForegroundColor Red
            Write-Host "  Cleaning up failed OpenAI resource..." -ForegroundColor Yellow
            az cognitiveservices account delete --name $currentOaiName --resource-group $RG --yes -o none 2>&1 | Out-Null
            az cognitiveservices account purge --name $currentOaiName --location $oaiLocation -o none 2>&1 | Out-Null
            $oaiLocation = Get-LocationPrompt -PromptMessage "Select a DIFFERENT Region for Azure OpenAI:" -DefaultLoc $oaiLocation
            $ChatModel = Get-ModelPrompt -PromptMessage "Select a Model for this new region:" -DefaultModel "gpt-4o-mini"
            $modelRetry = 0
            $oaiRetryIndex++
            continue
        }
    } else {
        Write-Host " done" -ForegroundColor Green
    }
   
    Write-Host "  Deploying $embedModel..." -NoNewline
    $cmdEmbed = "az cognitiveservices account deployment create --name $currentOaiName --resource-group $RG --deployment-name $embedModel --model-name `"text-embedding-ada-002`" --model-version `"2`" --model-format OpenAI --sku-capacity 120 --sku-name `"Standard`" -o none"
    $deployEmbed = Invoke-AzWithTimeout -CmdString $cmdEmbed -TimeoutSec 60

    if ($LASTEXITCODE -eq 0 -or $deployEmbed -match "already exists") {
        Write-Host " done" -ForegroundColor Green
    } else {
        Write-Host " [FAIL]" -ForegroundColor Yellow
        Write-Host "   Embedding deploy error: $deployEmbed" -ForegroundColor Yellow
        Write-Host "Embedding model deployment failed in region '$oaiLocation'. Selecting a different Azure OpenAI region." -ForegroundColor Red
        Write-Host "  Cleaning up failed OpenAI resource..." -ForegroundColor Yellow
        az cognitiveservices account delete --name $currentOaiName --resource-group $RG --yes -o none 2>&1 | Out-Null
        az cognitiveservices account purge --name $currentOaiName --location $oaiLocation -o none 2>&1 | Out-Null
        $oaiLocation = Get-LocationPrompt -PromptMessage "Select a DIFFERENT Region for Azure OpenAI (embedding model required for indexing):" -DefaultLoc $oaiLocation
        $oaiRetryIndex++
        continue
    }

    $embedDeploymentCheck = (az cognitiveservices account deployment show --name $currentOaiName --resource-group $RG --deployment-name $embedModel --query "name" -o tsv 2>$null | Select-Object -Last 1)
    if ([string]::IsNullOrWhiteSpace($embedDeploymentCheck)) {
        Write-Host "Embedding deployment '$embedModel' not found after deployment call. Retrying in another region." -ForegroundColor Red
        Write-Host "  Cleaning up failed OpenAI resource..." -ForegroundColor Yellow
        az cognitiveservices account delete --name $currentOaiName --resource-group $RG --yes -o none 2>&1 | Out-Null
        az cognitiveservices account purge --name $currentOaiName --location $oaiLocation -o none 2>&1 | Out-Null
        $oaiLocation = Get-LocationPrompt -PromptMessage "Select a DIFFERENT Region for Azure OpenAI (embedding deployment must exist):" -DefaultLoc $oaiLocation
        $oaiRetryIndex++
        continue
    }

    $oaiName = $currentOaiName
    $oaiSuccess = $true
} while (-not $oaiSuccess)

$searchSuccess = $false
$searchRetryIndex = 0
do {
    $currentSearchSvc = if ($searchRetryIndex -eq 0) { $searchSvc } else { "$searchSvc-$searchRetryIndex" }
    Write-Host "`nSetting up AI Search service in location: $searchLocation..." -ForegroundColor Cyan
    $cmdSearch = "az search service create --name $currentSearchSvc --resource-group $RG --location $searchLocation --sku basic -o none"
    $svcResult = Invoke-AzWithTimeout -CmdString $cmdSearch -TimeoutSec 60

    if ($LASTEXITCODE -ne 0 -and $svcResult -notmatch "already exists") {
        Write-Host " [FAIL]" -ForegroundColor Red
        Write-Host "  Error: $svcResult" -ForegroundColor Yellow
        Write-Host "  Cleaning up failed AI Search service..." -ForegroundColor Yellow
        az search service delete --name $currentSearchSvc --resource-group $RG --yes -o none 2>&1 | Out-Null
        $searchLocation = Get-LocationPrompt -PromptMessage "Search Service creation failed or timed out. Select a DIFFERENT Region specifically for Search:" -DefaultLoc $searchLocation
        $searchRetryIndex++
        continue
    }
   
    $searchKey = (az search admin-key show --resource-group $RG --service-name $currentSearchSvc --query "primaryKey" -o tsv) | Select-Object -Last 1
    if ([string]::IsNullOrWhiteSpace($searchKey)) {
        Write-Host "Couldn't get search admin key" -ForegroundColor Red
        Write-Host "  Cleaning up failed AI Search service..." -ForegroundColor Yellow
        az search service delete --name $currentSearchSvc --resource-group $RG --yes -o none 2>&1 | Out-Null
        $searchLocation = Get-LocationPrompt -PromptMessage "Failed to get admin key. Select a DIFFERENT Region specifically for Search:" -DefaultLoc $searchLocation
        $searchRetryIndex++
        continue
    }
   
    $searchKey = $searchKey.Trim()
    $searchEndpoint = "https://$currentSearchSvc.search.windows.net"
    $headers = @{ "Content-Type" = "application/json"; "api-key" = $searchKey }

    Write-Host "  Creating search index: $indexName..." -NoNewline
    $indexDef = @{
        name   = $indexName
        fields = @(
            @{ name="id";             type="Edm.String";              key=$true;  searchable=$true;  filterable=$true;  retrievable=$true; stored=$true; sortable=$false; facetable=$false; analyzer="keyword" }
            @{ name="parent_id";      type="Edm.String";              key=$false; searchable=$false; filterable=$true;  retrievable=$true; stored=$true; sortable=$false; facetable=$false }
            @{ name="lab_file";       type="Edm.String";              key=$false; searchable=$false; filterable=$true;  retrievable=$true; stored=$true; sortable=$false; facetable=$true  }
            @{ name="chunk_seq";      type="Edm.Int32";               key=$false; searchable=$false; filterable=$true;  retrievable=$true; stored=$true; sortable=$true;  facetable=$false }
            @{ name="content";        type="Edm.String";              key=$false; searchable=$true;  filterable=$false; retrievable=$true; stored=$true; sortable=$false; facetable=$false; analyzer="en.lucene" }
            @{ name="heading";        type="Edm.String";              key=$false; searchable=$true;  filterable=$false; retrievable=$true; stored=$true; sortable=$false; facetable=$false; analyzer="en.lucene" }
            @{ name="content_vector"; type="Collection(Edm.Single)";  key=$false; searchable=$true;  filterable=$false; retrievable=$false; stored=$true; sortable=$false; facetable=$false; dimensions=$embedDimensions; vectorSearchProfile="hnsw-profile" }
        )
        scoringProfiles = @()
        suggesters      = @()
        similarity      = @{ "@odata.type" = "#Microsoft.Azure.Search.BM25Similarity" }
        vectorSearch    = @{
            algorithms  = @( @{ name = "hnsw-algo"; kind = "hnsw"; hnswParameters = @{ metric="cosine"; m=4; efConstruction=400; efSearch=500 } } )
            profiles    = @( @{ name="hnsw-profile"; algorithm="hnsw-algo"; vectorizer="aoai-vectorizer" } )
            vectorizers = @(
                @{
                    name = "aoai-vectorizer"
                    kind = "azureOpenAI"
                    azureOpenAIParameters = @{ resourceUri = $OPENAI_ENDPOINT; deploymentId = $embedModel; apiKey = $OPENAI_KEY; modelName = $embedModel }
                }
            )
            compressions = @()
        }
    } | ConvertTo-Json -Depth 15

    $maxRetries = 5
    $retryCount = 0
    $indexCreated = $false

    while (-not $indexCreated -and $retryCount -lt $maxRetries) {
        try {
            Invoke-RestMethod -Uri "$searchEndpoint/indexes?api-version=2024-05-01-preview" -Method POST -Headers $headers -Body $indexDef -TimeoutSec 30 -ErrorAction Stop | Out-Null
            Write-Host " [OK]" -ForegroundColor Green
            $indexCreated = $true
        } catch {
            if ($null -ne $_.Exception.Response -and $_.Exception.Response.StatusCode.value__ -eq 409) {
                Write-Host " exists, recreating..." -NoNewline
                try { Invoke-RestMethod -Uri "$searchEndpoint/indexes/$indexName?api-version=2024-05-01-preview" -Method DELETE -Headers $headers -TimeoutSec 30 -ErrorAction Stop | Out-Null } catch { }
                Start-Sleep -Seconds 3
                try {
                    Invoke-RestMethod -Uri "$searchEndpoint/indexes?api-version=2024-05-01-preview" -Method POST -Headers $headers -Body $indexDef -TimeoutSec 30 -ErrorAction Stop | Out-Null
                    Write-Host " [OK]" -ForegroundColor Green
                    $indexCreated = $true
                } catch {
                    Write-Host " [FAIL]" -ForegroundColor Red
                    break
                }
            } else {
                if ($_.Exception.Message -match "timed out" -or $_.Exception.Message -match "remote name" -or $_.Exception.Message -match "refused") {
                    $retryCount++
                    Write-Host " Azure DNS warming up. Wait 15s ($retryCount/$maxRetries)..." -ForegroundColor Yellow -NoNewline
                    Start-Sleep -Seconds 15
                } else {
                    Write-Host " [FAIL] $($_.Exception.Message)" -ForegroundColor Red
                    break
                }
            }
        }
    }
    if (-not $indexCreated) {
        Write-Host " [FAIL] Index creation completely failed or timed out." -ForegroundColor Red
        Write-Host "  Cleaning up failed AI Search service..." -ForegroundColor Yellow
        az search service delete --name $currentSearchSvc --resource-group $RG --yes -o none 2>&1 | Out-Null
        $searchLocation = Get-LocationPrompt -PromptMessage "Search service data-plane unresponsive. Select a DIFFERENT Region specifically for Search:" -DefaultLoc $searchLocation
        $searchRetryIndex++
        continue
    }

    Write-Host "  Creating datasource..." -NoNewline
    $dsDef = @{
        name = $datasource; type = "azureblob"; credentials = @{ connectionString = $connString }; container = @{ name = $container; query = $null }
        dataChangeDetectionPolicy = @{ "@odata.type" = "#Microsoft.Azure.Search.HighWaterMarkChangeDetectionPolicy"; highWaterMarkColumnName = "metadata_storage_last_modified" }
    } | ConvertTo-Json -Depth 10
    try {
        Invoke-RestMethod -Uri "$searchEndpoint/datasources?api-version=2024-05-01-preview" -Method POST -Headers $headers -Body $dsDef -TimeoutSec 30 -ErrorAction Stop | Out-Null
        Write-Host " [OK]" -ForegroundColor Green
    } catch {
        if ($null -ne $_.Exception.Response -and $_.Exception.Response.StatusCode.value__ -eq 409) {
            Write-Host " [OK]" -ForegroundColor Green
        } else {
            Write-Host " [FAIL] Datasource error: $($_.Exception.Message)" -ForegroundColor Red
            Write-Host "  Cleaning up failed AI Search service..." -ForegroundColor Yellow
            az search service delete --name $currentSearchSvc --resource-group $RG --yes -o none 2>&1 | Out-Null
            $searchLocation = Get-LocationPrompt -PromptMessage "Search service failed creating datasource. Select a DIFFERENT Region specifically for Search:" -DefaultLoc $searchLocation
            $searchRetryIndex++
            continue
        }
    }

    Write-Host "  Creating skillset..." -NoNewline
    $skillsetDef = @{
        name = $skillset; description = "Embed with ada-002"
        skills = @(
            @{ "@odata.type"="#Microsoft.Skills.Text.SplitSkill"; name="split-skill"; context="/document"; defaultLanguageCode="en"; textSplitMode="pages"; maximumPageLength=400; pageOverlapLength=50; inputs=@(@{name="text";source="/document/content"}); outputs=@(@{name="textItems";targetName="pages"}) }
            @{ "@odata.type"="#Microsoft.Skills.Text.AzureOpenAIEmbeddingSkill"; name="embedding-skill"; context="/document/pages/*"; resourceUri=$OPENAI_ENDPOINT; apiKey=$OPENAI_KEY; deploymentId=$embedModel; modelName=$embedModel; dimensions=$embedDimensions; inputs=@(@{name="text";source="/document/pages/*"}); outputs=@(@{name="embedding";targetName="content_vector"}) }
        )
        indexProjections = @{
            selectors = @( @{ targetIndexName=$indexName; parentKeyFieldName="parent_id"; sourceContext="/document/pages/*"; mappings=@( @{name="content";source="/document/pages/*"}, @{name="content_vector";source="/document/pages/*/content_vector"}, @{name="lab_file";source="/document/metadata_storage_name"}, @{name="heading";source="/document/metadata_storage_name"} ) } )
            parameters = @{ projectionMode="skipIndexingParentDocuments" }
        }
    } | ConvertTo-Json -Depth 15
    try {
        Invoke-RestMethod -Uri "$searchEndpoint/skillsets?api-version=2024-05-01-preview" -Method POST -Headers $headers -Body $skillsetDef -TimeoutSec 30 -ErrorAction Stop | Out-Null
        Write-Host " [OK]" -ForegroundColor Green
    } catch {
        if ($null -ne $_.Exception.Response -and $_.Exception.Response.StatusCode.value__ -eq 409) {
            Write-Host " [OK]" -ForegroundColor Green
        } else {
            Write-Host " [FAIL] Skillset error: $($_.Exception.Message)" -ForegroundColor Red
            Write-Host "  Cleaning up failed AI Search service..." -ForegroundColor Yellow
            az search service delete --name $currentSearchSvc --resource-group $RG --yes -o none 2>&1 | Out-Null
            $searchLocation = Get-LocationPrompt -PromptMessage "Search service failed creating skillset. Select a DIFFERENT Region specifically for Search:" -DefaultLoc $searchLocation
            $searchRetryIndex++
            continue
        }
    }

    Write-Host "  Creating indexer..." -NoNewline
    $indexerDef = @{
        name = $indexer; dataSourceName = $datasource; skillsetName = $skillset; targetIndexName = $indexName; schedule = @{ interval="PT24H" }
        parameters = @{ configuration = @{ dataToExtract="contentAndMetadata"; parsingMode="default"; indexedFileNameExtensions=".md,.txt" } }
        fieldMappings = @( @{ sourceFieldName="metadata_storage_name"; targetFieldName="lab_file" } )
    } | ConvertTo-Json -Depth 10
    try {
        Invoke-RestMethod -Uri "$searchEndpoint/indexers?api-version=2024-05-01-preview" -Method POST -Headers $headers -Body $indexerDef -TimeoutSec 30 -ErrorAction Stop | Out-Null
        Write-Host " [OK]" -ForegroundColor Green
    } catch {
        if ($null -ne $_.Exception.Response -and $_.Exception.Response.StatusCode.value__ -eq 409) {
            Write-Host " [OK]" -ForegroundColor Green
        } else {
            Write-Host " [FAIL] Indexer error: $($_.Exception.Message)" -ForegroundColor Red
            Write-Host "  Cleaning up failed AI Search service..." -ForegroundColor Yellow
            az search service delete --name $currentSearchSvc --resource-group $RG --yes -o none 2>&1 | Out-Null
            $searchLocation = Get-LocationPrompt -PromptMessage "Search service failed creating indexer. Select a DIFFERENT Region specifically for Search:" -DefaultLoc $searchLocation
            $searchRetryIndex++
            continue
        }
    }

    Write-Host "  Running initial indexer execution..." -NoNewline
    try {
        Invoke-RestMethod -Uri "$searchEndpoint/indexers/$indexer/search.run?api-version=2024-05-01-preview" -Method POST -Headers $headers -TimeoutSec 30 -ErrorAction Stop | Out-Null
        Write-Host " [OK]" -ForegroundColor Green
    } catch {
        Write-Host " [FAIL] Could not start indexer run: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host "  Cleaning up failed AI Search service..." -ForegroundColor Yellow
        az search service delete --name $currentSearchSvc --resource-group $RG --yes -o none 2>&1 | Out-Null
        $searchLocation = Get-LocationPrompt -PromptMessage "Indexer run could not be triggered. Select a DIFFERENT Region specifically for Search:" -DefaultLoc $searchLocation
        $searchRetryIndex++
        continue
    }

    $indexerHealthy = $false
    for ($attempt = 1; $attempt -le 12; $attempt++) {
        Start-Sleep -Seconds 10
        try {
            $statusResponse = Invoke-RestMethod -Uri "$searchEndpoint/indexers/$indexer/status?api-version=2024-05-01-preview" -Method GET -Headers $headers -TimeoutSec 30 -ErrorAction Stop
            $lastResult = $statusResponse.lastResult
            if ($null -eq $lastResult) { continue }

            if ($lastResult.status -eq "success") {
                Write-Host "  Indexer run status: success | Documents indexed: $($lastResult.itemCount)" -ForegroundColor Green
                $indexerHealthy = $true
                break
            }

            if ($lastResult.status -eq "inProgress" -or $lastResult.status -eq "transientFailure") {
                continue
            }

            $errorMessage = $lastResult.errorMessage
            if ([string]::IsNullOrWhiteSpace($errorMessage) -and $lastResult.errors -and $lastResult.errors.Count -gt 0) {
                $errorMessage = $lastResult.errors[0].errorMessage
            }
            if ([string]::IsNullOrWhiteSpace($errorMessage)) {
                $errorMessage = "Unknown indexer failure."
            }
            Write-Host "  Indexer run failed: $errorMessage" -ForegroundColor Red
            break
        } catch {
            if ($attempt -eq 12) {
                Write-Host "  Unable to read indexer status: $($_.Exception.Message)" -ForegroundColor Red
            }
        }
    }

    if (-not $indexerHealthy) {
        Write-Host "Indexer validation failed. Recreating Search service in a different region." -ForegroundColor Red
        Write-Host "  Cleaning up failed AI Search service..." -ForegroundColor Yellow
        az search service delete --name $currentSearchSvc --resource-group $RG --yes -o none 2>&1 | Out-Null
        $searchLocation = Get-LocationPrompt -PromptMessage "Select a DIFFERENT Region specifically for Search:" -DefaultLoc $searchLocation
        $searchRetryIndex++
        continue
    }

    $searchSvc = $currentSearchSvc
    $searchSuccess = $true
} while (-not $searchSuccess)
Write-Host "`nAll done.`n" -ForegroundColor Green
Write-Host "Resources in $RG :"
Write-Host "  Storage:    $storageName ($storageLocation)"
Write-Host "  Search:     $searchSvc ($searchLocation)"
Write-Host "  OpenAI:     $oaiName ($oaiLocation)"
Write-Host "    models:  $ChatModel, $embedModel"
Write-Host "  AI Portal:  https://oai.azure.com/portal/`n"

Write-Host "Plug these into your Function App settings:" -ForegroundColor Cyan
Write-Host "  AZURE_SEARCH_ENDPOINT   = $searchEndpoint"
Write-Host "  AZURE_SEARCH_INDEX_NAME         = $indexName"
Write-Host "  AZURE_OPENAI_ENDPOINT           = $OPENAI_ENDPOINT"
Write-Host "  AZURE_OPENAI_KEY                = $OPENAI_KEY"
Write-Host "  CHAT_DEPLOYMENT                 = $ChatModel"
Write-Host "  EMBEDDING_DEPLOYMENT            = $embedModel"
Write-Host "  AZURE_STORAGE_CONNECTION_STRING = $connString"
