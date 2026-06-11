[CmdletBinding()]
param(
    [string]$TemplateFile = "",
    [string]$Location,
    [string]$FoundryHubName,
    [string]$FoundryProjectName,
    [string]$OpenAiDeploymentName = "gpt-4o",
    [string]$OpenAiModelName = "gpt-4o",
    [string]$OpenAiModelVersion = "2024-11-20",
    [int]$OpenAiDeploymentCapacity = 10,
    [string]$OpenAiDeploymentSkuName = "GlobalStandard",
    [bool]$ConfigureFoundryUsers = $true,
    [switch]$SkipUserCreation,
    [string]$Ashley_Lab01UserPrincipalName = "",
    [string]$Robin_Lab01UserPrincipalName = "",
    [string]$Ryan_Lab0101UserPrincipalName = "",
    [string]$DefaultUserPassword = "ChangeM3Now!234"
)

$ErrorActionPreference = "Stop"
$scriptDir = if ($PSScriptRoot) { $PSScriptRoot } elseif ($MyInvocation.MyCommand.Path) { Split-Path -Parent $MyInvocation.MyCommand.Path } else { (Get-Location).Path }

function Load-DotEnv {
    param([Parameter(Mandatory = $true)][string]$Path)

    if (-not (Test-Path -LiteralPath $Path)) {
        throw ".env file not found at '$Path'. Copy '.env.example' to '.env' and set all blob URL values."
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
    return $value.Trim()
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

    Write-Host "Invalid integer in .env for '$Name': '$raw'. Using default $DefaultValue." -ForegroundColor Yellow
    return $DefaultValue
}

function Get-EnvBoolOrDefault {
    param(
        [Parameter(Mandatory = $true)][string]$Name,
        [Parameter(Mandatory = $true)][bool]$DefaultValue
    )

    $raw = [Environment]::GetEnvironmentVariable($Name)
    if ([string]::IsNullOrWhiteSpace($raw)) {
        return $DefaultValue
    }

    $normalized = $raw.Trim().ToLowerInvariant()
    switch ($normalized) {
        "true" { return $true }
        "1" { return $true }
        "yes" { return $true }
        "y" { return $true }
        "false" { return $false }
        "0" { return $false }
        "no" { return $false }
        "n" { return $false }
        default {
            Write-Host "Invalid boolean in .env for '$Name': '$raw'. Using default $DefaultValue." -ForegroundColor Yellow
            return $DefaultValue
        }
    }
}

$envPath = Join-Path $scriptDir ".env"
Load-DotEnv -Path $envPath

if ([string]::IsNullOrWhiteSpace($TemplateFile)) {
    $templateFromEnv = Get-EnvValueOrDefault -Name "TEMPLATE_FILE_PATH" -DefaultValue "main.bicep"
    $TemplateFile = if ([System.IO.Path]::IsPathRooted($templateFromEnv)) { $templateFromEnv } else { Join-Path $scriptDir $templateFromEnv }
}

$FoundryHubPrefix = Get-EnvValueOrDefault -Name "FOUNDRY_HUB_NAME_PREFIX" -DefaultValue "aihub"
$FoundryProjectPrefix = Get-EnvValueOrDefault -Name "FOUNDRY_PROJECT_NAME_PREFIX" -DefaultValue "aiproj"
$DeploymentNamePrefix = Get-EnvValueOrDefault -Name "DEPLOYMENT_NAME_PREFIX" -DefaultValue "foundry-bootstrap"
$FoundrySkuName = Get-EnvValueOrDefault -Name "FOUNDRY_SKU_NAME" -DefaultValue "S0"
$FoundryKind = Get-EnvValueOrDefault -Name "FOUNDRY_KIND" -DefaultValue "AIServices"
$FoundryPublicNetworkAccess = Get-EnvValueOrDefault -Name "FOUNDRY_PUBLIC_NETWORK_ACCESS" -DefaultValue "Enabled"
$FoundryDisableLocalAuth = Get-EnvBoolOrDefault -Name "FOUNDRY_DISABLE_LOCAL_AUTH" -DefaultValue $false
$FoundryAllowProjectManagement = Get-EnvBoolOrDefault -Name "FOUNDRY_ALLOW_PROJECT_MANAGEMENT" -DefaultValue $true
$FoundryHubIdentityType = Get-EnvValueOrDefault -Name "FOUNDRY_HUB_IDENTITY_TYPE" -DefaultValue "SystemAssigned"
$FoundryProjectIdentityType = Get-EnvValueOrDefault -Name "FOUNDRY_PROJECT_IDENTITY_TYPE" -DefaultValue "SystemAssigned"
$OpenAiModelFormat = Get-EnvValueOrDefault -Name "OPENAI_MODEL_FORMAT" -DefaultValue "OpenAI"
$NotebookOutputPath = Get-EnvValueOrDefault -Name "NOTEBOOK_OUTPUT_PATH" -DefaultValue "C:\FabricIQLab\Notebooks"
$OntologyOutputPath = Get-EnvValueOrDefault -Name "ONTOLOGY_OUTPUT_PATH" -DefaultValue "C:\FabricIQLab\Ontology"
$NotebookBlobPattern = Get-EnvValueOrDefault -Name "NOTEBOOK_BLOB_PATTERN" -DefaultValue "Notebook/*"
$OntologyBlobPattern = Get-EnvValueOrDefault -Name "ONTOLOGY_BLOB_PATTERN" -DefaultValue "Ontology/*"
$UserProvisionScriptPath = Get-EnvValueOrDefault -Name "USER_PROVISION_SCRIPT_PATH" -DefaultValue "create_users.ps1"
$userProvisionScript = if ([System.IO.Path]::IsPathRooted($UserProvisionScriptPath)) { $UserProvisionScriptPath } else { Join-Path $scriptDir $UserProvisionScriptPath }

if (-not $PSBoundParameters.ContainsKey("Location")) {
    $Location = Get-EnvValueOrDefault -Name "DEPLOYMENT_LOCATION" -DefaultValue ""
}
if (-not $PSBoundParameters.ContainsKey("FoundryHubName")) {
    $FoundryHubName = Get-EnvValueOrDefault -Name "FOUNDRY_HUB_NAME" -DefaultValue ""
}
if (-not $PSBoundParameters.ContainsKey("FoundryProjectName")) {
    $FoundryProjectName = Get-EnvValueOrDefault -Name "FOUNDRY_PROJECT_NAME" -DefaultValue ""
}
if (-not $PSBoundParameters.ContainsKey("OpenAiDeploymentName")) {
    $OpenAiDeploymentName = Get-EnvValueOrDefault -Name "OPENAI_DEPLOYMENT_NAME" -DefaultValue $OpenAiDeploymentName
}
if (-not $PSBoundParameters.ContainsKey("OpenAiModelName")) {
    $OpenAiModelName = Get-EnvValueOrDefault -Name "OPENAI_MODEL_NAME" -DefaultValue $OpenAiModelName
}
if (-not $PSBoundParameters.ContainsKey("OpenAiModelVersion")) {
    $OpenAiModelVersion = Get-EnvValueOrDefault -Name "OPENAI_MODEL_VERSION" -DefaultValue $OpenAiModelVersion
}
if (-not $PSBoundParameters.ContainsKey("OpenAiDeploymentCapacity")) {
    $OpenAiDeploymentCapacity = Get-EnvIntOrDefault -Name "OPENAI_DEPLOYMENT_CAPACITY" -DefaultValue $OpenAiDeploymentCapacity
}
if (-not $PSBoundParameters.ContainsKey("OpenAiDeploymentSkuName")) {
    $OpenAiDeploymentSkuName = Get-EnvValueOrDefault -Name "OPENAI_DEPLOYMENT_SKU_NAME" -DefaultValue $OpenAiDeploymentSkuName
}
if (-not $PSBoundParameters.ContainsKey("ConfigureFoundryUsers")) {
    $ConfigureFoundryUsers = Get-EnvBoolOrDefault -Name "CONFIGURE_FOUNDRY_USERS" -DefaultValue $ConfigureFoundryUsers
}
if (-not $PSBoundParameters.ContainsKey("Ashley_Lab01UserPrincipalName")) {
    $Ashley_Lab01UserPrincipalName = Get-EnvValueOrDefault -Name "ASHLEY_LAB01_USER_PRINCIPAL_NAME" -DefaultValue $Ashley_Lab01UserPrincipalName
}
if (-not $PSBoundParameters.ContainsKey("Robin_Lab01UserPrincipalName")) {
    $Robin_Lab01UserPrincipalName = Get-EnvValueOrDefault -Name "ROBIN_LAB01_USER_PRINCIPAL_NAME" -DefaultValue $Robin_Lab01UserPrincipalName
}
if (-not $PSBoundParameters.ContainsKey("Ryan_Lab0101UserPrincipalName")) {
    $Ryan_Lab0101UserPrincipalName = Get-EnvValueOrDefault -Name "RYAN_LAB01_USER_PRINCIPAL_NAME" -DefaultValue $Ryan_Lab0101UserPrincipalName
}
if (-not $PSBoundParameters.ContainsKey("DefaultUserPassword")) {
    $DefaultUserPassword = Get-EnvValueOrDefault -Name "DEFAULT_USER_PASSWORD" -DefaultValue $DefaultUserPassword
}

if ($SkipUserCreation) {
    $ConfigureFoundryUsers = $false
}

function Require-AzCli {
    if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
        throw "Azure CLI (az) is not installed or not available in PATH."
    }
}

