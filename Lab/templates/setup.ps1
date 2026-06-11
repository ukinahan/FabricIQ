param(
    [string] $DefaultLocation = "eastus",
    [string] $DefaultSku = "F2"
)

$ErrorActionPreference = "Stop"
$script:SubscriptionId = ""
$script:SubscriptionName = ""
if (Get-Variable -Name PSNativeCommandUseErrorActionPreference -ErrorAction SilentlyContinue) {
    $PSNativeCommandUseErrorActionPreference = $false
}

function Load-DotEnv {
    param([Parameter(Mandatory = $true)][string]$Path)

    if (-not (Test-Path -LiteralPath $Path)) {
        throw ".env file not found at '$Path'. Copy '.env.example' to '.env' and set values."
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

function Get-OptionalEnvValue {
    param([Parameter(Mandatory = $true)][string]$Name)

    $value = [Environment]::GetEnvironmentVariable($Name)
    if ([string]::IsNullOrWhiteSpace($value)) {
        return $null
    }
    return $value.Trim()
}

function Get-OptionalEnvInt {
    param(
        [Parameter(Mandatory = $true)][string]$Name,
        [Parameter(Mandatory = $true)][int]$DefaultValue
    )

    $value = Get-OptionalEnvValue -Name $Name
    if ([string]::IsNullOrWhiteSpace($value)) {
        return $DefaultValue
    }

    $parsed = 0
    if (-not [int]::TryParse($value, [ref]$parsed)) {
        Write-Host "Invalid integer in .env for '$Name': '$value'. Using default $DefaultValue." -ForegroundColor Yellow
        return $DefaultValue
    }

    return $parsed
}

function Get-OptionalEnvArray {
    param([Parameter(Mandatory = $true)][string]$Name)

    $value = Get-OptionalEnvValue -Name $Name
    if ([string]::IsNullOrWhiteSpace($value)) {
        return @()
    }

    return @(
        $value -split '[,;]' |
        ForEach-Object { $_.Trim() } |
        Where-Object { -not [string]::IsNullOrWhiteSpace($_) }
    )
}

function Get-SetupConfiguration {
    return @{
        DefaultLocation = Get-OptionalEnvValue -Name "DEFAULT_LOCATION"
        DefaultSku = Get-OptionalEnvValue -Name "DEFAULT_SKU"
        CapacitySkuTier = Get-OptionalEnvValue -Name "FABRIC_CAPACITY_SKU_TIER"
        CapacityLocation = Get-OptionalEnvValue -Name "FABRIC_CAPACITY_LOCATION"
        CapacitySku = Get-OptionalEnvValue -Name "FABRIC_CAPACITY_SKU"
        CapacityNamePrefix = Get-OptionalEnvValue -Name "FABRIC_CAPACITY_NAME_PREFIX"
        CapacityAdministrators = Get-OptionalEnvArray -Name "FABRIC_CAPACITY_ADMINISTRATORS"
        CapacityTemplateFile = Get-OptionalEnvValue -Name "FABRIC_CAPACITY_TEMPLATE_FILE"
        NotebookOutputPath = Get-OptionalEnvValue -Name "NOTEBOOK_OUTPUT_PATH"
        OntologyOutputPath = Get-OptionalEnvValue -Name "ONTOLOGY_OUTPUT_PATH"
        NotebookBlobPattern = Get-OptionalEnvValue -Name "NOTEBOOK_BLOB_PATTERN"
        OntologyBlobPattern = Get-OptionalEnvValue -Name "ONTOLOGY_BLOB_PATTERN"
        DownloadRetryCount = Get-OptionalEnvInt -Name "ASSET_DOWNLOAD_RETRY_COUNT" -DefaultValue 3
        DownloadRetryDelaySeconds = Get-OptionalEnvInt -Name "ASSET_DOWNLOAD_RETRY_DELAY_SECONDS" -DefaultValue 2
        UrlMap = @{
            "Notebook/Create Ontology from Package.ipynb" = Get-RequiredEnvValue -Name "BLOB_NOTEBOOK_CREATE_ONTOLOGY_FROM_PACKAGE"
            "Notebook/Generate Ontology Data.ipynb" = Get-RequiredEnvValue -Name "BLOB_NOTEBOOK_GENERATE_ONTOLOGY_DATA"
            "Ontology/fabriciq_ontology_accelerator-0.1.0-py3-none-any.whl" = Get-RequiredEnvValue -Name "BLOB_ONTOLOGY_ACCELERATOR_WHL"
            "Ontology/retail_ontology_package.iq.zip" = Get-RequiredEnvValue -Name "BLOB_ONTOLOGY_RETAIL_PACKAGE_ZIP"
            "Ontology/Zava Black Friday Return Policy.docx" = Get-RequiredEnvValue -Name "BLOB_ONTOLOGY_ZAVA_RETURN_POLICY_DOCX"
        }
    }
}

function New-AccessErrorMessage {
    param(
        [string] $Action,
        [string] $Details = ""
    )

    $subInfo = if ($script:SubscriptionId) { "'$($script:SubscriptionName)' ($($script:SubscriptionId))" } else { "the active subscription" }
    $base = "Unable to $Action in subscription $subInfo. You need enough permissions (Reader to view, Contributor/Owner to create resources). If your subscription doesn't support Fabric capacity, please upgrade your subscription/SKU or ask your Azure admin."
    if ([string]::IsNullOrWhiteSpace($Details)) { return $base }
    return "$base`nDetails: $Details"
}

function Test-AzCli {
    if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
        throw "Azure CLI (az) is not installed. Install it first: https://aka.ms/installazurecli"
    }

    $accountJson = az account show -o json 2>$null
    if ($LASTEXITCODE -ne 0) {
        throw "You are not logged in. Run 'az login' and re-run this script."
    }

    $account = $accountJson | ConvertFrom-Json
    if ($account.state -ne "Enabled") {
        $enabledSubId = (az account list --query "[?state=='Enabled'] | [0].id" -o tsv 2>$null).Trim()
        if ([string]::IsNullOrWhiteSpace($enabledSubId)) {
            throw "No enabled Azure subscription found for your account. Please upgrade/activate a subscription and re-run."
        }

        az account set --subscription $enabledSubId -o none 2>$null
        $accountJson = az account show -o json 2>$null
        if ($LASTEXITCODE -ne 0) {
            throw "Could not switch to an enabled subscription automatically. Run 'az account set --subscription <id>' and re-run."
        }
        $account = $accountJson | ConvertFrom-Json
    }

    $script:SubscriptionId = $account.id
    $script:SubscriptionName = $account.name
    Write-Host "Using subscription: $($script:SubscriptionName) ($($script:SubscriptionId))" -ForegroundColor Green
}

function Test-SubscriptionAccess {
    $rgListCheck = az group list --query "[0].name" -o tsv 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw (New-AccessErrorMessage -Action "list resource groups" -Details ($rgListCheck | Out-String).Trim())
    }

    $capacityListCheck = az resource list --resource-type "Microsoft.Fabric/capacities" --query "[0].name" -o tsv 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw (New-AccessErrorMessage -Action "list Fabric capacities" -Details ($capacityListCheck | Out-String).Trim())
    }
}

