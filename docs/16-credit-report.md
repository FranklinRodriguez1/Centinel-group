# 16 — Reporte de crédito consumido

**Fecha de corte:** 2026-07-28
**Fuente:** `az consumption usage list` (26 líneas de uso: Storage LRS, App Service B1 en `centralus`)

| Semana | Consumido USD (verificado) | Proyección |
|--------|------------------------------|------------|
| 1 | **USD 0.00** (facturación con rezago de 24–48h; recursos activos hace pocos días) | — |
| 2 (proy.) | | ~USD 15–25 (agrega Cosmos DB/Postgres serverless + Service Bus, semana 2) |
| 3 (proy.) | | ~USD 20–35 (agrega escalado de instancias, semana 3) |
| **Total 21d (proy.)** | | **~USD 55–90** de USD 200 disponibles |

Meta sem. 1: **< 20 USD**. ✅ Cumplida (USD 0.00 registrados a la fecha de corte).

## Notas sobre la proyección

- La proyección de semanas 2–3 es una estimación basada en el catálogo de servicios previsto en `context.md` (§1: bases de datos, mensajería, IA), no en consumo real todavía.
- El principal riesgo de agotamiento de crédito, según `context.md` §6, es **dejar recursos corriendo durante periodos de inactividad** — de ahí la disciplina de `shutdown.ps1` al cierre de cada jornada.
- Recalcular esta tabla al cierre de cada semana con datos reales de `az consumption usage list` en vez de la proyección.