function Invoke-AzCliStrict {
    param(
        [Parameter(Mandatory = $true)][string[]]$Args,
        [Parameter(Mandatory = $true)][string]$Action,
        [switch]$AllowFailure
    )

    $rawOutput = @()
    $exitCode = 1
    $oldNativeErrPref = $PSNativeCommandUseErrorActionPreference
    $PSNativeCommandUseErrorActionPreference = $false
    try {
        $rawOutput = & az @Args 2>&1
        $exitCode = $LASTEXITCODE
    } catch {
        $rawOutput = @($_.Exception.Message)
        $exitCode = 1
    } finally {
        $PSNativeCommandUseErrorActionPreference = $oldNativeErrPref
    }
    $text = (($rawOutput | ForEach-Object { $_.ToString() }) -join "`n").Trim()

    if ($exitCode -ne 0 -and -not $AllowFailure) {
        throw "$Action failed.`n$text"
    }

    return [PSCustomObject]@{
        ExitCode = $exitCode
        Text     = $text
    }
}

function Ensure-Login {
    $accountResult = Invoke-AzCliStrict -Args @("account", "show", "--only-show-errors", "-o", "json") -Action "Checking Azure login" -AllowFailure
    $account = $null
    if ($accountResult.ExitCode -eq 0 -and $accountResult.Text) {
        $account = $accountResult.Text | ConvertFrom-Json
    }
    if (-not $account) {
        Write-Host "Not logged in. Launching az login..." -ForegroundColor Yellow
        Invoke-AzCliStrict -Args @("login", "--only-show-errors") -Action "Azure login" | Out-Null
        $account = (Invoke-AzCliStrict -Args @("account", "show", "--only-show-errors", "-o", "json") -Action "Checking Azure login post-login").Text | ConvertFrom-Json
    }
    return $account
}

