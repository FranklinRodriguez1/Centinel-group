# 02 — Informe de cuotas

**Fecha de verificación:** 2026-07-28
**Suscripción:** Azure Centinela (`489464e0-538b-4f34-9748-35a7fffd0bb0`)
**Región evaluada:** `centralus` (ver justificación en `03-region-justification.md`)

## Capacidad de cómputo

| Recurso | Cuota | Notas |
|---------|-------|-------|
| App Service Plan B1 (Linux) | Disponible en `centralus` | Verificado empíricamente: `az appservice plan create --sku B1` tuvo éxito en `centralus`. En `eastus`, `eastus2` y `westus2` la misma operación devolvió `SubscriptionIsOverQuotaForSku` (cuota efectiva 0 para Basic Linux en esa suscripción) |
| Microsoft.Compute (VMs IaaS) | **No registrado** en la suscripción (`az provider show -n Microsoft.Compute` → `NotRegistered`) | No es un bloqueo: la arquitectura de Centinela es 100% PaaS (App Service + Storage), no requiere VMs IaaS. Se documenta porque un intento de aprovisionar un recurso `Microsoft.Compute/virtualMachines` fallaría hasta registrar el provider y solicitar cuota de cores |
| Storage Account (Standard_LRS) | Disponible | Creado sin fricción en `centralus` |
| Microsoft.Network (VNet/NSG/Subnets) | Disponible | Creado sin fricción en `centralus` |

## Document Intelligence (reconocimiento documental)

| Ítem | Valor | Verificación |
|------|-------|--------------|
| Disponible en `centralus` | **Sí** | `az cognitiveservices account list-skus --kind FormRecognizer --location centralus` devuelve los SKU `F0` (Free) y `S0` (Standard) |
| Nivel / SKU | `F0` (gratuito, 1 por suscripción/región) y `S0` (estándar, pago por uso) | Ambos listados como disponibles; no hay ninguna cuenta `Cognitive Services` creada aún en la suscripción, por lo que el cupo `F0` está libre |

Este servicio es relevante para semana 2/3 (procesamiento de documentos de verificación de identidad).

## Servicios con cuota cero

| Servicio | Región | Impacto en sem. 2/3 |
|----------|--------|---------------------|
| App Service Basic Linux (B1) | `eastus`, `eastus2`, `westus2` | Ninguno: la región elegida (`centralus`) sí tiene cuota. Documentado para no repetir el intento en esas regiones |
| Microsoft.Compute (VMs IaaS) | Toda la suscripción (provider no registrado) | Ninguno esperado: el diseño no contempla VMs IaaS. Si semana 2/3 requiriera una VM (poco probable dado el enfoque PaaS), habría que registrar el provider y solicitar cuota antes de comprometer esa decisión |

## Conclusión

Ningún servicio requerido por el diseño actual (App Service, Storage, VNet, Document Intelligence) tiene cuota cero en `centralus`. La única cuota-cero real encontrada (App Service B1 fuera de `centralus`) ya está resuelta por la selección de región.
