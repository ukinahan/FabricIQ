[CmdletBinding()]
param(
    [string]$ResourceGroup = "",
    [string]$FoundryHubName = "",
    [string]$FoundryProjectName = "",
    [string]$SubscriptionId = "",
    [string]$Ashley_Lab01UserPrincipalName = "",
    [string]$Robin_Lab01UserPrincipalName = "",
    [string]$Ryan_Lab01UserPrincipalName = "",
    [string]$DefaultUserPassword = "ChangeM3Now!234",
    [string]$EnvFilePath = ""
)

$ErrorActionPreference = "Stop"
$scriptDir = if ($PSScriptRoot) { $PSScriptRoot } elseif ($MyInvocation.MyCommand.Path) { Split-Path -Parent $MyInvocation.MyCommand.Path } else { (Get-Location).Path }

function Load-DotEnv {
    param([Parameter(Mandatory = $true)][string]$Path)

    if (-not (Test-Path -LiteralPath $Path)) {
        return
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

$effectiveEnvPath = if ([string]::IsNullOrWhiteSpace($EnvFilePath)) {
    Join-Path $scriptDir ".env"
} elseif ([System.IO.Path]::IsPathRooted($EnvFilePath)) {
    $EnvFilePath
} else {
    Join-Path $scriptDir $EnvFilePath
}
Load-DotEnv -Path $effectiveEnvPath

if (-not $PSBoundParameters.ContainsKey("ResourceGroup")) {
    $ResourceGroup = Get-EnvValueOrDefault -Name "TARGET_RESOURCE_GROUP" -DefaultValue $ResourceGroup
}
if (-not $PSBoundParameters.ContainsKey("FoundryHubName")) {
    $FoundryHubName = Get-EnvValueOrDefault -Name "FOUNDRY_HUB_NAME" -DefaultValue $FoundryHubName
}
if (-not $PSBoundParameters.ContainsKey("FoundryProjectName")) {
    $FoundryProjectName = Get-EnvValueOrDefault -Name "FOUNDRY_PROJECT_NAME" -DefaultValue $FoundryProjectName
}
if (-not $PSBoundParameters.ContainsKey("SubscriptionId")) {
    $SubscriptionId = Get-EnvValueOrDefault -Name "TARGET_SUBSCRIPTION_ID" -DefaultValue $SubscriptionId
}
if (-not $PSBoundParameters.ContainsKey("Ashley_Lab01UserPrincipalName")) {
    $Ashley_Lab01UserPrincipalName = Get-EnvValueOrDefault -Name "ASHLEY_LAB01_USER_PRINCIPAL_NAME" -DefaultValue $Ashley_Lab01UserPrincipalName
}
if (-not $PSBoundParameters.ContainsKey("Robin_Lab01UserPrincipalName")) {
    $Robin_Lab01UserPrincipalName = Get-EnvValueOrDefault -Name "ROBIN_LAB01_USER_PRINCIPAL_NAME" -DefaultValue $Robin_Lab01UserPrincipalName
}
if (-not $PSBoundParameters.ContainsKey("Ryan_Lab01UserPrincipalName")) {
    $Ryan_Lab01UserPrincipalName = Get-EnvValueOrDefault -Name "RYAN_LAB01_USER_PRINCIPAL_NAME" -DefaultValue $Ryan_Lab01UserPrincipalName
}
if (-not $PSBoundParameters.ContainsKey("DefaultUserPassword")) {
    $DefaultUserPassword = Get-EnvValueOrDefault -Name "DEFAULT_USER_PASSWORD" -DefaultValue $DefaultUserPassword
}

if ([string]::IsNullOrWhiteSpace($ResourceGroup)) { throw "ResourceGroup is required. Pass -ResourceGroup or set TARGET_RESOURCE_GROUP in .env." }
if ([string]::IsNullOrWhiteSpace($FoundryHubName)) { throw "FoundryHubName is required. Pass -FoundryHubName or set FOUNDRY_HUB_NAME in .env." }
if ([string]::IsNullOrWhiteSpace($FoundryProjectName)) { throw "FoundryProjectName is required. Pass -FoundryProjectName or set FOUNDRY_PROJECT_NAME in .env." }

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

function Ensure-GraphLogin {
    $tokenCheck = Invoke-AzCliStrict -Args @(
        "account", "get-access-token",
        "--resource-type", "ms-graph",
        "--query", "accessToken",
        "-o", "tsv",
        "--only-show-errors"
    ) -Action "Checking Microsoft Graph token" -AllowFailure

    if ($tokenCheck.ExitCode -eq 0 -and -not [string]::IsNullOrWhiteSpace($tokenCheck.Text)) {
        return
    }

    Write-Host "Refreshing login with Microsoft Graph scopes..." -ForegroundColor Yellow
    Invoke-AzCliStrict -Args @(
        "login",
        "--scope", "https://graph.microsoft.com/User.ReadWrite.All",
        "--scope", "https://graph.microsoft.com/Directory.ReadWrite.All",
        "--only-show-errors"
    ) -Action "Azure login with Microsoft Graph scopes" | Out-Null

    Invoke-AzCliStrict -Args @(
        "account", "get-access-token",
        "--resource-type", "ms-graph",
        "--query", "accessToken",
        "-o", "tsv",
        "--only-show-errors"
    ) -Action "Validating Microsoft Graph token" | Out-Null
}

function Invoke-GraphRestStrict {
    param(
        [Parameter(Mandatory = $true)][string]$Action,
        [Parameter(Mandatory = $true)][string]$Method,
        [Parameter(Mandatory = $true)][string]$Url,
        [string]$Body
    )

    $args = @(
        "rest",
        "--method", $Method,
        "--url", $Url,
        "--headers", "Content-Type=application/json",
        "--only-show-errors"
    )
    $tempBodyFile = $null
    if (-not [string]::IsNullOrWhiteSpace($Body)) {
        $tempBodyFile = [System.IO.Path]::GetTempFileName()
        $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
        [System.IO.File]::WriteAllText($tempBodyFile, $Body, $utf8NoBom)
        $args += @("--body", "@$tempBodyFile")
    }

    try {
        $result = Invoke-AzCliStrict -Args $args -Action $Action -AllowFailure
        if ($result.ExitCode -eq 0) {
            return $result
        }
    } finally {
        if ($tempBodyFile -and (Test-Path -LiteralPath $tempBodyFile)) {
            Remove-Item -LiteralPath $tempBodyFile -Force -ErrorAction SilentlyContinue
        }
    }

    $permissionPatterns = @(
        "Authorization_RequestDenied",
        "Insufficient privileges",
        "AccessDenied",
        "Forbidden"
    )
    foreach ($pattern in $permissionPatterns) {
        if ($result.Text -match [regex]::Escape($pattern)) {
            throw @"
$Action failed due to Microsoft Graph permissions.
Current account does not have enough directory permissions for user/manager updates.

Fix:
1) Ensure your Entra role is at least 'User Administrator' (or Global Administrator).
2) Run this script again.

Original error:
$($result.Text)
"@
        }
    }

    throw "$Action failed.`n$($result.Text)"
}