function Select-Subscription {
    $subs = (Invoke-AzCliStrict -Args @("account", "list", "--all", "--query", "[].{name:name,id:id,isDefault:isDefault,state:state}", "-o", "json", "--only-show-errors") -Action "Listing subscriptions").Text | ConvertFrom-Json
    $enabledSubs = @($subs | Where-Object { $_.state -eq "Enabled" })

    if ($enabledSubs.Count -eq 0) {
        throw "No enabled Azure subscriptions found for the signed-in user."
    }

    if ($enabledSubs.Count -eq 1) {
        $selected = $enabledSubs[0]
        Invoke-AzCliStrict -Args @("account", "set", "--subscription", $selected.id, "--only-show-errors") -Action "Setting subscription" | Out-Null
        Write-Host "Using only available subscription: $($selected.name) ($($selected.id))" -ForegroundColor Green
        return $selected
    }

    Write-Host "" 
    Write-Host "Detected subscriptions:" -ForegroundColor Cyan
    for ($i = 0; $i -lt $enabledSubs.Count; $i++) {
        $s = $enabledSubs[$i]
        $defaultMark = if ($s.isDefault) { " (default)" } else { "" }
        Write-Host ("[{0}] {1} - {2}{3}" -f $i, $s.name, $s.id, $defaultMark)
    }

    $defaultIndex = 0
    for ($i = 0; $i -lt $enabledSubs.Count; $i++) {
        if ($enabledSubs[$i].isDefault) {
            $defaultIndex = $i
            break
        }
    }

    $picked = Read-Host "Select subscription index (default: $defaultIndex)"
    if ([string]::IsNullOrWhiteSpace($picked)) { $picked = $defaultIndex }

    if (($picked -as [int]) -eq $null -or [int]$picked -lt 0 -or [int]$picked -ge $enabledSubs.Count) {
        throw "Invalid subscription index selected."
    }

    $selected = $enabledSubs[[int]$picked]
    Invoke-AzCliStrict -Args @("account", "set", "--subscription", $selected.id, "--only-show-errors") -Action "Setting subscription" | Out-Null
    Write-Host "Using subscription: $($selected.name) ($($selected.id))" -ForegroundColor Green

    return $selected
}

