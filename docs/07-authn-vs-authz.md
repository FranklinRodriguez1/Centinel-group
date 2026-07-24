# 07 — Autenticación vs autorización (Centinela)

## Autenticación

**Dónde:** Azure AD emite identidad para la Managed Identity del App Service.

**Ejemplo:** La API llama a Blob Storage; `DefaultAzureCredential` obtiene un token AAD. Eso demuestra *quién* es el llamador (la identidad del web app).

## Autorización

**Dónde:** Azure RBAC en el scope de la cuenta de almacenamiento (role assignment en Bicep `identity.bicep`).

**Ejemplo:** El token es válido (autenticado) pero sin `Storage Blob Data Contributor` la subida falla 403 — la autorización niega la acción.
