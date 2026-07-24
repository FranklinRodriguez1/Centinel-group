# 09 — Prueba de aislamiento

## Procedimiento

```powershell
cd infra\scripts
.\test-isolation.ps1
```

## Resultado esperado

Acceso anónimo/desde Internet a Blob **denegado** (403/timeout/conexión rechazada).

## Evidencia

Guardar salida CLI en `evidence/isolation/`.
