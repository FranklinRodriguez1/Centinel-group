<#
.SYNOPSIS
    Empaqueta el codigo fuente de la app Next.js y lo publica al Web App via zip deploy.

.DESCRIPTION
    Excluye node_modules/.next/.git y demas artefactos locales. El Web App
    (configurado por deploy.ps1 con SCM_DO_BUILD_DURING_DEPLOYMENT=true) ejecuta
    "npm install" + "npm run build" en su propio contenedor Linux (Oryx),
    evitando incompatibilidades de build cruzado (p.ej. compilar en Windows y
    ejecutar en Linux).

.NOTES
    No usar Compress-Archive: en este entorno genero entradas de zip con
    separador de ruta "\" en vez de "/", lo que impide a Oryx/Linux reconocer
    la estructura de carpetas (falla con "Couldn't find any pages or app directory").
    Se arma el zip a mano con System.IO.Compression forzando "/".
#>
[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$repoRoot = Split-Path -Parent $here
. (Join-Path $here "variables.ps1")
$cfg = Get-CentinelaConfig

$excludeDirs = @('node_modules', '.next', '.git', '.vscode', 'coverage', 'playwright-report', 'test-results', '.turbo')
$zipPath = Join-Path $repoRoot "deploy.zip"

if (Test-Path $zipPath) { Remove-Item $zipPath -Force }

Write-Host "==> Empaquetando codigo fuente (excluye: $($excludeDirs -join ', '))" -ForegroundColor Cyan

$files = Get-ChildItem -Path $repoRoot -Recurse -File -Force | Where-Object {
    $rel = $_.FullName.Substring($repoRoot.Length + 1)
    $parts = $rel -split '\\'
    -not ($parts | Where-Object { $excludeDirs -contains $_ })
}

$zip = [System.IO.Compression.ZipFile]::Open($zipPath, [System.IO.Compression.ZipArchiveMode]::Create)
try {
    foreach ($file in $files) {
        $rel = $file.FullName.Substring($repoRoot.Length + 1) -replace '\\', '/'
        [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $file.FullName, $rel, [System.IO.Compression.CompressionLevel]::Optimal) | Out-Null
    }
}
finally {
    $zip.Dispose()
}

Write-Host "    Zip: $zipPath ($([math]::Round((Get-Item $zipPath).Length / 1MB, 2)) MB)"

Write-Host "==> Publicando en $($cfg.WebAppName) (zip deploy, build remoto Oryx)" -ForegroundColor Cyan
az webapp deployment source config-zip `
    --resource-group $cfg.ResourceGroup `
    --name $cfg.WebAppName `
    --src $zipPath `
    --timeout 1800

Write-Host ""
Write-Host "==> Publicacion completada" -ForegroundColor Green
Write-Host "    URL: https://$($cfg.WebAppName).azurewebsites.net"
Write-Host "    Nota: el primer build remoto puede tardar varios minutos en el plan B1."
