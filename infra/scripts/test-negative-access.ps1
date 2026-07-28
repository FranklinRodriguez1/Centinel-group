<#
.SYNOPSIS
    Ejecuta las 3 pruebas negativas de RBAC (entregable #10) y guarda evidencia.

.DESCRIPTION
    Requiere 3 identidades de prueba con los roles ya asignados segun la matriz
    de docs/06-roles-permissions.md:
      - Analista: rol "Reader" (o el custom role de Analista) en el resource group.
      - Auditor:  rol "Reader" en el resource group.
      - Servicio: SIN ningun rol de control plane (solo data plane en Storage).

    Cada prueba hace login como la identidad correspondiente (service principal),
    intenta la accion prohibida, captura el error real de Azure y hace logout
    para no dejar esa sesion activa en la maquina.

.NOTES
    Bloqueador conocido (2026-07-28): en esta suscripcion/tenant, la cuenta
    operativa no tiene permisos de Entra ID para crear app registrations
    ("az ad sp create-for-rbac" -> Insufficient privileges). Es una restriccion
    de directorio (Entra ID), no de Azure RBAC, y no se puede resolver con mas
    permisos de suscripcion: se necesita que un Global Administrator del tenant
    cree los service principals o habilite el registro de apps para usuarios.
    Hasta entonces, este script se ejecuta pasando appId/password/tenant de
    service principals creados manualmente (portal o por un admin del tenant).

.PARAMETER AnalistaAppId
.PARAMETER AnalistaPassword
.PARAMETER AuditorAppId
.PARAMETER AuditorPassword
.PARAMETER ServicioAppId
.PARAMETER ServicioPassword
#>
[CmdletBinding()]
param(
    [string]$AnalistaAppId,
    [SecureString]$AnalistaPassword,
    [string]$AuditorAppId,
    [SecureString]$AuditorPassword,
    [string]$ServicioAppId,
    [SecureString]$ServicioPassword
)

$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $here "..\variables.ps1")
$cfg = Get-CentinelaConfig
$tenantId = az account show --query tenantId --output tsv
$evidenceDir = Join-Path $here "..\..\docs\evidence\negative-access"
$date = Get-Date -Format "yyyy-MM-dd"
$evidenceFile = Join-Path $evidenceDir "$date-rbac-negative-tests.md"

if (-not $AnalistaAppId -or -not $AuditorAppId -or -not $ServicioAppId) {
    Write-Host @"
Faltan credenciales de las identidades de prueba. Este script necesita
service principals ya creados y asignados segun docs/06-roles-permissions.md:

  .\test-negative-access.ps1 ``
    -AnalistaAppId <appId> -AnalistaPassword (ConvertTo-SecureString <secret> -AsPlainText -Force) ``
    -AuditorAppId  <appId> -AuditorPassword  (ConvertTo-SecureString <secret> -AsPlainText -Force) ``
    -ServicioAppId <appId> -ServicioPassword (ConvertTo-SecureString <secret> -AsPlainText -Force)

Ver la seccion .NOTES de este archivo: en este tenant la cuenta operativa no
tiene permisos de Entra ID para crear los service principals directamente
("Insufficient privileges" al ejecutar az ad sp create-for-rbac). Se requiere
que un Global Administrator los cree, o habilite el registro de apps.

Checklist manual mientras tanto:
1. Analista intenta modificar NSG / App Settings -> Denegado
2. Auditor intenta cualquier write -> Denegado
3. Servicio (MI) intenta az group create / crear recurso -> Denegado
"@
    exit 1
}

function Invoke-DeniedTest {
    param(
        [string]$Label,
        [string]$AppId,
        [SecureString]$Password,
        [scriptblock]$ForbiddenAction
    )

    Write-Host "==> $Label" -ForegroundColor Cyan
    $plainPassword = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto(
        [System.Runtime.InteropServices.Marshal]::SecureStringToGlobalAllocUnicode($Password)
    )
    az login --service-principal -u $AppId -p $plainPassword --tenant $tenantId --output none
    Remove-Variable plainPassword

    $output = & $ForbiddenAction 2>&1
    $exitCode = $LASTEXITCODE

    az logout --output none 2>$null

    $denied = ($exitCode -ne 0) -and ($output -match "Authoriz|Forbidden|does not have authorization|AccessDenied")
    return [pscustomobject]@{
        Label    = $Label
        Denied   = $denied
        ExitCode = $exitCode
        Output   = ($output | Out-String).Trim()
    }
}

$results = @()

$results += Invoke-DeniedTest -Label "Analista modifica NSG (control plane)" -AppId $AnalistaAppId -Password $AnalistaPassword -ForbiddenAction {
    az network nsg rule update --resource-group $cfg.ResourceGroup --nsg-name $cfg.NsgAppName --name allow-https-to-storage --priority 200 --output none
}

$results += Invoke-DeniedTest -Label "Auditor intenta escribir (stop webapp)" -AppId $AuditorAppId -Password $AuditorPassword -ForbiddenAction {
    az webapp stop --name $cfg.WebAppName --resource-group $cfg.ResourceGroup --output none
}

$results += Invoke-DeniedTest -Label "Servicio (MI) intenta crear un recurso" -AppId $ServicioAppId -Password $ServicioPassword -ForbiddenAction {
    az group create --name "should-not-exist-rg" --location $cfg.Location --output none
}

# Re-autenticar con la cuenta operativa original tras las pruebas
Write-Host "==> Reautenticando con la cuenta operativa" -ForegroundColor Yellow
az login --output none

$lines = @("# Pruebas negativas de acceso — $date", "")
foreach ($r in $results) {
    $status = if ($r.Denied) { "DENEGADO (correcto)" } else { "PERMITIDO (FALLA - revisar)" }
    $lines += "## $($r.Label)"
    $lines += "**Resultado:** $status"
    $lines += '```'
    $lines += $r.Output
    $lines += '```'
    $lines += ""
}
$lines | Out-File -FilePath $evidenceFile -Encoding utf8

Write-Host "Evidencia guardada en $evidenceFile" -ForegroundColor Green
$results | Format-Table Label, Denied, ExitCode
