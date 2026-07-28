# Prueba de humo end-to-end — Web App desplegado

**Fecha:** 2026-07-28
**URL:** https://app-centinela-js-dev.azurewebsites.net

## 1. Transacción válida

```
POST /api/transactions
{"id":"tx-smoke-001","accountId":"acc-001","amountMinor":1500,"currency":"USD",
 "occurredAt":"2026-07-28T13:56:08Z","location":{"latitude":4.711,"longitude":-74.0721},
 "merchantId":"merchant-01"}
```
→ `202 {"id":"tx-smoke-001","status":"accepted","receivedAt":"2026-07-28T13:56:09.256Z"}`

## 2. Recuperación por ID

```
GET /api/transactions/tx-smoke-001
```
→ `200` con el payload persistido completo.

## 3. Transacción inválida (monto negativo)

```
POST /api/transactions {"amountMinor": -100, ...}
```
→ `400 {"error":"amountMinor is out of range"}` (sin exponer detalle interno)

## 4. Carga de documento

```
POST /api/documents (multipart: caseId=case-smoke-001, file=test.png)
```
→ `201 {"objectName":"cases/case-smoke-001/7ed5eeba-4b80-45e1-8bb7-4c3d1d2c7dce.png","caseId":"case-smoke-001"}`

Nota: el primer intento devolvió `500` porque la asignación de rol `Storage Blob Data Contributor`
de la Managed Identity había quedado huérfana tras recrear el Web App (ver fix en `infra/deploy.ps1`,
función `Ensure-RoleAssignment`). Reasignado el rol, la carga funcionó en el siguiente intento.

## 5. Aislamiento de red

Ver `docs/evidence/isolation/2026-07-27-storage-from-internet.md` — el contenedor de blobs no es alcanzable sin autenticación desde Internet (403).

## 6. Cola

Ver `docs/evidence/queue/2026-07-28-write-read-delete.md`.

**Conclusión:** los cuatro escenarios de la validación de cierre (§4.4, §4.5, §4.6, §4.7 de `context.md`) quedan demostrados sobre el despliegue real.