function Ensure-GraphAccessForUserProvisioning {
    $probe = Invoke-AzCliStrict -Args @(
        "rest",
        "--method", "GET",
        "--url", "https://graph.microsoft.com/v1.0/organization?`$select=id",
        "--only-show-errors"
    ) -Action "Checking Microsoft Graph access" -AllowFailure

    if ($probe.ExitCode -eq 0) {
        return
    }

    $permissionPatterns = @(
        "Authorization_RequestDenied",
        "Insufficient privileges",
        "AccessDenied",
        "Forbidden",
        "InvalidAuthenticationToken"
    )
    foreach ($pattern in $permissionPatterns) {
        if ($probe.Text -match [regex]::Escape($pattern)) {
            throw @"
Microsoft Graph access check failed.
User provisioning needs Graph access and directory-write permissions.
The script already attempted Graph-scoped login, but your account still lacks required Entra privileges.

Fix:
1) Ensure your Entra role is at least 'User Administrator' (or Global Administrator).
2) Re-run this script.

Original error:
$($probe.Text)
"@
        }
    }

    throw "Checking Microsoft Graph access failed.`n$($probe.Text)"
}

function Get-TenantDefaultDomain {
    $domainsResult = Invoke-AzCliStrict -Args @(
        "rest",
        "--method", "GET",
        "--url", "https://graph.microsoft.com/v1.0/domains?`$select=id,isDefault,isVerified",
        "--only-show-errors",
        "-o", "json"
    ) -Action "Reading tenant domains" -AllowFailure

    if ($domainsResult.ExitCode -eq 0 -and -not [string]::IsNullOrWhiteSpace($domainsResult.Text)) {
        try {
            $domainsPayload = $domainsResult.Text | ConvertFrom-Json
            $verifiedDomains = @($domainsPayload.value | Where-Object { $_.isVerified -eq $true })
            $defaultVerified = $verifiedDomains | Where-Object { $_.isDefault -eq $true } | Select-Object -First 1
            if ($defaultVerified -and -not [string]::IsNullOrWhiteSpace($defaultVerified.id)) {
                return $defaultVerified.id
            }

            $firstVerified = $verifiedDomains | Select-Object -First 1
            if ($firstVerified -and -not [string]::IsNullOrWhiteSpace($firstVerified.id)) {
                return $firstVerified.id
            }
        } catch {
        }
    }

    $currentUpnResult = Invoke-AzCliStrict -Args @(
        "ad", "signed-in-user", "show",
        "--query", "userPrincipalName",
        "-o", "tsv",
        "--only-show-errors"
    ) -Action "Reading signed-in user UPN" -AllowFailure

    if ($currentUpnResult.ExitCode -eq 0 -and -not [string]::IsNullOrWhiteSpace($currentUpnResult.Text) -and $currentUpnResult.Text.Contains("@")) {
        return ($currentUpnResult.Text.Trim() -split "@")[-1]
    }

    throw "Unable to determine tenant domain for creating default users. Set Ashley_Lab01/Robin_Lab01/Ryan_Lab01 UPNs explicitly."
}

