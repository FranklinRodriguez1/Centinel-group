# Centinela

Ingesta de transacciones (semana 1): Azure + **Next.js**.

**Fuera de alcance esta semana:** scoring, reglas de fraude, casos, DBs relacionales/documentales.

## Estructura

```text
src/          App Router + domain / application / infrastructure / presentation
infra/        Bicep + deploy / shutdown / destroy
docs/         Entregables y evidencias
tests/        Unit / integration / e2e
```

## Requisitos

- Node.js 22+
- Azure CLI
- PowerShell 7+
- Suscripción Azure creada el día 1 del proyecto

## Arranque local

```powershell
copy .env.example .env.local
npm install
npm run dev
```

```powershell
curl http://localhost:3000/api/health
```

## Despliegue Azure

1. Ajustar nombres únicos en `infra/variables.ps1` y `infra/bicep/main.bicepparam`
2. `cd infra; .\deploy.ps1`
3. Publicar esta app al Web App
4. Validar con la secuencia §4 de `context.md`

## Apagado diario

```powershell
cd infra
.\shutdown.ps1
```

## Documentación

Índice de entregables: [`docs/README.md`](./docs/README.md).
