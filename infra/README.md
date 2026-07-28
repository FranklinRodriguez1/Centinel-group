# Infraestructura Centinela (semana 1) — Azure CLI

Toda la infra se aprovisiona con **Azure CLI** desde scripts PowerShell versionados.

## Scripts

| Script | Uso |
|--------|-----|
| `variables.ps1` | Única fuente de nombres, región y tamaños |
| `deploy.ps1` | Aprovisiona todo sobre suscripción vacía |
| `publish-app.ps1` | Empaqueta `src/` (Next.js) y lo publica al Web App (build remoto Oryx) |
| `shutdown.ps1` | Apagado diario (`az webapp stop`) — no borra el RG |
| `destroy.ps1` | Elimina el grupo de recursos (cierre §4) |
| `storage-lifecycle.json` | Política de ciclo de vida del blob |
| `scripts/test-isolation.ps1` | Prueba: Storage no alcanzable desde Internet |
| `scripts/test-negative-access.ps1` | Checklist pruebas RBAC negativas |

> La carpeta `bicep/` es referencia opcional; el camino oficial de la semana 1 es `deploy.ps1`.

## Requisitos

```powershell
az --version
az login
az account show   # suscripción correcta (día 1 del proyecto)
```

- Cuota para App Service **B1** Linux + Storage
- PowerShell 7+ recomendado
- Rol suficiente en la suscripción (Contributor + role assignments)

## Despliegue

1. Edita **solo** `variables.ps1` si un nombre global está tomado (`StorageAccount`, `WebAppName`).
2. Ejecuta:

```powershell
cd infra
.\deploy.ps1
```

3. Al finalizar, el script imprime RG, VNet, Storage, URL del Web App y siguientes pasos.

## Publicar el código de la app

`deploy.ps1` solo crea la infraestructura (Web App vacío). Para publicar el código Next.js:

```powershell
cd infra
.\publish-app.ps1
```

Este script empaqueta `src/` (excluyendo `node_modules`, `.next`, `.git`, etc.), lo sube por
zip deploy y Azure (Oryx) ejecuta `npm install` + `npm run build` dentro de su propio
contenedor Linux. **No** construir el paquete localmente en Windows y subirlo ya compilado:
Next.js no soporta builds cruzados (rutas absolutas y binarios nativos quedan atados al SO
de origen). El primer build remoto en el plan B1 puede tardar varios minutos.

## Qué crea

1. Resource group  
2. NSG app + data (deny by default; reglas justificadas)  
3. VNet + subnets `snet-app` (/26, service endpoint Storage + delegación App Service), `snet-data`, `snet-pep`  
4. Storage LRS, blob privado, cola `ingest`, lifecycle, firewall Deny + subnet app  
5. App Service Plan B1 + Web App Node + HTTPS + Managed Identity + App Settings  
6. VNet integration  
7. RBAC: Blob Data Contributor + Queue Data Contributor (operaciones de sistema documentadas)

## Idempotencia

| Comando / recurso | Re-ejecución |
|-------------------|--------------|
| `az group create` | Segura |
| NSG / VNet create | Segura |
| Subnet create | Si existe → `update` |
| Storage create | Si existe → `update` de flags |
| network-rule / role assignment | Si existe → aviso, no falla el script |
| Nombres globales storage/webapp | Si están tomados en otra suscripción → cambiar en `variables.ps1` |
| container/queue con firewall activo | IP efímera del operador, luego se retira |

## Apagado diario

```powershell
.\shutdown.ps1
```

## Destruir (solo validación de cierre)

```powershell
.\destroy.ps1
```