function Get-ChoiceIndex {
    param(
        [string] $Prompt,
        [int] $MaxIndex,
        [int] $DefaultIndex = 0
    )

    $answer = Read-Host "$Prompt (default: $DefaultIndex)"
    if ([string]::IsNullOrWhiteSpace($answer)) {
        return $DefaultIndex
    }

    if ($answer -match '^\d+$') {
        $parsed = [int]$answer
        if ($parsed -ge 0 -and $parsed -le $MaxIndex) {
            return $parsed
        }
    }

    Write-Host "Invalid choice. Using default: $DefaultIndex" -ForegroundColor Yellow
    return $DefaultIndex
}

function New-FabricCapacityName {
    param([string] $Prefix = "fabriciq")

    $safePrefix = ($Prefix -replace '[^a-zA-Z0-9]', '').ToLower()
    if ([string]::IsNullOrWhiteSpace($safePrefix)) { $safePrefix = "fabriciq" }
    if ($safePrefix.Length -gt 12) { $safePrefix = $safePrefix.Substring(0, 12) }

    $timestamp = Get-Date -Format "yyMMddHHmmss"
    $randomSuffix = Get-Random -Minimum 1000 -Maximum 9999
    return "$safePrefix$timestamp$randomSuffix"
}

function Get-ResourceGroups {
    $rowsJson = az group list --query "[].{name:name,location:location}" -o json 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw (New-AccessErrorMessage -Action "read resource groups" -Details ($rowsJson | Out-String).Trim())
    }

    $rows = $rowsJson | ConvertFrom-Json
    if ($null -eq $rows) { return @() }
    return @($rows | Sort-Object name)
}

