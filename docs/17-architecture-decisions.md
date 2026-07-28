# 17 — Decisiones de arquitectura (ADR)

Documento vivo — semanas 1–3.

## ADR-001 — Stack de aplicación

- **Decisión:** Next.js (App Router) + TypeScript en la raíz del repo, desplegado en Azure App Service Linux.
- **Motivo:** Un solo runtime para API (y UI futura); sin monorepo (`apps/`) porque el stack es únicamente Next.js.
- **Estado:** Aceptada (semana 1).

## ADR-002 — IaC

- **Decisión:** Scripts PowerShell + **Azure CLI** (`deploy` / `shutdown` / `destroy`). Valores solo en `variables.ps1`.
- **Motivo:** Cumple el requisito de aprovisionar con la CLI de la plataforma; Windows-first; idempotencia documentada.
- **Estado:** Aceptada.

## ADR-003 — Aislamiento de datos

- **Decisión:** Storage firewall + service endpoint en subnet app (sin Private Endpoint en sem. 1).
- **Motivo:** Requisito de no exposición a Internet sin coste de PE.
- **Estado:** Propuesta — validar con prueba de aislamiento.

## ADR-004 — Dinero como entero

- **Decisión:** `amountMinor` (enteros), no floating point.
- **Estado:** Aceptada.
