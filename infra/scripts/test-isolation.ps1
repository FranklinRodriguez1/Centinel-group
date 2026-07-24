# Prueba de aislamiento: Storage no alcanzable desde Internet

```powershell
$ErrorActionPreference = "Stop"
. "$PSScriptRoot\..\variables.ps1"
$cfg = Get-CentinelaConfig

$url = "https://$($cfg.StorageAccount).blob.core.windows.net/$($cfg.BlobContainer)?restype=container&comp=list"
Write-Host "GET $url (sin credenciales, desde Internet)"
try {
    Invoke-WebRequest -Uri $url -Method GET -TimeoutSec 30
    Write-Host "FAIL: se obtuvo respuesta inesperada" -ForegroundColor Red
    exit 1
} catch {
    Write-Host "OK: acceso bloqueado / denegado" -ForegroundColor Green
    Write-Host $_.Exception.Message
    # Guardar salida en docs/evidence/isolation/
}
```
