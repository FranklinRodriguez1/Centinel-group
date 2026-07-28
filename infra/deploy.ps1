<#
.SYNOPSIS
    Aprovisiona la infraestructura Centinela (semana 1) con Azure CLI.

.DESCRIPTION
    Ejecutable sobre una suscripción vacía. Valores variables solo en variables.ps1.
    Idempotente en la medida que lo permiten los comandos az (ver sección final / README).

.NOTES
    Requisitos: az login, suscripción correcta, cuota App Service B1 + Storage.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
# En PowerShell, az escribe NotFound en stderr; no debe abortar checks de existencia.
$PSNativeCommandUseErrorActionPreference = $false

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $here "variables.ps1")
$cfg = Get-CentinelaConfig
$tags = Get-CentinelaTagArgs -Tags $cfg.Tags

function Write-Step([string]$Message) {
    Write-Host ""
    Write-Host "==> $Message" -ForegroundColor Cyan
}

function Write-Ok([string]$Message) {
    Write-Host "    OK  $Message" -ForegroundColor Green
}

function Write-Info([string]$Message) {
    Write-Host "    $Message"
}

function Invoke-AzChecked {
    param(
        [Parameter(Mandatory)][scriptblock]$Command,
        [switch]$AllowFail
    )
    $prev = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        $output = & $Command 2>&1
        $code = $LASTEXITCODE
        if (-not $AllowFail -and $code -ne 0) {
            $text = ($output | Out-String).Trim()
            throw "Azure CLI fallo (exit $code): $text"
        }
        return @{ ExitCode = $code; Output = $output }
    }
    finally {
        $ErrorActionPreference = $prev
    }
}

function Get-AzTsv {
    param([Parameter(Mandatory)][scriptblock]$Command)
    $result = Invoke-AzChecked -Command $Command -AllowFail
    if ($result.ExitCode -ne 0) {
        return $null
    }
    $text = ($result.Output | Where-Object { $_ -is [string] -or $_.ToString() }) -join "`n"
    return $text.Trim()
}

function Assert-AzCli {
    if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
        throw "Azure CLI (az) no esta instalado o no esta en PATH."
    }
    $account = Get-AzTsv -Command { az account show --query id --output tsv }
    if (-not $account) {
        throw "No hay sesion de Azure. Ejecuta: az login"
    }
    $meta = az account show | ConvertFrom-Json
    Write-Info "Suscripcion: $($meta.name) ($($meta.id))"
    Write-Info "Tenant:      $($meta.tenantId)"
}

function Ensure-Providers {
    Write-Step "Registro de providers (Microsoft.Storage, Microsoft.Web)"
    foreach ($ns in @("Microsoft.Storage", "Microsoft.Web", "Microsoft.Network")) {
        $state = Get-AzTsv -Command {
            az provider show --namespace $ns --query registrationState --output tsv
        }
        if ($state -ne "Registered") {
            Write-Info "Registrando $ns (puede tardar unos minutos)..."
            az provider register --namespace $ns --output none
        }
        else {
            Write-Info "$ns ya registrado"
        }
    }

    $deadline = (Get-Date).AddMinutes(10)
    do {
        $storage = Get-AzTsv -Command { az provider show -n Microsoft.Storage --query registrationState -o tsv }
        $web = Get-AzTsv -Command { az provider show -n Microsoft.Web --query registrationState -o tsv }
        if ($storage -eq "Registered" -and $web -eq "Registered") {
            Write-Ok "Providers listos"
            return
        }
        Write-Info "Esperando registro... Storage=$storage Web=$web"
        Start-Sleep -Seconds 15
    } while ((Get-Date) -lt $deadline)

    throw "Timeout esperando registro de Microsoft.Storage / Microsoft.Web"
}

function Ensure-ResourceGroup {
    Write-Step "Resource group: $($cfg.ResourceGroup)"
    az group create `
        --name $cfg.ResourceGroup `
        --location $cfg.Location `
        --tags $tags `
        --output none
    Write-Ok "Resource group listo"
}

