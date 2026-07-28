# Prueba de escritura/lectura — cola `ingest`

**Fecha:** 2026-07-28
**Storage:** `stcentineladev001`
**Cola:** `ingest`
**Método:** `az storage message put/get/delete --auth-mode login` (identidad de usuario con rol `Storage Queue Data Contributor` asignado temporalmente para la prueba; retirado al finalizar)

## Escritura

```
az storage message put --account-name stcentineladev001 --queue-name ingest \
  --content "smoke-test-write-2" --auth-mode login
```

```json
{
  "content": "smoke-test-write-2",
  "id": "a6877b72-0c95-44e3-9a1e-c28e4097a152",
  "insertionTime": "2026-07-28T14:11:32+00:00",
  "expirationTime": "2026-08-04T14:11:32+00:00"
}
```

## Lectura

```
az storage message get --account-name stcentineladev001 --queue-name ingest --auth-mode login
```

```json
[
  {
    "content": "smoke-test-write-2",
    "dequeueCount": 1,
    "id": "a6877b72-0c95-44e3-9a1e-c28e4097a152"
  }
]
```

## Limpieza

Mensaje eliminado tras la prueba (`az storage message delete`). Rol temporal y regla de firewall de IP usados solo para esta validación fueron retirados; el storage quedó de nuevo con `defaultAction: Deny` y solo la subred `snet-app` permitida.

**Conclusión:** la cola acepta escritura y lectura correctamente vía Azure AD (sin claves). Cumple entregable #21.