function Get-AllFabricCapacities {
    $query = "[].{name:name,location:location,id:id,resourceGroup:resourceGroup,sku:sku.name}"
    $rowsJson = az resource list --resource-type "Microsoft.Fabric/capacities" --query $query -o json 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw (New-AccessErrorMessage -Action "read Fabric capacities" -Details ($rowsJson | Out-String).Trim())
    }

    $rows = $rowsJson | ConvertFrom-Json
    if ($null -eq $rows) { return @() }
    return @($rows | Sort-Object resourceGroup, name)
}

function Get-FabricCapacities {
    param([string] $ResourceGroupName)

    $query = "[].{name:name,location:location,id:id,resourceGroup:resourceGroup,sku:sku.name}"
    $rowsJson = az resource list --resource-group $ResourceGroupName --resource-type "Microsoft.Fabric/capacities" --query $query -o json 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw (New-AccessErrorMessage -Action "read Fabric capacities in resource group '$ResourceGroupName'" -Details ($rowsJson | Out-String).Trim())
    }

    $rows = $rowsJson | ConvertFrom-Json
    if ($null -eq $rows) { return @() }
    return @($rows | Sort-Object name)
}

function Select-OrCreateResourceGroup {
    param(
        [array] $ExistingGroups,
        [string] $FallbackLocation
    )

    if ($ExistingGroups.Count -eq 0) {
        Write-Host "No resource groups found. Creating one now." -ForegroundColor Yellow
        $newName = Read-Host "Enter new resource group name"
        if ([string]::IsNullOrWhiteSpace($newName)) {
            throw "Resource group name is required."
        }

        $newLocation = Read-Host "Enter Azure region for resource group (default: $FallbackLocation)"
        if ([string]::IsNullOrWhiteSpace($newLocation)) { $newLocation = $FallbackLocation }

        $rgCreate = az group create --name $newName --location $newLocation -o none 2>&1
        if ($LASTEXITCODE -ne 0) {
            throw (New-AccessErrorMessage -Action "create resource group '$newName'" -Details ($rgCreate | Out-String).Trim())
        }
        return @{ Name = $newName; Location = $newLocation }
    }

    Write-Host "`nSelect a resource group:" -ForegroundColor Cyan
    for ($i = 0; $i -lt $ExistingGroups.Count; $i++) {
        Write-Host "[$i] $($ExistingGroups[$i].name) ($($ExistingGroups[$i].location))"
    }

    $createIndex = $ExistingGroups.Count
    Write-Host "[$createIndex] Create a new resource group"

    $pick = Get-ChoiceIndex -Prompt "Choose an option" -MaxIndex $createIndex -DefaultIndex 0
    if ($pick -eq $createIndex) {
        $newName = Read-Host "Enter new resource group name"
        if ([string]::IsNullOrWhiteSpace($newName)) {
            throw "Resource group name is required."
        }

        $newLocation = Read-Host "Enter Azure region for resource group (default: $FallbackLocation)"
        if ([string]::IsNullOrWhiteSpace($newLocation)) { $newLocation = $FallbackLocation }

        $rgCreate = az group create --name $newName --location $newLocation -o none 2>&1
        if ($LASTEXITCODE -ne 0) {
            throw (New-AccessErrorMessage -Action "create resource group '$newName'" -Details ($rgCreate | Out-String).Trim())
        }
        return @{ Name = $newName; Location = $newLocation }
    }

    return @{ Name = $ExistingGroups[$pick].name; Location = $ExistingGroups[$pick].location }
}

