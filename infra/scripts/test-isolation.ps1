# Prueba de aislamiento: Storage no alcanzable desde Internet

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\..\variables.ps1"
$cfg = Get-CentinelaConfig

$url = "https://$($cfg.StorageAccount).blob.core.windows.net/$($cfg.BlobContainer)?restype=container&comp=list"
Write-Host "GET $url"
Write-Host "(sin credenciales, desde Internet)"

try {
    $response = Invoke-WebRequest -Uri $url -Method GET -TimeoutSec 30
    Write-Host "FAIL: HTTP $($response.StatusCode) - no debería ser alcanzable" -ForegroundColor Red
    exit 1
}
catch {
    Write-Host "OK: acceso bloqueado / denegado" -ForegroundColor Green
    Write-Host $_.Exception.Message
    Write-Host "Guardar esta salida en docs/evidence/isolation/"
    exit 0
}
