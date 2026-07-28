# Prueba de aislamiento — Storage no alcanzable desde Internet

**Fecha:** 2026-07-27  
**Storage:** `stcentineladev001`  
**Contenedor:** `identity-documents`  
**Región:** centralus  

## Comando

```text
GET https://stcentineladev001.blob.core.windows.net/identity-documents?restype=container&comp=list
(sin credenciales, desde Internet)
```

## Resultado

```text
OK: acceso bloqueado / denegado
Error en el servidor remoto: (403) Prohibido.
```

**Conclusión:** la capa de datos no es alcanzable públicamente sin autenticación. Cumple el criterio de aislamiento (entregable #14).
