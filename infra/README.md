# Infraestructura Centinela (semana 1)

## Scripts

| Script | Uso |
|--------|-----|
| `variables.ps1` | Única fuente de nombres, región y tamaños |
| `deploy.ps1` | Aprovisiona RG + Bicep sobre suscripción vacía |
| `shutdown.ps1` | Apagado diario (stop App Service) — no borra el RG |
| `destroy.ps1` | Elimina el grupo de recursos (validación de cierre) |

## Requisitos

- Azure CLI autenticado (`az login`)
- Suscripción con cuota para App Service B1 + Storage
- PowerShell 7+ recomendado

## Despliegue

```powershell
cd infra
.\deploy.ps1
```

## Idempotencia

- `az group create` y `az deployment group create` son re-ejecutables.
- Nombres globalmente únicos (storage, webapp): si colisionan, cambiar solo en `variables.ps1` / `main.bicepparam`.
- Role assignments usan `guid(...)` estable → re-deploy no duplica.

## Módulos Bicep

- `network` — VNet, subnets (app/data/pep), NSG deny-by-default
- `storage` — Blob privado + Queue + lifecycle + firewall por subnet
- `appservice` — Plan mínimo con VNet integration + Managed Identity
- `identity` — RBAC data-plane para el rol Servicio
