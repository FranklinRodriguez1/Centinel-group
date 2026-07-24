<#
.SYNOPSIS
    Delete the resource group (closure validation §4 step 1). Irreversible for RG contents.
#>
$ErrorActionPreference = "Stop"

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $here "variables.ps1")
$cfg = Get-CentinelaConfig

Write-Host "==> DESTROY resource group $($cfg.ResourceGroup)" -ForegroundColor Red
$confirm = Read-Host "Type the resource group name to confirm"
if ($confirm -ne $cfg.ResourceGroup) {
    Write-Host "Aborted." -ForegroundColor Yellow
    exit 1
}

az group delete --name $cfg.ResourceGroup --yes --no-wait
Write-Host "==> Delete requested (async). Verify with: az group show -n $($cfg.ResourceGroup)"
