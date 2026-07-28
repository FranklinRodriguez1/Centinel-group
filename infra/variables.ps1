# Centinela - parámetros de infraestructura
# Única fuente de valores variables. No repetir literales en el cuerpo de los scripts.

$ErrorActionPreference = "Stop"

$script:Centinela = @{
    Project           = "centinela"
    Environment       = "dev"
    Location          = "centralus"           # eastus/eastus2/westus2: cuota B1 = 0 en esta suscripción
    ResourceGroup     = "centinela-rg-dev"

    VNetName          = "vnet-centinela-dev"
    VNetAddressPrefix = "10.10.0.0/16"

    # App Service VNet integration: subnet dedicada, mínimo típico /26
    SubnetAppName     = "snet-app"
    SubnetAppPrefix   = "10.10.1.0/26"
    SubnetDataName    = "snet-data"           # reservada semana 2
    SubnetDataPrefix  = "10.10.2.0/24"
    SubnetPepName     = "snet-pep"            # reservada private endpoints
    SubnetPepPrefix   = "10.10.3.0/24"

    NsgAppName        = "nsg-snet-app"
    NsgDataName       = "nsg-snet-data"

    # Únicos a nivel global (sin guiones, 3-24 chars)
    StorageAccount    = "stcentineladev001"
    BlobContainer     = "identity-documents"
    QueueName         = "ingest"
    StorageSku        = "Standard_LRS"

    AppServicePlan    = "asp-centinela-dev"
    WebAppName        = "app-centinela-js-dev"  # unico global
    AppServiceSku     = "B1"                  # minimo con VNet integration
    NodeVersion       = "NODE:22-lts"

    # Role definition IDs (built-in)
    RoleBlobDataContributor  = "ba92f5b4-2d11-453d-a458-4a1c75df4660"
    RoleQueueDataContributor = "974c5e8b-45b9-4653-ba55-5f855dd0fb88"

    Tags = @{
        project     = "centinela"
        environment = "dev"
        week        = "1"
        managedBy   = "azure-cli"
    }
}

function Get-CentinelaConfig {
    return $script:Centinela
}

function Get-CentinelaTagArgs {
    param([hashtable]$Tags)
    $parts = @()
    foreach ($key in $Tags.Keys) {
        $parts += "$key=$($Tags[$key])"
    }
    return $parts
}