function Ensure-EntraUser {
    param(
        [Parameter(Mandatory = $true)][string]$UserPrincipalName,
        [Parameter(Mandatory = $true)][string]$DisplayName,
        [Parameter(Mandatory = $true)][string]$JobTitle,
        [Parameter(Mandatory = $true)][string]$Password
    )

    $existingUserResult = Invoke-AzCliStrict -Args @(
        "ad", "user", "show",
        "--id", $UserPrincipalName,
        "--only-show-errors",
        "-o", "json"
    ) -Action "Reading Microsoft Entra user '$UserPrincipalName'" -AllowFailure

    $mailNickname = (($UserPrincipalName -split "@")[0] -replace "[^a-zA-Z0-9._-]", "").ToLower()
    if ([string]::IsNullOrWhiteSpace($mailNickname)) {
        $mailNickname = ("user" + (Get-Random -Minimum 1000 -Maximum 9999))
    }

    if ($existingUserResult.ExitCode -ne 0) {
        Write-Host "Creating Entra user '$UserPrincipalName'..." -ForegroundColor Cyan
        Invoke-AzCliStrict -Args @(
            "ad", "user", "create",
            "--display-name", $DisplayName,
            "--user-principal-name", $UserPrincipalName,
            "--password", $Password,
            "--mail-nickname", $mailNickname,
            "--force-change-password-next-sign-in", "true",
            "--only-show-errors"
        ) -Action "Creating Microsoft Entra user '$UserPrincipalName'" | Out-Null
    } else {
        Write-Host "User '$UserPrincipalName' already exists. Updating profile..." -ForegroundColor DarkCyan
        Invoke-AzCliStrict -Args @(
            "ad", "user", "update",
            "--id", $UserPrincipalName,
            "--display-name", $DisplayName,
            "--only-show-errors"
        ) -Action "Updating Microsoft Entra user '$UserPrincipalName'" | Out-Null
    }

    $profilePatch = @{
        displayName = $DisplayName
        jobTitle    = $JobTitle
    } | ConvertTo-Json -Compress

    Invoke-GraphRestStrict `
        -Action "Setting user profile for '$UserPrincipalName'" `
        -Method "PATCH" `
        -Url "https://graph.microsoft.com/v1.0/users/$UserPrincipalName" `
        -Body $profilePatch | Out-Null
}