function Deploy-FabricCapacity {
    param(
        [string] $ResourceGroupName,
        [string] $ResourceGroupLocation,
        [string] $DefaultSkuName,
        [array] $AllCapacities,
        [hashtable] $Config
    )

    $capacitiesInSelectedRg = Get-FabricCapacities -ResourceGroupName $ResourceGroupName

    if ($capacitiesInSelectedRg.Count -ge 1) {
        Write-Host "`nSelect a Fabric capacity in '$ResourceGroupName':" -ForegroundColor Cyan
        for ($i = 0; $i -lt $capacitiesInSelectedRg.Count; $i++) {
            Write-Host "[$i] $($capacitiesInSelectedRg[$i].name) (SKU: $($capacitiesInSelectedRg[$i].sku), Location: $($capacitiesInSelectedRg[$i].location))"
        }

        $createIndex = $capacitiesInSelectedRg.Count
        Write-Host "[$createIndex] Create a new Fabric capacity"

        $pick = Get-ChoiceIndex -Prompt "Choose an option" -MaxIndex $createIndex -DefaultIndex 0
        if ($pick -lt $createIndex) {
            return $capacitiesInSelectedRg[$pick]
        }
    }

    if ($capacitiesInSelectedRg.Count -eq 0 -and $AllCapacities.Count -gt 0) {
        Write-Host "`nNo Fabric capacity exists in '$ResourceGroupName'." -ForegroundColor Yellow
        Write-Host "Select an existing Fabric capacity from another RG, or create a new one:" -ForegroundColor Cyan

        for ($i = 0; $i -lt $AllCapacities.Count; $i++) {
            Write-Host "[$i] $($AllCapacities[$i].name) (RG: $($AllCapacities[$i].resourceGroup), SKU: $($AllCapacities[$i].sku), Location: $($AllCapacities[$i].location))"
        }

        $createIndex = $AllCapacities.Count
        Write-Host "[$createIndex] Create a new Fabric capacity in '$ResourceGroupName'"

        $pick = Get-ChoiceIndex -Prompt "Choose an option" -MaxIndex $createIndex -DefaultIndex 0
        if ($pick -lt $createIndex) {
            return $AllCapacities[$pick]
        }
    }

    Write-Host "Creating a new Fabric capacity in '$ResourceGroupName'..." -ForegroundColor Yellow

    $sku = if ($Config.CapacitySku) { $Config.CapacitySku } else { $DefaultSkuName }
    Write-Host "Using default SKU: $sku" -ForegroundColor Green

    $capacityLocation = if ($Config.CapacityLocation) { $Config.CapacityLocation } else { $ResourceGroupLocation }
    Write-Host "Using default capacity location: $capacityLocation" -ForegroundColor Green

    $prefixSource = if ($Config.CapacityNamePrefix) { $Config.CapacityNamePrefix } else { ($ResourceGroupName -replace '^rg-', '') }
    $capacityName = New-FabricCapacityName -Prefix $prefixSource
    Write-Host "Generated unique Fabric capacity name: $capacityName" -ForegroundColor Green

    $upn = az account show --query user.name -o tsv 2>$null
    if ([string]::IsNullOrWhiteSpace($upn)) {
        throw "Could not determine signed-in user UPN for Fabric capacity administration members."
    }
    $adminMembers = if ($Config.CapacityAdministrators.Count -gt 0) { $Config.CapacityAdministrators } else { @($upn) }

    $templateFileName = if ($Config.CapacityTemplateFile) { $Config.CapacityTemplateFile } else { "fabric-capacity.bicep" }
    $templateFile = if ([System.IO.Path]::IsPathRooted($templateFileName)) { $templateFileName } else { Join-Path $PSScriptRoot $templateFileName }
    if (-not (Test-Path $templateFile)) {
        throw "Missing template file: $templateFile"
    }

    $deployed = $false
    while (-not $deployed) {
        $deploymentName = "fabric-capacity-{0}" -f (Get-Date -Format "yyyyMMddHHmmss")

        $paramsFile = [System.IO.Path]::ChangeExtension([System.IO.Path]::GetTempFileName(), ".json")
        $paramsObject = @{
            '$schema' = "https://schema.management.azure.com/schemas/2019-04-01/deploymentParameters.json#"
            contentVersion = "1.0.0.0"
            parameters = @{
                capacityName = @{ value = $capacityName }
                capacityLocation = @{ value = $capacityLocation }
                skuName = @{ value = $sku }
                skuTier = @{ value = (if ($Config.CapacitySkuTier) { $Config.CapacitySkuTier } else { "Fabric" }) }
                administrators = @{ value = $adminMembers }
            }
        }
        $paramsObject | ConvertTo-Json -Depth 10 | Set-Content -Path $paramsFile -Encoding UTF8

        try {
            $deployResult = az deployment group create `
                --name $deploymentName `
                --resource-group $ResourceGroupName `
                --template-file $templateFile `
                --parameters "@$paramsFile" `
                --only-show-errors `
                -o none 2>&1
        } finally {
            Remove-Item -LiteralPath $paramsFile -Force -ErrorAction SilentlyContinue
        }

        if ($LASTEXITCODE -eq 0) {
            $deployed = $true
            continue
        }

        $deployErrorText = ($deployResult | Out-String).Trim()
        if ($deployErrorText -match "(?i)occupied|already exists|Conflict") {
            Write-Host "Capacity name '$capacityName' is unavailable. Generating another unique name..." -ForegroundColor Yellow
            $capacityName = New-FabricCapacityName -Prefix $prefixSource
            Write-Host "Retrying with: $capacityName" -ForegroundColor Yellow
            continue
        }
        if ($deployErrorText -match "(?i)AuthorizationFailed|PermissionDenied|LinkedAuthorizationFailed") {
            throw (New-AccessErrorMessage -Action "create Fabric capacity '$capacityName'" -Details $deployErrorText)
        }
        if ($deployErrorText -match "(?i)not supported|not available|SkuNotAvailable|quota|OperationNotAllowed|offer") {
            Write-Host "Capacity creation failed for location '$capacityLocation' due to subscription quota/region support limits." -ForegroundColor Yellow
            $newLocation = Read-Host "Enter a different capacity location to retry (or press Enter to stop)"
            if ([string]::IsNullOrWhiteSpace($newLocation)) {
                throw "Fabric capacity deployment failed because the current subscription/SKU does not support this capacity in the selected region or SKU. Please upgrade your subscription/SKU or select a supported region/SKU.`nDetails: $deployErrorText"
            }
            $capacityLocation = $newLocation.Trim().ToLower()
            Write-Host "Retrying with capacity location: $capacityLocation" -ForegroundColor Yellow
            continue
        }
        throw "Fabric capacity deployment failed.`nDetails: $deployErrorText"
    }

    $created = az resource show --resource-group $ResourceGroupName --resource-type "Microsoft.Fabric/capacities" --name $capacityName --query "{name:name,location:location,id:id,resourceGroup:resourceGroup,sku:sku.name}" -o json | ConvertFrom-Json
    if ($null -eq $created) {
        throw "Fabric capacity was deployed but could not be queried."
    }

    return $created
}