function Select-ResourceGroup {
    $rgs = (Invoke-AzCliStrict -Args @("group", "list", "--query", "[].{name:name,location:location}", "-o", "json", "--only-show-errors") -Action "Listing resource groups").Text | ConvertFrom-Json

    if (-not $rgs -or $rgs.Count -eq 0) {
        throw "No resource groups were found in the selected subscription."
    }

    $sorted = @($rgs | Sort-Object name)
    if ($sorted.Count -eq 1) {
        $onlyRg = $sorted[0]
        Write-Host "Using only available resource group: $($onlyRg.name) ($($onlyRg.location))" -ForegroundColor Green
        return $onlyRg
    }

    Write-Host ""
    Write-Host "Detected resource groups:" -ForegroundColor Cyan
    for ($i = 0; $i -lt $sorted.Count; $i++) {
        Write-Host ("[{0}] {1} ({2})" -f $i, $sorted[$i].name, $sorted[$i].location)
    }

    $selectedIndex = Read-Host "Select resource group index"
    if (($selectedIndex -as [int]) -eq $null -or [int]$selectedIndex -lt 0 -or [int]$selectedIndex -ge $sorted.Count) {
        throw "Invalid resource group index selected."
    }

    return $sorted[[int]$selectedIndex]
}

function New-DeploymentSuffix {
    $timestamp = (Get-Date).ToUniversalTime().ToString("yyMMddHHmmss")
    $random = -join ((48..57) + (97..122) | Get-Random -Count 4 | ForEach-Object { [char]$_ })
    return "$timestamp$random"
}

function Get-AlphanumericBase([string]$InputText) {
    $base = ($InputText -replace "[^a-zA-Z0-9]", "").ToLower()
    if ([string]::IsNullOrWhiteSpace($base)) {
        $base = "rg"
    }
    return $base
}

function Download-BlobFromUrl {
    param(
        [Parameter(Mandatory = $true)][string]$BlobUrl,
        [Parameter(Mandatory = $true)][string]$OutputFile
    )

    $safeBlobUrl = $BlobUrl -replace " ", "%20"
    try {
        Invoke-WebRequest -Uri $safeBlobUrl -OutFile $OutputFile -UseBasicParsing -ErrorAction Stop | Out-Null
        return $true
    } catch {
        Write-Host "[WARN] Download failed: $OutputFile" -ForegroundColor Yellow
        Write-Host "       $($_.Exception.Message)" -ForegroundColor DarkYellow
        return $false
    }
}

