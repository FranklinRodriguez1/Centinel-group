# Arquitectura Centinela (semana 1)

```text
Cliente
  │  HTTPS
  ▼
App Service (Next.js) ──VNet integration──► snet-app
  │                           │
  │ validate + persist        │ service endpoint
  ▼                           ▼
Store crudo (sem.1)      Storage (Blob + Queue)
                         network ACL: Deny + allow snet-app
```

Semana 2: publisher de eventos tras persistir; motor de scoring asíncrono; DBs en `snet-data`.
