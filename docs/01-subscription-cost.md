# 01 — Suscripción y control de costo

## Estado

- [x] Suscripción operativa: **Azure Centinela** (`489464e0-538b-4f34-9748-35a7fffd0bb0`), estado `Enabled`
- [x] Crédito: **USD 200** (Azure Free Trial, 30 días de vigencia)
- [x] Comportamiento al agotar crédito: documentado abajo
- [ ] Alertas de presupuesto configuradas por API — **bloqueado**, ver nota

## Límite de gasto y comportamiento al agotarse

Azure Free Trial aplica un **límite de gasto (spending limit)** activado por defecto: cuando el consumo alcanza el crédito asignado, los recursos de pago se **detienen automáticamente** (no se generan cargos a una tarjeta) hasta que el titular decida quitar el límite y pasar a pago por uso, o hasta la renovación del período. Esto se verifica desde el portal (Cost Management + Billing → mi suscripción → "Límite de gasto"), no expuesto por `az cli` para este tipo de cuenta.

**Consecuencia para Centinela:** si el crédito se agota antes de terminar el proyecto (21 días), los recursos (App Service, Storage) dejan de estar disponibles hasta liberar el límite. Esto refuerza la necesidad del script de apagado diario (`shutdown.ps1`) para minimizar consumo en horas no laborables.

## Alertas de presupuesto — umbrales

| Umbral | Acción |
|--------|--------|
| 50% (USD 100) | Aviso al equipo (email) |
| 80% (USD 160) | Revisar recursos idle + ejecutar `shutdown.ps1` |
| 90% (USD 180) | Congelar despliegues no esenciales |

**Nota de implementación:** se intentó crear el budget vía API (`Microsoft.Consumption/budgets`) con `az rest`, pero la cuenta devuelve `RBACAccessDenied` — la creación de budgets en este tipo de suscripción (cuenta MOSA/consumer) requiere permisos a nivel de **Billing Account**, no cubiertos por el rol `Owner` a nivel de suscripción. **Acción pendiente para el titular:** configurar el budget con estos mismos umbrales manualmente desde el portal (Cost Management + Billing → Budgets → Add), ya que ese flujo sí acepta las credenciales de la cuenta de facturación.

## Consumo verificado

- Consultado el 2026-07-28 vía `az consumption usage list`: 26 líneas de uso registradas (Storage, App Service), **costo acumulado USD 0.00** (los recursos llevan pocos días activos; la facturación de Azure tiene un rezago típico de 24–48h en reflejar cargos).
- Ver `16-credit-report.md` para el reporte de crédito consumido con proyección a 3 semanas.
