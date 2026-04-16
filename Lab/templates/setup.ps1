$SOURCE_CONNSTR   = "DefaultEndpointsProtocol=https;AccountName=sttechexpcommondata01;AccountKey=vgAsavvgMomUpnpDs7PwJIitqQZriVmCbxSofHom5hg8q9R62kqVlkq8hyLFbUXY3884WK+THwNW+AStihstZA==;EndpointSuffix=core.windows.net"
$SOURCE_CONTAINER = "fabriciqlab"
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
$path = "C:\FabricIQLab\Retunpolicy"
New-Item -ItemType Directory -Path $path -Force | Out-Null
 
"Retunpolicy/Zava Black Friday Return Policy.docx" | ForEach-Object {
 
    $name = Split-Path $_ -Leaf
 
    az storage blob download `
        --connection-string $SOURCE_CONNSTR `
        --container-name $SOURCE_CONTAINER `
        --name $_ `
        --file (Join-Path $path $name) `
        --only-show-errors 2>$null | Out-Null
 
    Write-Host "$name downloaded"
}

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