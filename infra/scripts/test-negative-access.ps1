# Pruebas negativas de acceso (entregable #10)
# Ejecutar con identidades de Analista / Auditor / Servicio según matriz RBAC.
# Registrar evidencia en docs/evidence/negative-access/

Write-Host @"
Checklist (manual / az con SP de prueba):
1. Analista intenta modificar NSG / App Settings → Denegado
2. Auditor intenta cualquier write → Denegado
3. Servicio (MI) intenta az group create / crear recurso → Denegado
"@