function Ensure-NsgApp {
    Write-Step "NSG aplicación: $($cfg.NsgAppName)"
    az network nsg create `
        --resource-group $cfg.ResourceGroup `
        --name $cfg.NsgAppName `
        --location $cfg.Location `
        --tags $tags `
        --output none

    # HTTPS hacia Storage (persistencia blob/queue)
    az network nsg rule create `
        --resource-group $cfg.ResourceGroup `
        --nsg-name $cfg.NsgAppName `
        --name allow-https-to-storage `
        --priority 100 `
        --direction Outbound `
        --access Allow `
        --protocol Tcp `
        --source-address-prefixes VirtualNetwork `
        --source-port-ranges '*' `
        --destination-address-prefixes Storage `
        --destination-port-ranges 443 `
        --description "App subnet to Storage HTTPS - persist transactions and documents" `
        --output none 2>$null
    if ($LASTEXITCODE -ne 0) {
        az network nsg rule update `
            --resource-group $cfg.ResourceGroup `
            --nsg-name $cfg.NsgAppName `
            --name allow-https-to-storage `
            --priority 100 `
            --direction Outbound `
            --access Allow `
            --protocol Tcp `
            --source-address-prefixes VirtualNetwork `
            --source-port-ranges '*' `
            --destination-address-prefixes Storage `
            --destination-port-ranges 443 `
            --output none
    }

    # Default deny outbound (prioridad alta = se evalúa al final)
    az network nsg rule create `
        --resource-group $cfg.ResourceGroup `
        --nsg-name $cfg.NsgAppName `
        --name deny-all-outbound `
        --priority 4096 `
        --direction Outbound `
        --access Deny `
        --protocol '*' `
        --source-address-prefixes '*' `
        --source-port-ranges '*' `
        --destination-address-prefixes '*' `
        --destination-port-ranges '*' `
        --description "Default deny outbound" `
        --output none 2>$null
    if ($LASTEXITCODE -ne 0) {
        Write-Info "Regla deny-all-outbound ya existe (idempotente)"
    }

    Write-Ok "NSG app configurado"
}

function Ensure-NsgData {
    Write-Step "NSG datos: $($cfg.NsgDataName)"
    az network nsg create `
        --resource-group $cfg.ResourceGroup `
        --name $cfg.NsgDataName `
        --location $cfg.Location `
        --tags $tags `
        --output none

    # Solo trafico desde subnet de aplicacion (preparacion semana 2)
    $allowApp = Invoke-AzChecked -AllowFail -Command {
        az network nsg rule create `
            --resource-group $cfg.ResourceGroup `
            --nsg-name $cfg.NsgDataName `
            --name allow-from-app-subnet `
            --priority 100 `
            --direction Inbound `
            --access Allow `
            --protocol Tcp `
            --source-address-prefixes $cfg.SubnetAppPrefix `
            --source-port-ranges '*' `
            --destination-address-prefixes $cfg.SubnetDataPrefix `
            --destination-port-ranges 443 `
            --description "Only app subnet may reach data plane (week 2 stores)" `
            --output none
    }
    if ($allowApp.ExitCode -ne 0) {
        Write-Info "Regla allow-from-app-subnet ya existe (idempotente)"
    }

    $denyIn = Invoke-AzChecked -AllowFail -Command {
        az network nsg rule create `
            --resource-group $cfg.ResourceGroup `
            --nsg-name $cfg.NsgDataName `
            --name deny-all-inbound `
            --priority 4096 `
            --direction Inbound `
            --access Deny `
            --protocol '*' `
            --source-address-prefixes '*' `
            --source-port-ranges '*' `
            --destination-address-prefixes '*' `
            --destination-port-ranges '*' `
            --description "Default deny inbound" `
            --output none
    }
    if ($denyIn.ExitCode -ne 0) {
        Write-Info "Regla deny-all-inbound ya existe (idempotente)"
    }

    Write-Ok "NSG data configurado"
}

