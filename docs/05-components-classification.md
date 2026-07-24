# 05 — Clasificación de componentes

| Componente | Modelo de servicio | Responsabilidad célula | Responsabilidad proveedor |
|------------|--------------------|------------------------|---------------------------|
| Next.js API (App Service) | PaaS | Código, config, validación | Runtime, patching OS, escala |
| VNet / NSG | IaaS networking (PaaS-adjacent) | Topología, reglas | Fabric de red |
| Storage Blob | PaaS | Contenedores, lifecycle, ACL | Durabilidad, API |
| Storage Queue | PaaS | Cola, política poison | Entrega at-least-once |
| Managed Identity | PaaS identity | Asignación de roles | Emisión de tokens |
| (Sem. 2) DB relacional/doc | PaaS | Esquema, queries | HA, backups según SKU |

Recorrido transacción semana 1: Cliente → App Service → validación → persistencia cruda → ACK.
