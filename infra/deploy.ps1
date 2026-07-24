<#
.SYNOPSIS
    Provision Centinela week-1 infrastructure on an empty subscription.
.NOTES
    Idempotent where Azure CLI / Bicep allow. Document non-idempotent cases in infra/README.md.
#>
$ErrorActionPreference = "Stop"

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $here "variables.ps1")
$cfg = Get-CentinelaConfig

Write-Host "==> Centinela deploy" -ForegroundColor Cyan
Write-Host "    RG:       $($cfg.ResourceGroup)"
Write-Host "    Location: $($cfg.Location)"

# Ensure resource group
az group create `
    --name $cfg.ResourceGroup `
    --location $cfg.Location `
    --tags project=$($cfg.Tags.project) environment=$($cfg.Tags.environment) `
    | Out-Null

$paramFile = Join-Path $here "bicep\main.bicepparam"
$template = Join-Path $here "bicep\main.bicep"

Write-Host "==> Deploying Bicep..." -ForegroundColor Cyan
az deployment group create `
    --resource-group $cfg.ResourceGroup `
    --template-file $template `
    --parameters $paramFile `
    --name "centinela-week1-$(Get-Date -Format 'yyyyMMddHHmmss')"

Write-Host ""
Write-Host "==> Deploy complete" -ForegroundColor Green
Write-Host "    Web app:  https://$($cfg.WebAppName).azurewebsites.net"
Write-Host "    Storage:  $($cfg.StorageAccount)"
Write-Host "    Queue:    $($cfg.QueueName)"
Write-Host "    Next:     follow root README for app settings and smoke tests"