function Ensure-VNet {
    Write-Step "VNet: $($cfg.VNetName)"
    az network vnet create `
        --resource-group $cfg.ResourceGroup `
        --name $cfg.VNetName `
        --location $cfg.Location `
        --address-prefixes $cfg.VNetAddressPrefix `
        --tags $tags `
        --output none
    Write-Ok "VNet creada"
}

function Ensure-SubnetApp {
    Write-Step "Subnet app: $($cfg.SubnetAppName) ($($cfg.SubnetAppPrefix))"

    $exists = Get-AzTsv -Command {
        az network vnet subnet show `
            --resource-group $cfg.ResourceGroup `
            --vnet-name $cfg.VNetName `
            --name $cfg.SubnetAppName `
            --query name `
            --output tsv
    }

    if (-not $exists) {
        az network vnet subnet create `
            --resource-group $cfg.ResourceGroup `
            --vnet-name $cfg.VNetName `
            --name $cfg.SubnetAppName `
            --address-prefixes $cfg.SubnetAppPrefix `
            --network-security-group $cfg.NsgAppName `
            --service-endpoints Microsoft.Storage `
            --delegations Microsoft.Web/serverFarms `
            --output none
    }
    else {
        az network vnet subnet update `
            --resource-group $cfg.ResourceGroup `
            --vnet-name $cfg.VNetName `
            --name $cfg.SubnetAppName `
            --network-security-group $cfg.NsgAppName `
            --service-endpoints Microsoft.Storage `
            --delegations Microsoft.Web/serverFarms `
            --output none
    }

    Write-Ok "Subnet app con service endpoint Storage + delegacion App Service"
}

function Ensure-SubnetData {
    Write-Step "Subnet data: $($cfg.SubnetDataName) ($($cfg.SubnetDataPrefix))"

    $exists = Get-AzTsv -Command {
        az network vnet subnet show `
            --resource-group $cfg.ResourceGroup `
            --vnet-name $cfg.VNetName `
            --name $cfg.SubnetDataName `
            --query name `
            --output tsv
    }

    if (-not $exists) {
        az network vnet subnet create `
            --resource-group $cfg.ResourceGroup `
            --vnet-name $cfg.VNetName `
            --name $cfg.SubnetDataName `
            --address-prefixes $cfg.SubnetDataPrefix `
            --network-security-group $cfg.NsgDataName `
            --output none
    }
    else {
        az network vnet subnet update `
            --resource-group $cfg.ResourceGroup `
            --vnet-name $cfg.VNetName `
            --name $cfg.SubnetDataName `
            --network-security-group $cfg.NsgDataName `
            --output none
    }

    Write-Ok "Subnet data lista (reservada semana 2)"
}

function Ensure-SubnetPep {
    Write-Step "Subnet pep: $($cfg.SubnetPepName) ($($cfg.SubnetPepPrefix))"

    $exists = Get-AzTsv -Command {
        az network vnet subnet show `
            --resource-group $cfg.ResourceGroup `
            --vnet-name $cfg.VNetName `
            --name $cfg.SubnetPepName `
            --query name `
            --output tsv
    }

    if (-not $exists) {
        az network vnet subnet create `
            --resource-group $cfg.ResourceGroup `
            --vnet-name $cfg.VNetName `
            --name $cfg.SubnetPepName `
            --address-prefixes $cfg.SubnetPepPrefix `
            --output none
    }

    Write-Ok "Subnet pep lista (reservada)"
}

