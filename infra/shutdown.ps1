<#
.SYNOPSIS
    End-of-day shutdown — stop credit-consuming compute. Does NOT delete the resource group.
#>
$ErrorActionPreference = "Stop"

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $here "variables.ps1")
$cfg = Get-CentinelaConfig

Write-Host "==> Centinela shutdown (daily)" -ForegroundColor Yellow

az webapp stop `
    --resource-group $cfg.ResourceGroup `
    --name $cfg.WebAppName

Write-Host "==> App Service stopped: $($cfg.WebAppName)" -ForegroundColor Green
Write-Host "    Evidence: save CLI output under docs/evidence/daily-shutdown/"
