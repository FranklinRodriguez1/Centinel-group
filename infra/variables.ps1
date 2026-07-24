# Centinela — parámetros de infraestructura
# Única fuente de valores variables. No hardcodear nombres en los módulos.

$ErrorActionPreference = "Stop"

$script:Centinela = @{
    Project           = "centinela"
    Environment       = "dev"
    Location          = "eastus"          # Justificar en docs/03-region-justification.md
    ResourceGroup     = "rg-centinela-dev"

    # Naming: {project}-{resourceType}-{env}[-suffix]
    VNetName          = "vnet-centinela-dev"
    VNetAddressPrefix = "10.10.0.0/16"

    # Subnets — sized for week-3 scale; App Service VNet integration needs dedicated subnet (min /26 recommended)
    SubnetAppName     = "snet-app"
    SubnetAppPrefix   = "10.10.1.0/26"
    SubnetDataName    = "snet-data"       # reserved week 2
    SubnetDataPrefix  = "10.10.2.0/24"
    SubnetPepName     = "snet-pep"        # private endpoints if used later
    SubnetPepPrefix   = "10.10.3.0/24"

    # Globally unique names (storage): no hyphens, 3-24 lowercase alphanumeric
    StorageAccount    = "stcentineladev001"  # adjust if taken
    BlobContainer     = "identity-documents"
    QueueName         = "ingest"

    AppServicePlan    = "asp-centinela-dev"
    WebAppName        = "app-centinela-dev"  # must be globally unique
    # Lowest SKU that supports VNet integration — document cost in docs/11-service-tier-cost.md
    AppServiceSku     = "B1"
    NodeVersion       = "22-lts"

    Tags = @{
        project     = "centinela"
        environment = "dev"
        week        = "1"
        managedBy   = "bicep"
    }
}

function Get-CentinelaConfig {
    return $script:Centinela
}