function Download-LabAssets {
    param([hashtable]$Config)

    $urlMap = $Config.UrlMap
    $notebookPath = if ($Config.NotebookOutputPath) { $Config.NotebookOutputPath } else { "C:\FabricIQLab\Notebooks" }
    $ontologyPath = if ($Config.OntologyOutputPath) { $Config.OntologyOutputPath } else { "C:\FabricIQLab\Ontology" }
    $notebookPattern = if ($Config.NotebookBlobPattern) { $Config.NotebookBlobPattern } else { "Notebook/*" }
    $ontologyPattern = if ($Config.OntologyBlobPattern) { $Config.OntologyBlobPattern } else { "Ontology/*" }
    $maxAttempts = if ($Config.DownloadRetryCount -gt 0) { $Config.DownloadRetryCount } else { 3 }
    $retryDelaySeconds = if ($Config.DownloadRetryDelaySeconds -ge 0) { $Config.DownloadRetryDelaySeconds } else { 2 }

    New-Item -ItemType Directory -Path $notebookPath -Force | Out-Null

    function Download-PublicBlobFile {
        param(
            [string] $Uri,
            [string] $OutFile,
            [string] $Label
        )

        for ($attempt = 1; $attempt -le $maxAttempts; $attempt++) {
            try {
                Invoke-WebRequest -Uri $Uri -OutFile $OutFile -UseBasicParsing -ErrorAction Stop | Out-Null
                Write-Host "$Label downloaded"
                return
            } catch {
                if ($attempt -eq $maxAttempts) {
                    throw "Failed to download '$Label' after $maxAttempts attempts.`nDetails: $($_.Exception.Message)"
                }
                Start-Sleep -Seconds $retryDelaySeconds
            }
        }
    }

    $urlMap.Keys | Where-Object { $_ -like $notebookPattern } | ForEach-Object {
        $name = Split-Path $_ -Leaf
        $blobUrl = $urlMap[$_]
        $blobUrl = $blobUrl -replace ' ', '%20'
        Download-PublicBlobFile -Uri $blobUrl -OutFile (Join-Path $notebookPath $name) -Label $name
    }

    New-Item -ItemType Directory -Path $ontologyPath -Force | Out-Null

    $urlMap.Keys | Where-Object { $_ -like $ontologyPattern } | ForEach-Object {
        $name = Split-Path $_ -Leaf
        $blobUrl = $urlMap[$_]
        $blobUrl = $blobUrl -replace ' ', '%20'
        Download-PublicBlobFile -Uri $blobUrl -OutFile (Join-Path $ontologyPath $name) -Label $name
    }
}