function Ensure-ModelDeployment {
    param(
        [Parameter(Mandatory = $true)][string]$ResourceGroup,
        [Parameter(Mandatory = $true)][string]$HubName,
        [Parameter(Mandatory = $true)][string]$DeploymentName,
        [Parameter(Mandatory = $true)][string]$ModelName,
        [Parameter(Mandatory = $true)][string]$ModelVersion,
        [Parameter(Mandatory = $true)][string]$ModelFormat,
        [Parameter(Mandatory = $true)][string]$SkuName,
        [Parameter(Mandatory = $true)][int]$Capacity
    )

    Write-Host "Deploying model '$DeploymentName' ($ModelName $ModelVersion)..." -ForegroundColor Cyan
    Invoke-AzCliStrict -Args @(
        "cognitiveservices", "account", "deployment", "create",
        "--resource-group", $ResourceGroup,
        "--name", $HubName,
        "--deployment-name", $DeploymentName,
        "--model-name", $ModelName,
        "--model-version", $ModelVersion,
        "--model-format", $ModelFormat,
        "--sku-name", $SkuName,
        "--sku-capacity", "$Capacity",
        "--only-show-errors"
    ) -Action "Creating model deployment '$DeploymentName'" | Out-Null

    Write-Host "[OK] Model deployment '$DeploymentName' created." -ForegroundColor Green
}

Require-AzCli
$null = Ensure-Login
$null = Select-Subscription
$selectedRg = Select-ResourceGroup
$RG = $selectedRg.name

if (-not $Location) {
    $Location = $selectedRg.location
}

$rgBase = Get-AlphanumericBase -InputText $RG
$deploymentSuffix = New-DeploymentSuffix

if (-not $FoundryHubName) {
    $FoundryHubName = "$FoundryHubPrefix-$rgBase-$deploymentSuffix"
}

if (-not $FoundryProjectName) {
    $FoundryProjectName = "$FoundryProjectPrefix-$rgBase-$deploymentSuffix"
}

if ($ConfigureFoundryUsers -and -not (Test-Path -LiteralPath $userProvisionScript)) {
    throw "User provisioning script not found: $userProvisionScript"
}

Write-Host ""
Write-Host "Auto-generated resource names for this deployment:" -ForegroundColor Cyan
Write-Host "  Foundry Hub      : $FoundryHubName"
Write-Host "  Foundry Project  : $FoundryProjectName"
Write-Host "  Model Deployment : $OpenAiDeploymentName"
if ($ConfigureFoundryUsers) {
    Write-Host "  User Script      : create_users.ps1 will be invoked"
}

$totalSteps = if ($ConfigureFoundryUsers) { 4 } else { 3 }

Write-Host ""
Write-Host "[1/$totalSteps] Deploying Foundry Hub and Foundry Project..." -ForegroundColor Cyan

$deploymentName = "$DeploymentNamePrefix-$(Get-Date -Format 'yyyyMMdd-HHmmss')"

Invoke-AzCliStrict -Args @(
    "deployment", "group", "create",
    "--name", $deploymentName,
    "--resource-group", $RG,
    "--template-file", $TemplateFile,
    "--parameters", "location=$Location",
    "--parameters", "foundryHubName=$FoundryHubName",
    "--parameters", "foundryProjectName=$FoundryProjectName",
    "--parameters", "foundrySkuName=$FoundrySkuName",
    "--parameters", "foundryKind=$FoundryKind",
    "--parameters", "foundryPublicNetworkAccess=$FoundryPublicNetworkAccess",
    "--parameters", "foundryDisableLocalAuth=$FoundryDisableLocalAuth",
    "--parameters", "foundryAllowProjectManagement=$FoundryAllowProjectManagement",
    "--parameters", "foundryHubIdentityType=$FoundryHubIdentityType",
    "--parameters", "foundryProjectIdentityType=$FoundryProjectIdentityType",
    "--only-show-errors"
) -Action "Deploying Foundry hub/project" | Out-Null

