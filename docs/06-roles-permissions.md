# 06 — Roles y permisos

## Roles

| Rol | Función de negocio |
|-----|--------------------|
| Administrador | Operar infra y RBAC |
| Analista de fraude | Consultar casos/docs (sem. 2+); sin control plane |
| Auditor | Solo lectura |
| Servicio | MI de la API: blob/queue data plane |

## Matriz (semana 1 — borrador)

| Rol | Plano | Permiso / rol Azure | Operación del sistema |
|-----|-------|---------------------|------------------------|
| Servicio | Datos | Storage Blob Data Contributor | Cargar documento de identidad |
| Servicio | Datos | Storage Queue Data Contributor | Escribir/leer cola de ingesta |
| Servicio | Control | — | Ninguno (no crea recursos) |
| Analista | Control | — | Denegado modificar infra |
| Auditor | Control | Reader (borrador) | Solo lectura |

## Pruebas negativas

Ver `infra/scripts/test-negative-access.ps1` y `evidence/negative-access/`.
