# 08 — Red privada

## Topología

| Subnet | CIDR | Componentes |
|--------|------|-------------|
| `snet-app` | `10.10.1.0/26` | App Service (VNet integration). Mínimo típico `/26` para integración. |
| `snet-data` | `10.10.2.0/24` | Reservada sem. 2 (SQL/Cosmos) |
| `snet-pep` | `10.10.3.0/24` | Reservada private endpoints sem. 2/3 |

VNet: `10.10.0.0/16`.

## Reglas de tráfico (NSG)

| Nombre | Dirección | Origen | Destino | Puerto | Justificación |
|--------|-----------|--------|---------|--------|---------------|
| allow-https-outbound-azure | Out | VNet | Storage | 443 | Persistencia blob/queue |
| deny-all-outbound | Out | * | * | * | Default deny |
| allow-from-app-subnet | In | `10.10.1.0/26` | `10.10.2.0/24` | 443 | Solo app → datos |
| deny-all-inbound | In | * | * | * | Default deny |

> No hay reglas Allow desde `Internet` / `Any` hacia la capa de datos.

## Storage firewall (sin costo adicional)

`networkAcls.defaultAction = Deny` + `virtualNetworkRules` a `snet-app` (service endpoint).

**Vs Private Endpoint (de pago):** PE da IP privada y DNS privado; el firewall+service endpoint restringe orígenes públicos permitidos a subnets autorizadas sin coste de PE.
