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

if ([string]::IsNullOrWhiteSpace($TemplateFile)) {
    $TemplateFile = Join-Path $scriptDir "main.bicep"
}

$envPath = Join-Path $scriptDir ".env"
Load-DotEnv -Path $envPath

$userProvisionScript = Join-Path $scriptDir "create_users.ps1"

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
        "--model-format", "OpenAI",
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
    $FoundryHubName = "aihub-$rgBase-$deploymentSuffix"
}

if (-not $FoundryProjectName) {
    $FoundryProjectName = "aiproj-$rgBase-$deploymentSuffix"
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

$deploymentName = "foundry-bootstrap-$(Get-Date -Format 'yyyyMMdd-HHmmss')"

Invoke-AzCliStrict -Args @(
    "deployment", "group", "create",
    "--name", $deploymentName,
    "--resource-group", $RG,
    "--template-file", $TemplateFile,
    "--parameters", "location=$Location",
    "--parameters", "foundryHubName=$FoundryHubName",
    "--parameters", "foundryProjectName=$FoundryProjectName",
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

$path = "C:\FabricIQLab\Notebooks"
New-Item -ItemType Directory -Path $path -Force | Out-Null

$UrlMap.Keys | Where-Object { $_ -like "Notebook/*" } | ForEach-Object {
    $name = Split-Path $_ -Leaf
    $blobUrl = $UrlMap[$_] # Look up the unique URL

    $targetFile = Join-Path $path $name
    if (Download-BlobFromUrl -BlobUrl $blobUrl -OutputFile $targetFile) {
        Write-Host "$name downloaded"
    }
}

$path = "C:\FabricIQLab\Ontology"
New-Item -ItemType Directory -Path $path -Force | Out-Null

$UrlMap.Keys | Where-Object { $_ -like "Ontology/*" } | ForEach-Object {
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
        -Ryan_Lab0101UserPrincipalName $Ryan_Lab0101UserPrincipalName `
        -DefaultUserPassword $DefaultUserPassword
}

Write-Host "Completed. Resource Group: $RG | Hub: $FoundryHubName | Project: $FoundryProjectName | Model Deployment: $OpenAiDeploymentName" -ForegroundColor Green