function Ensure-Storage {
    Write-Step "Storage account: $($cfg.StorageAccount)"

    $exists = Get-AzTsv -Command {
        az storage account show `
            --name $cfg.StorageAccount `
            --resource-group $cfg.ResourceGroup `
            --query name `
            --output tsv
    }

    if (-not $exists) {
        Invoke-AzChecked -Command {
            az storage account create `
                --name $cfg.StorageAccount `
                --resource-group $cfg.ResourceGroup `
                --location $cfg.Location `
                --sku $cfg.StorageSku `
                --kind StorageV2 `
                --min-tls-version TLS1_2 `
                --allow-blob-public-access false `
                --https-only true `
                --tags $tags `
                --output none
        } | Out-Null
        Write-Ok "Storage account creado"
    }
    else {
        Write-Info "Storage account ya existe - actualizando flags de seguridad"
        az storage account update `
            --name $cfg.StorageAccount `
            --resource-group $cfg.ResourceGroup `
            --allow-blob-public-access false `
            --https-only true `
            --min-tls-version TLS1_2 `
            --output none
        Write-Ok "Storage account actualizado"
    }

    Write-Step "Storage network ACL (deny + subnet app)"
    $subnetId = Get-AzTsv -Command {
        az network vnet subnet show `
            --resource-group $cfg.ResourceGroup `
            --vnet-name $cfg.VNetName `
            --name $cfg.SubnetAppName `
            --query id `
            --output tsv
    }

    az storage account update `
        --name $cfg.StorageAccount `
        --resource-group $cfg.ResourceGroup `
        --default-action Deny `
        --bypass AzureServices `
        --output none

    $rule = Invoke-AzChecked -AllowFail -Command {
        az storage account network-rule add `
            --account-name $cfg.StorageAccount `
            --resource-group $cfg.ResourceGroup `
            --subnet $subnetId `
            --output none
    }
    if ($rule.ExitCode -ne 0) {
        Write-Info "Regla de red Storage ya presente (idempotente)"
    }
    Write-Ok "Storage no alcanzable desde Internet (salvo excepciones AzureServices bypass)"
}

function Ensure-BlobAndQueue {
    Write-Step "Contenedor y cola"

    $created = Invoke-AzChecked -AllowFail -Command {
        az storage container create `
            --name $cfg.BlobContainer `
            --account-name $cfg.StorageAccount `
            --auth-mode login `
            --public-access off `
            --output none
    }

    if ($created.ExitCode -ne 0) {
        Write-Info "Aviso: container create puede fallar por firewall - reintentando con allow IP efimera"
        $myIp = (Invoke-RestMethod -Uri "https://api.ipify.org").Trim()
        Invoke-AzChecked -AllowFail -Command {
            az storage account network-rule add `
                --account-name $cfg.StorageAccount `
                --resource-group $cfg.ResourceGroup `
                --ip-address $myIp `
                --output none
        } | Out-Null

        Start-Sleep -Seconds 15

        az storage container create `
            --name $cfg.BlobContainer `
            --account-name $cfg.StorageAccount `
            --auth-mode login `
            --public-access off `
            --output none

        Invoke-AzChecked -AllowFail -Command {
            az storage account network-rule remove `
                --account-name $cfg.StorageAccount `
                --resource-group $cfg.ResourceGroup `
                --ip-address $myIp `
                --output none
        } | Out-Null
    }
    Write-Ok "Contenedor: $($cfg.BlobContainer) (private)"

    $queue = Invoke-AzChecked -AllowFail -Command {
        az storage queue create `
            --name $cfg.QueueName `
            --account-name $cfg.StorageAccount `
            --auth-mode login `
            --output none
    }

    if ($queue.ExitCode -ne 0) {
        $myIp = (Invoke-RestMethod -Uri "https://api.ipify.org").Trim()
        Invoke-AzChecked -AllowFail -Command {
            az storage account network-rule add `
                --account-name $cfg.StorageAccount `
                --resource-group $cfg.ResourceGroup `
                --ip-address $myIp `
                --output none
        } | Out-Null
        Start-Sleep -Seconds 10
        az storage queue create `
            --name $cfg.QueueName `
            --account-name $cfg.StorageAccount `
            --auth-mode login `
            --output none
        Invoke-AzChecked -AllowFail -Command {
            az storage account network-rule remove `
                --account-name $cfg.StorageAccount `
                --resource-group $cfg.ResourceGroup `
                --ip-address $myIp `
                --output none
        } | Out-Null
    }
    Write-Ok "Cola: $($cfg.QueueName)"
}

function Ensure-LifecyclePolicy {
    Write-Step "Lifecycle policy (cool tras 30 dias, prefijo cases/)"

    $policyPath = Join-Path $here "storage-lifecycle.json"
    if (-not (Test-Path $policyPath)) {
        throw "Falta $policyPath"
    }

    $policyArg = "@" + $policyPath
    $created = Invoke-AzChecked -AllowFail -Command {
        az storage account management-policy create `
            --account-name $cfg.StorageAccount `
            --resource-group $cfg.ResourceGroup `
            --policy $policyArg `
            --output none
    }
    if ($created.ExitCode -ne 0) {
        Invoke-AzChecked -Command {
            az storage account management-policy update `
                --account-name $cfg.StorageAccount `
                --resource-group $cfg.ResourceGroup `
                --policy $policyArg `
                --output none
        } | Out-Null
    }
    Write-Ok "Lifecycle aplicada"
}

function Ensure-AppService {
    Write-Step "App Service Plan: $($cfg.AppServicePlan) (SKU $($cfg.AppServiceSku))"

    $planExists = Get-AzTsv -Command {
        az appservice plan show `
            --name $cfg.AppServicePlan `
            --resource-group $cfg.ResourceGroup `
            --query name `
            --output tsv
    }

    if (-not $planExists) {
        Invoke-AzChecked -Command {
            az appservice plan create `
                --name $cfg.AppServicePlan `
                --resource-group $cfg.ResourceGroup `
                --location $cfg.Location `
                --sku $cfg.AppServiceSku `
                --is-linux `
                --tags $tags `
                --output none
        } | Out-Null
    }
    Write-Ok "Plan listo"

    Write-Step "Web App: $($cfg.WebAppName)"
    $appExists = Get-AzTsv -Command {
        az webapp show `
            --name $cfg.WebAppName `
            --resource-group $cfg.ResourceGroup `
            --query name `
            --output tsv
    }

    if (-not $appExists) {
        Invoke-AzChecked -Command {
            az webapp create `
                --name $cfg.WebAppName `
                --resource-group $cfg.ResourceGroup `
                --plan $cfg.AppServicePlan `
                --runtime $cfg.NodeVersion `
                --tags $tags `
                --output none
        } | Out-Null
    }

    Invoke-AzChecked -Command {
        az webapp identity assign `
            --name $cfg.WebAppName `
            --resource-group $cfg.ResourceGroup `
            --output none
    } | Out-Null

    Invoke-AzChecked -Command {
        az webapp update `
            --name $cfg.WebAppName `
            --resource-group $cfg.ResourceGroup `
            --https-only true `
            --output none
    } | Out-Null

    Invoke-AzChecked -Command {
        az webapp config set `
            --name $cfg.WebAppName `
            --resource-group $cfg.ResourceGroup `
            --ftps-state Disabled `
            --min-tls-version 1.2 `
            --always-on false `
            --output none
    } | Out-Null

    Invoke-AzChecked -Command {
        az webapp config appsettings set `
            --name $cfg.WebAppName `
            --resource-group $cfg.ResourceGroup `
            --settings `
                "AZURE_STORAGE_ACCOUNT_NAME=$($cfg.StorageAccount)" `
                "AZURE_BLOB_CONTAINER_NAME=$($cfg.BlobContainer)" `
                "AZURE_QUEUE_NAME=$($cfg.QueueName)" `
                "WEBSITE_RUN_FROM_PACKAGE=0" `
                "SCM_DO_BUILD_DURING_DEPLOYMENT=true" `
            --output none
    } | Out-Null

    # El deploy publica el codigo fuente (no un paquete pre-construido); Oryx
    # instala dependencias y ejecuta "next build" en el propio contenedor Linux
    # del App Service, evitando incompatibilidades de build cruzado (Windows -> Linux).
    Invoke-AzChecked -Command {
        az webapp config set `
            --name $cfg.WebAppName `
            --resource-group $cfg.ResourceGroup `
            --startup-file "npm start" `
            --output none
    } | Out-Null

    Write-Ok "Web App + Managed Identity + App Settings"
}

function Ensure-VNetIntegration {
    Write-Step "VNet integration -> $($cfg.SubnetAppName)"

    $vnet = Invoke-AzChecked -AllowFail -Command {
        az webapp vnet-integration add `
            --name $cfg.WebAppName `
            --resource-group $cfg.ResourceGroup `
            --vnet $cfg.VNetName `
            --subnet $cfg.SubnetAppName `
            --output none
    }
    if ($vnet.ExitCode -ne 0) {
        Write-Info "VNet integration ya configurada o en progreso (idempotente)"
    }
    else {
        Write-Ok "VNet integration activa"
    }

    # vnetRouteAllEnabled=true forzaria TODO el trafico saliente (incluidas las
    # llamadas de Managed Identity a Azure AD y el build remoto vs npm) a pasar
    # por la NSG deny-by-default de snet-app, que solo permite HTTPS a Storage.
    # El aislamiento de la capa de datos ya lo garantiza el firewall del storage
    # account (Ensure-Storage) de forma independiente, asi que se deja en false.
    Invoke-AzChecked -Command {
        az webapp config set `
            --name $cfg.WebAppName `
            --resource-group $cfg.ResourceGroup `
            --vnet-route-all-enabled false `
            --output none
    } | Out-Null
}

function Test-RoleAssigned {
    param(
        [Parameter(Mandatory)][string]$PrincipalId,
        [Parameter(Mandatory)][string]$RoleName,
        [Parameter(Mandatory)][string]$Scope
    )
    $existing = Get-AzTsv -Command {
        az role assignment list `
            --assignee $PrincipalId `
            --scope $Scope `
            --query "[?roleDefinitionName=='$RoleName'].id" `
            --output tsv
    }
    return -not [string]::IsNullOrWhiteSpace($existing)
}

function Ensure-RoleAssignment {
    param(
        [Parameter(Mandatory)][string]$PrincipalId,
        [Parameter(Mandatory)][string]$RoleId,
        [Parameter(Mandatory)][string]$RoleName,
        [Parameter(Mandatory)][string]$Scope,
        [Parameter(Mandatory)][string]$Description
    )

    if (Test-RoleAssigned -PrincipalId $PrincipalId -RoleName $RoleName -Scope $Scope) {
        Write-Info "$RoleName ya asignado (idempotente)"
        return
    }

    # Una identidad administrada recien creada tarda en propagar en Azure AD;
    # los primeros intentos pueden fallar con PrincipalNotFound.
    $maxAttempts = 5
    for ($attempt = 1; $attempt -le $maxAttempts; $attempt++) {
        $result = Invoke-AzChecked -AllowFail -Command {
            az role assignment create `
                --assignee-object-id $PrincipalId `
                --assignee-principal-type ServicePrincipal `
                --role $RoleId `
                --scope $Scope `
                --output none
        }
        if ($result.ExitCode -eq 0) {
            Write-Ok "$RoleName -> $Description"
            return
        }
        if (Test-RoleAssigned -PrincipalId $PrincipalId -RoleName $RoleName -Scope $Scope) {
            Write-Info "$RoleName ya asignado (idempotente)"
            return
        }
        if ($attempt -lt $maxAttempts) {
            Write-Info "$RoleName no asignado aun (intento $attempt/$maxAttempts) - reintentando en 10s (propagacion AAD)"
            Start-Sleep -Seconds 10
        }
    }

    throw "No se pudo asignar el rol '$RoleName' a $PrincipalId tras $maxAttempts intentos: $($result.Output | Out-String)"
}

function Ensure-RoleAssignments {
    Write-Step "RBAC data-plane (rol Servicio / Managed Identity)"

    $principalId = Get-AzTsv -Command {
        az webapp identity show `
            --name $cfg.WebAppName `
            --resource-group $cfg.ResourceGroup `
            --query principalId `
            --output tsv
    }

    if (-not $principalId) {
        throw "Managed Identity no disponible en $($cfg.WebAppName)"
    }
    Write-Info "PrincipalId: $principalId"

    $storageId = Get-AzTsv -Command {
        az storage account show `
            --name $cfg.StorageAccount `
            --resource-group $cfg.ResourceGroup `
            --query id `
            --output tsv
    }

    Ensure-RoleAssignment -PrincipalId $principalId -RoleId $cfg.RoleBlobDataContributor `
        -RoleName "Storage Blob Data Contributor" -Scope $storageId -Description "upload documentos"

    Ensure-RoleAssignment -PrincipalId $principalId -RoleId $cfg.RoleQueueDataContributor `
        -RoleName "Storage Queue Data Contributor" -Scope $storageId -Description "cola ingest"
}

function Write-Summary {
    $hostName = az webapp show `
        --name $cfg.WebAppName `
        --resource-group $cfg.ResourceGroup `
        --query defaultHostName `
        --output tsv

    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host " Centinela - despliegue completado"
    Write-Host "========================================" -ForegroundColor Green
    Write-Host " Resource group : $($cfg.ResourceGroup)"
    Write-Host " Region         : $($cfg.Location)"
    Write-Host " VNet           : $($cfg.VNetName) ($($cfg.VNetAddressPrefix))"
    Write-Host "   - $($cfg.SubnetAppName)  $($cfg.SubnetAppPrefix)"
    Write-Host "   - $($cfg.SubnetDataName) $($cfg.SubnetDataPrefix)  [sem.2]"
    Write-Host "   - $($cfg.SubnetPepName)  $($cfg.SubnetPepPrefix)  [reservada]"
    Write-Host " Storage        : $($cfg.StorageAccount)"
    Write-Host "   - blob       : $($cfg.BlobContainer) (private)"
    Write-Host "   - queue      : $($cfg.QueueName)"
    Write-Host " Web App        : https://$hostName"
    Write-Host " Plan / SKU     : $($cfg.AppServicePlan) / $($cfg.AppServiceSku)"
    Write-Host " Identity       : SystemAssigned (Managed Identity)"
    Write-Host ""
    Write-Host " Siguiente:"
    Write-Host "   1. Publicar la app Next.js al Web App"
    Write-Host "   2. infra/scripts/test-isolation.ps1"
    Write-Host "   3. Al cierre de jornada: .\shutdown.ps1"
    Write-Host ""
    Write-Host " Idempotencia - casos no perfectos:"
    Write-Host "   - Nombres globales (storage/webapp): si están tomados, cambiar variables.ps1"
    Write-Host "   - role assignment create: avisa si ya existe (OK)"
    Write-Host "   - vnet-integration add: avisa si ya existe (OK)"
    Write-Host "   - container/queue tras firewall: usa IP efímera del operador y la retira"
    Write-Host "========================================" -ForegroundColor Green
}

# --- main ---
Write-Host "Centinela deploy (Azure CLI)" -ForegroundColor Cyan
Write-Host "RG=$($cfg.ResourceGroup)  Location=$($cfg.Location)"
Assert-AzCli
Ensure-Providers
Ensure-ResourceGroup
Ensure-NsgApp
Ensure-NsgData
Ensure-VNet
Ensure-SubnetApp
Ensure-SubnetData
Ensure-SubnetPep
Ensure-Storage
Ensure-BlobAndQueue
Ensure-LifecyclePolicy
Ensure-AppService
Ensure-VNetIntegration
Ensure-RoleAssignments
Write-Summary
