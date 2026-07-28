# Pruebas negativas de RBAC — intento 2026-07-28

## Qué se intentó

Crear 3 service principals de prueba (uno por rol: Analista, Auditor, Servicio) vía
`az ad sp create-for-rbac`, para autenticarse como cada uno y ejecutar la acción
prohibida correspondiente (ver tabla en `context.md` §2.6), capturando el error real
de autorización de Azure.

## Bloqueador encontrado

```
az ad sp create-for-rbac --name "sp-analista-centinela-test" --role "Reader" \
  --scopes /subscriptions/.../resourceGroups/centinela-rg-dev
```
→ `ERROR: Insufficient privileges to complete the operation.`

La cuenta operativa (`diosssdev@hotmail.com`, Owner a nivel de suscripción) **no tiene
permisos de Microsoft Entra ID** para registrar aplicaciones/service principals en este
tenant (`santamariajuan34gmail.onmicrosoft.com`). Esto es una restricción de **directorio**,
independiente del RBAC de Azure — un Owner de suscripción no necesariamente puede crear
identidades en el tenant si la política de "registro de aplicaciones" está restringida a
administradores.

## Cómo se resuelve

Cualquiera de estas opciones desbloquea la prueba:

1. Un **Global Administrator** / **Application Administrator** del tenant crea los 3
   service principals (o habilita "Users can register applications" en Entra ID →
   User settings), y comparte `appId`/`password`/`tenantId` de cada uno.
2. Se usan **cuentas reales** de Analista/Auditor (usuarios humanos, no service
   principals) si ya existen en el tenant, asignándoles los roles de
   `docs/06-roles-permissions.md` y ejecutando manualmente las 3 acciones prohibidas
   desde el portal o CLI logueado como cada usuario.

## Script listo para ejecutar

`infra/scripts/test-negative-access.ps1` ya implementa las 3 pruebas de forma
automática (login como cada identidad, intento de la acción prohibida, logout,
evidencia en Markdown) — solo falta pasarle las credenciales una vez resuelto el
bloqueador anterior.

## Estado

- [ ] Prueba 1: Analista modifica NSG → pendiente (bloqueado)
- [ ] Prueba 2: Auditor detiene el Web App → pendiente (bloqueado)
- [ ] Prueba 3: Servicio (MI) crea un resource group → pendiente (bloqueado)
