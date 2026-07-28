<#
.SYNOPSIS
    Elimina el grupo de recursos completo (validación de cierre §4.1).
#>
[CmdletBinding()]
param(
    [switch]$Yes
)

$ErrorActionPreference = "Stop"

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $here "variables.ps1")
$cfg = Get-CentinelaConfig

Write-Host "==> DESTROY resource group $($cfg.ResourceGroup)" -ForegroundColor Red

if (-not $Yes) {
    $confirm = Read-Host "Escribe el nombre del resource group para confirmar"
    if ($confirm -ne $cfg.ResourceGroup) {
        Write-Host "Abortado." -ForegroundColor Yellow
        exit 1
    }
}

az group delete --name $cfg.ResourceGroup --yes --no-wait
Write-Host "==> Eliminación solicitada (async)."
Write-Host "    Verificar: az group show -n $($cfg.ResourceGroup)"