$envPath = Join-Path $PSScriptRoot ".env"
Load-DotEnv -Path $envPath
$config = Get-SetupConfiguration

$effectiveDefaultLocation = if ($config.DefaultLocation) { $config.DefaultLocation } else { $DefaultLocation }
$effectiveDefaultSku = if ($config.DefaultSku) { $config.DefaultSku } else { $DefaultSku }

Test-AzCli
Test-SubscriptionAccess

$allResourceGroups = Get-ResourceGroups
$allCapacities = Get-AllFabricCapacities

Write-Host "Preparing Azure resource group + Fabric capacity..." -ForegroundColor Cyan
$selectedRg = Select-OrCreateResourceGroup -ExistingGroups $allResourceGroups -FallbackLocation $effectiveDefaultLocation
$selectedCapacity = Deploy-FabricCapacity -ResourceGroupName $selectedRg.Name -ResourceGroupLocation $selectedRg.Location -DefaultSkuName $effectiveDefaultSku -AllCapacities $allCapacities -Config $config

if ($selectedCapacity.resourceGroup -and ($selectedCapacity.resourceGroup -ne $selectedRg.Name)) {
    $matchedRg = az group show --name $selectedCapacity.resourceGroup --query "{name:name,location:location}" -o json | ConvertFrom-Json
    if ($matchedRg) {
        $selectedRg = @{ Name = $matchedRg.name; Location = $matchedRg.location }
    }
}

Write-Host "`nUsing Resource Group : $($selectedRg.Name) ($($selectedRg.Location))" -ForegroundColor Green
Write-Host "Using Fabric Capacity: $($selectedCapacity.name)" -ForegroundColor Green

Write-Host "`nDownloading lab assets..." -ForegroundColor Cyan
Download-LabAssets -Config $config
Write-Host "Setup complete." -ForegroundColor Green
