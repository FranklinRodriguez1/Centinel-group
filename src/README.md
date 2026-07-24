# Aplicación Centinela (Next.js)

## Capas (`src/`)

| Carpeta | Responsabilidad |
|---------|-----------------|
| `domain` | Contrato y validación pura |
| `application` | Casos de uso (`ingest-transaction`, `upload-document`) |
| `infrastructure` | Azure (MI, Blob, Queue) y config |
| `presentation` | Schemas Zod + mapeo HTTP |
| `app/api` | Route Handlers delgados |

Punto de inserción semana 2: `EventPublisherPort` en `application/ingest-transaction.ts`.
