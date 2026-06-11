param(
    [string]$EnvFilePath = "",
    [string]$NotebookPath = "",
    [string]$OntologyPath = ""
)

function Load-DotEnv {
    param([Parameter(Mandatory = $true)][string]$Path)

    if (-not (Test-Path -LiteralPath $Path)) {
        throw ".env file not found at '$Path'. Create it from .env.example and set blob URLs."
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

function Get-RequiredEnv {
    param([Parameter(Mandatory = $true)][string]$Name)

    $value = [Environment]::GetEnvironmentVariable($Name)
    if ([string]::IsNullOrWhiteSpace($value)) {
        throw "Missing required environment variable '$Name' in .env."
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

function Download-Blobs {
    param(
        [Parameter(Mandatory = $true)][hashtable]$Map,
        [Parameter(Mandatory = $true)][string]$Pattern,
        [Parameter(Mandatory = $true)][string]$Destination
    )

    New-Item -ItemType Directory -Path $Destination -Force | Out-Null

    $Map.Keys | Where-Object { $_ -like $Pattern } | ForEach-Object {
        $name = Split-Path $_ -Leaf
        $blobUrl = $Map[$_]

        az storage blob download `
            --blob-url $blobUrl `
            --file (Join-Path $Destination $name) `
            --only-show-errors 2>$null | Out-Null

        Write-Host "$name downloaded"
    }
}

$envPath = if ([string]::IsNullOrWhiteSpace($EnvFilePath)) {
    Join-Path $PSScriptRoot ".env"
} elseif ([System.IO.Path]::IsPathRooted($EnvFilePath)) {
    $EnvFilePath
} else {
    Join-Path $PSScriptRoot $EnvFilePath
}

Load-DotEnv -Path $envPath

$NotebookBlobPattern = Get-EnvValueOrDefault -Name "NOTEBOOK_BLOB_PATTERN" -DefaultValue "Notebook/*"
$OntologyBlobPattern = Get-EnvValueOrDefault -Name "ONTOLOGY_BLOB_PATTERN" -DefaultValue "Ontology/*"

$NotebookDestination = if (-not [string]::IsNullOrWhiteSpace($NotebookPath)) {
    $NotebookPath
} else {
    Get-EnvValueOrDefault -Name "NOTEBOOK_LOCAL_PATH" -DefaultValue "C:\FabricIQLab\Notebooks"
}

$OntologyDestination = if (-not [string]::IsNullOrWhiteSpace($OntologyPath)) {
    $OntologyPath
} else {
    Get-EnvValueOrDefault -Name "ONTOLOGY_LOCAL_PATH" -DefaultValue "C:\FabricIQLab\Ontology"
}

$UrlMap = @{
    "Notebook/Create Ontology from Package.ipynb" = Get-RequiredEnv "BLOB_NOTEBOOK_CREATE_ONTOLOGY_FROM_PACKAGE"
    "Notebook/Generate Ontology Data.ipynb" = Get-RequiredEnv "BLOB_NOTEBOOK_GENERATE_ONTOLOGY_DATA"
    "Ontology/fabriciq_ontology_accelerator-0.1.0-py3-none-any.whl" = Get-RequiredEnv "BLOB_ONTOLOGY_ACCELERATOR_WHL"
    "Ontology/retail_ontology_package.iq.zip" = Get-RequiredEnv "BLOB_ONTOLOGY_RETAIL_PACKAGE_ZIP"
    "Ontology/Zava Black Friday Return Policy.docx" = Get-RequiredEnv "BLOB_ONTOLOGY_ZAVA_RETURN_POLICY_DOCX"
}

Download-Blobs -Map $UrlMap -Pattern $NotebookBlobPattern -Destination $NotebookDestination
Download-Blobs -Map $UrlMap -Pattern $OntologyBlobPattern -Destination $OntologyDestination
