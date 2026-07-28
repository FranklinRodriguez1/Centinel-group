# 06 — Roles y permisos

## Roles

| Rol | Función de negocio |
|-----|--------------------|
| Administrador | Operar infra y RBAC |
| Analista de fraude | Consultar casos/docs (sem. 2+); sin control plane |
| Auditor | Solo lectura |
| Servicio | MI de la API: blob/queue data plane |

## Matriz (semana 1)

| Rol | Plano | Permiso / rol Azure | Operación del sistema |
|-----|-------|---------------------|------------------------|
| Servicio | Datos | Storage Blob Data Contributor | Cargar documento de identidad (upload-document) |
| Servicio | Datos | Storage Queue Data Contributor | Escribir/leer cola de ingesta |
| Servicio | Control | — (ninguno) | No administra ni crea recursos — identidad gestionada por la plataforma |
| Analista | Control | — (ninguno) | Denegado modificar infra |
| Analista | Datos | Storage Blob Data Reader (reservado sem. 2+) | Consultar documentos de caso al escalar |
| Auditor | Control | Reader (a nivel de resource group `centinela-rg-dev`) | Solo lectura de toda la infraestructura, sin permiso de escritura |
| Administrador | Control | Owner / Contributor (a nivel de suscripción) | Aprovisionar infraestructura, gestionar RBAC, ejecutar `deploy.ps1`/`destroy.ps1` |
| Administrador | Datos | — (no opera datos de negocio directamente) | El acceso a datos de negocio pasa por el rol Servicio, no por Administrador |

Cada permiso listado tiene asociada la operación concreta que lo requiere (columna
derecha); no hay permisos "por si acaso". El rol Servicio nunca recibe permisos de
plano de control: aprovisionar/eliminar recursos es responsabilidad exclusiva de
Administrador vía los scripts de `infra/`.

## Pruebas negativas

Ver `infra/scripts/test-negative-access.ps1` (script ejecutable, parametrizado) y
`evidence/negative-access/` (evidencia y bloqueador de tenant registrado el 2026-07-28).
