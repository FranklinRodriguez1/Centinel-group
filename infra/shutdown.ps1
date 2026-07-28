<#
.SYNOPSIS
    Apagado diario: detiene recursos que consumen crédito. No elimina el RG.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $here "variables.ps1")
$cfg = Get-CentinelaConfig

Write-Host "==> Centinela shutdown (diario)" -ForegroundColor Yellow
Write-Host "    RG: $($cfg.ResourceGroup)"

$state = az webapp show `
    --resource-group $cfg.ResourceGroup `
    --name $cfg.WebAppName `
    --query "state" `
    --output tsv 2>$null

if (-not $state) {
    throw "Web App $($cfg.WebAppName) no encontrada en $($cfg.ResourceGroup)"
}

if ($state -eq "Stopped") {
    Write-Host "    Ya estaba detenida." -ForegroundColor Green
}
else {
    az webapp stop `
        --resource-group $cfg.ResourceGroup `
        --name $cfg.WebAppName `
        --output none
    Write-Host "    App Service detenido: $($cfg.WebAppName)" -ForegroundColor Green
}

Write-Host ""
Write-Host "    Evidencia: guardar esta salida en docs/evidence/daily-shutdown/"
Write-Host "    Para reanudar: az webapp start -g $($cfg.ResourceGroup) -n $($cfg.WebAppName)"
