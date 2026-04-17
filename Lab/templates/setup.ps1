$UrlMap = @{
    "Notebook/Create Ontology from Package.ipynb" = "https://sttechexpcommondata01.blob.core.windows.net/fabriciqlab/Notebook/Create Ontology from Package.ipynb"
    "Notebook/Generate Ontology Data.ipynb"      = "https://sttechexpcommondata01.blob.core.windows.net/fabriciqlab/Notebook/Generate Ontology Data.ipynb"
    "Ontology/fabriciq_ontology_accelerator-0.1.0-py3-none-any.whl" = "https://sttechexpcommondata01.blob.core.windows.net/fabriciqlab/Ontology/fabriciq_ontology_accelerator-0.1.0-py3-none-any.whl"
    "Ontology/retail_ontology_package.iq.zip" = "https://sttechexpcommondata01.blob.core.windows.net/fabriciqlab/Ontology/retail_ontology_package.iq.zip"
    "Ontology/Zava Black Friday Return Policy.docx"= "https://sttechexpcommondata01.blob.core.windows.net/fabriciqlab/Ontology/Zava Black Friday Return Policy.docx"
    }

$path = "C:\FabricIQLab\Notebooks"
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

$path = "C:\FabricIQLab\Ontology"
New-Item -ItemType Directory -Path $path -Force | Out-Null
<<<<<<< HEAD

$UrlMap.Keys | Where-Object { $_ -like "Ontology/*" } | ForEach-Object {
=======
 
"Ontology/fabriciq_ontology_accelerator-0.1.0-py3-none-any.whl",
"Ontology/Generate Ontology Data.ipynb" | ForEach-Object {
 
>>>>>>> b518a19c5c35ced0d2695210257aded723ad8835
    $name = Split-Path $_ -Leaf
    $blobUrl = $UrlMap[$_] # Look up the unique URL

    az storage blob download `
        --blob-url $blobUrl `
        --file (Join-Path $path $name) `
        --only-show-errors 2>$null | Out-Null

    Write-Host "$name downloaded"
}
