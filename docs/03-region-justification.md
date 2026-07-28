# 03 — Justificación de región

## Decisión

**Central US (`centralus`)**

## Criterios

| Criterio | Evaluación |
|----------|------------|
| Latencia (célula) | Aceptable para el laboratorio |
| Disponibilidad App Service B1 | Verificada: cuota disponible (a diferencia de eastus/eastus2/westus2, con límite 0) |
| VNet + Storage + App en misma región | Cumplido (requisito de VNet integration) |
| Costo | SKU B1; sin cambio de precio por región relevante para el presupuesto free |

## Evidencia de descarte de East US

En `eastus`, `eastus2` y `westus2` la suscripción devolvió `SubscriptionIsOverQuotaForSku` / `Total VMs: 0` al crear App Service Plan B1. En `centralus` el plan B1 se creó correctamente.

## Recursos desplegados

- RG: `centinela-rg-dev`
- Web App: `https://app-centinela-js-dev.azurewebsites.net`
