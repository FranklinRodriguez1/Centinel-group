# 04 — Convención de nombres

## Patrón

```text
{resourceType}-{project}-{environment}[-suffix]
```

Storage (único global, sin guiones):

```text
st{project}{environment}{nnn}   → stcentineladev001
```

## Ejemplos

| Recurso | Nombre |
|---------|--------|
| Resource group | `rg-centinela-dev` |
| VNet | `vnet-centinela-dev` |
| Subnet app | `snet-app` |
| App Service plan | `asp-centinela-dev` |
| Web app | `app-centinela-dev` |
| Storage | `stcentineladev001` |
| Contenedor | `identity-documents` |
| Cola | `ingest` |

## Unicidad global

Si `st*` o `app-*` están tomados, incrementar sufijo numérico **solo** en `variables.ps1` / `main.bicepparam`.