Write-Host "[OK] Deployment submitted successfully." -ForegroundColor Green

# ============================================================
# STEP 2: Deploy gpt-4o model
# ============================================================
Write-Host ""
Write-Host "[2/$totalSteps] Deploying gpt-4o model..." -ForegroundColor Cyan
Ensure-ModelDeployment `
    -ResourceGroup $RG `
    -HubName $FoundryHubName `
    -DeploymentName $OpenAiDeploymentName `
    -ModelName $OpenAiModelName `
    -ModelVersion $OpenAiModelVersion `
    -ModelFormat $OpenAiModelFormat `
    -SkuName $OpenAiDeploymentSkuName `
    -Capacity $OpenAiDeploymentCapacity

# ============================================================
# STEP 3: Push notebooks to VM
# ============================================================
Write-Host ""
Write-Host "[3/$totalSteps] Pushing notebooks and ontology to VM..." -ForegroundColor Cyan

$UrlMap = @{
    "Notebook/Generate Lakehouse Data.ipynb" = (Get-RequiredEnvValue -Name "BLOB_NOTEBOOK_GENERATE_LAKEHOUSE_DATA")
    "Ontology/fabriciq_ontology_accelerator-0.1.0-py3-none-any.whl" = (Get-RequiredEnvValue -Name "BLOB_ONTOLOGY_ACCELERATOR_WHL")
    "Ontology/retail_ontology_package.iq.zip" = (Get-RequiredEnvValue -Name "BLOB_ONTOLOGY_RETAIL_PACKAGE_ZIP")
    "Ontology/Zava Black Friday Return Policy.docx" = (Get-RequiredEnvValue -Name "BLOB_ONTOLOGY_ZAVA_RETURN_POLICY_DOCX")
}

$path = $NotebookOutputPath
New-Item -ItemType Directory -Path $path -Force | Out-Null

$UrlMap.Keys | Where-Object { $_ -like $NotebookBlobPattern } | ForEach-Object {
    $name = Split-Path $_ -Leaf
    $blobUrl = $UrlMap[$_] # Look up the unique URL

    $targetFile = Join-Path $path $name
    if (Download-BlobFromUrl -BlobUrl $blobUrl -OutputFile $targetFile) {
        Write-Host "$name downloaded"
    }
}

$path = $OntologyOutputPath
New-Item -ItemType Directory -Path $path -Force | Out-Null

$UrlMap.Keys | Where-Object { $_ -like $OntologyBlobPattern } | ForEach-Object {
    $name = Split-Path $_ -Leaf
    $blobUrl = $UrlMap[$_] # Look up the unique URL

    $targetFile = Join-Path $path $name
    if (Download-BlobFromUrl -BlobUrl $blobUrl -OutputFile $targetFile) {
        Write-Host "$name downloaded"
    }
}
Write-Host ""
if ($ConfigureFoundryUsers) {
    Write-Host ""
    Write-Host "[4/$totalSteps] Creating Foundry users (separate script)..." -ForegroundColor Cyan
    $subscriptionId = (Invoke-AzCliStrict -Args @("account", "show", "--query", "id", "-o", "tsv", "--only-show-errors") -Action "Reading active subscription").Text.Trim()
    & $userProvisionScript `
        -ResourceGroup $RG `
        -FoundryHubName $FoundryHubName `
        -FoundryProjectName $FoundryProjectName `
        -SubscriptionId $subscriptionId `
        -Ashley_Lab01UserPrincipalName $Ashley_Lab01UserPrincipalName `
        -Robin_Lab01UserPrincipalName $Robin_Lab01UserPrincipalName `
        -Ryan_Lab01UserPrincipalName $Ryan_Lab0101UserPrincipalName `
        -DefaultUserPassword $DefaultUserPassword
}

Write-Host "Completed. Resource Group: $RG | Hub: $FoundryHubName | Project: $FoundryProjectName | Model Deployment: $OpenAiDeploymentName" -ForegroundColor Green