function Set-EntraManager {
    param(
        [Parameter(Mandatory = $true)][string]$UserPrincipalName,
        [Parameter(Mandatory = $true)][string]$ManagerUserPrincipalName
    )

    $setManagerBody = @{
        "@odata.id" = "https://graph.microsoft.com/v1.0/users/$ManagerUserPrincipalName"
    } | ConvertTo-Json -Compress

    Invoke-GraphRestStrict `
        -Action "Assigning manager '$ManagerUserPrincipalName' for '$UserPrincipalName'" `
        -Method "PUT" `
        -Url "https://graph.microsoft.com/v1.0/users/$UserPrincipalName/manager/`$ref" `
        -Body $setManagerBody | Out-Null
}

function Ensure-RoleAssignment {
    param(
        [Parameter(Mandatory = $true)][string]$Assignee,
        [Parameter(Mandatory = $true)][string]$RoleName,
        [Parameter(Mandatory = $true)][string]$Scope
    )

    $existingResult = Invoke-AzCliStrict -Args @(
        "role", "assignment", "list",
        "--assignee", $Assignee,
        "--role", $RoleName,
        "--scope", $Scope,
        "--query", "length(@)",
        "-o", "tsv",
        "--only-show-errors"
    ) -Action "Checking role assignment '$RoleName' on '$Scope' for '$Assignee'" -AllowFailure

    $assignmentCount = 0
    if ($existingResult.ExitCode -eq 0 -and -not [string]::IsNullOrWhiteSpace($existingResult.Text)) {
        [int]::TryParse($existingResult.Text.Trim(), [ref]$assignmentCount) | Out-Null
    }

    if ($assignmentCount -gt 0) {
        Write-Host "Role '$RoleName' already assigned to '$Assignee' on scope '$Scope'." -ForegroundColor DarkCyan
        return
    }

    Invoke-AzCliStrict -Args @(
        "role", "assignment", "create",
        "--assignee", $Assignee,
        "--role", $RoleName,
        "--scope", $Scope,
        "--only-show-errors"
    ) -Action "Assigning role '$RoleName' on '$Scope' to '$Assignee'" | Out-Null

    Write-Host "[OK] Assigned '$RoleName' to '$Assignee' on '$Scope'." -ForegroundColor Green
}

Require-AzCli
$null = Ensure-Login
Ensure-GraphLogin
Ensure-GraphAccessForUserProvisioning

if ([string]::IsNullOrWhiteSpace($SubscriptionId)) {
    $SubscriptionId = (Invoke-AzCliStrict -Args @("account", "show", "--query", "id", "-o", "tsv", "--only-show-errors") -Action "Reading active subscription").Text.Trim()
}

$defaultDomain = Get-TenantDefaultDomain
if ([string]::IsNullOrWhiteSpace($Ashley_Lab01UserPrincipalName)) {
    $Ashley_Lab01UserPrincipalName = "Ashley_Lab01@$defaultDomain"
}
if ([string]::IsNullOrWhiteSpace($Robin_Lab01UserPrincipalName)) {
    $Robin_Lab01UserPrincipalName = "Robin_Lab01@$defaultDomain"
}
if ([string]::IsNullOrWhiteSpace($Ryan_Lab01UserPrincipalName)) {
    $Ryan_Lab01UserPrincipalName = "Ryan_Lab01@$defaultDomain"
}

$AshleyDisplayName = Get-EnvValueOrDefault -Name "ASHLEY_LAB01_DISPLAY_NAME" -DefaultValue "Ashley_Lab01"
$RobinDisplayName = Get-EnvValueOrDefault -Name "ROBIN_LAB01_DISPLAY_NAME" -DefaultValue "Robin_Lab01"
$RyanDisplayName = Get-EnvValueOrDefault -Name "RYAN_LAB01_DISPLAY_NAME" -DefaultValue "Ryan_Lab01"
$AshleyJobTitle = Get-EnvValueOrDefault -Name "ASHLEY_LAB01_JOB_TITLE" -DefaultValue "Store Manager"
$RobinJobTitle = Get-EnvValueOrDefault -Name "ROBIN_LAB01_JOB_TITLE" -DefaultValue "Store Associate"
$RyanJobTitle = Get-EnvValueOrDefault -Name "RYAN_LAB01_JOB_TITLE" -DefaultValue "Store Associate"
$ManagerRoleName = Get-EnvValueOrDefault -Name "FOUNDRY_MANAGER_ROLE_NAME" -DefaultValue "Foundry Project Manager"
$UserRoleName = Get-EnvValueOrDefault -Name "FOUNDRY_USER_ROLE_NAME" -DefaultValue "Foundry User"

Write-Host "Creating Foundry users with the following UPNs:" -ForegroundColor Cyan
Write-Host "  Ashley_Lab01 UPN       : $Ashley_Lab01UserPrincipalName"
Write-Host "  Robin_Lab01 UPN        : $Robin_Lab01UserPrincipalName"
Write-Host "  Ryan_Lab01 UPN         : $Ryan_Lab01UserPrincipalName"

Ensure-EntraUser -UserPrincipalName $Ashley_Lab01UserPrincipalName -DisplayName $AshleyDisplayName -JobTitle $AshleyJobTitle -Password $DefaultUserPassword
Ensure-EntraUser -UserPrincipalName $Robin_Lab01UserPrincipalName -DisplayName $RobinDisplayName -JobTitle $RobinJobTitle -Password $DefaultUserPassword
Ensure-EntraUser -UserPrincipalName $Ryan_Lab01UserPrincipalName -DisplayName $RyanDisplayName -JobTitle $RyanJobTitle -Password $DefaultUserPassword

Set-EntraManager -UserPrincipalName $Robin_Lab01UserPrincipalName -ManagerUserPrincipalName $Ashley_Lab01UserPrincipalName
Set-EntraManager -UserPrincipalName $Ryan_Lab01UserPrincipalName -ManagerUserPrincipalName $Ashley_Lab01UserPrincipalName

$hubScope = "/subscriptions/$SubscriptionId/resourceGroups/$ResourceGroup/providers/Microsoft.CognitiveServices/accounts/$FoundryHubName"
$projectScope = "$hubScope/projects/$FoundryProjectName"

Ensure-RoleAssignment -Assignee $Ashley_Lab01UserPrincipalName -RoleName $ManagerRoleName -Scope $hubScope
Ensure-RoleAssignment -Assignee $Ashley_Lab01UserPrincipalName -RoleName $ManagerRoleName -Scope $projectScope

Ensure-RoleAssignment -Assignee $Robin_Lab01UserPrincipalName -RoleName $UserRoleName -Scope $hubScope
Ensure-RoleAssignment -Assignee $Robin_Lab01UserPrincipalName -RoleName $UserRoleName -Scope $projectScope

Ensure-RoleAssignment -Assignee $Ryan_Lab01UserPrincipalName -RoleName $UserRoleName -Scope $hubScope
Ensure-RoleAssignment -Assignee $Ryan_Lab01UserPrincipalName -RoleName $UserRoleName -Scope $projectScope

Write-Host "[OK] Foundry user provisioning completed." -ForegroundColor Green
