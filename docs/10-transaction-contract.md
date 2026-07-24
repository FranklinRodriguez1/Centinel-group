# 10 — Contrato de la transacción

## Campos

| Campo | Tipo | Obligatorio | Propósito |
|-------|------|-------------|-----------|
| `id` | string | sí | Identidad única / idempotencia |
| `accountId` | string | sí | Cuenta origen (velocidad, monto atípico) |
| `amountMinor` | integer | sí | Monto en unidades menores |
| `currency` | string(3) | sí | ISO 4217 |
| `occurredAt` | string ISO-8601 | sí | Instantánea (velocidad, geo) |
| `location.latitude` | number | sí | Geo-imposible |
| `location.longitude` | number | sí | Geo-imposible |
| `merchantId` | string | sí | Comercio de riesgo |
| `merchantCategory` | string | no | Categoría |

Política campos extra: **rechazo** (schema Zod `.strict()`).

## Decisiones

### Marca de tiempo

- Zona: UTC (`offset: true` en schema).
- Origen: valor del cliente **validado** (no futuro). Riesgo de manipulación de velocidad documentado; mitigación sem. 2: `receivedAt` server-side para reglas sensibles.

### Monto

- `amountMinor` entero (centavos). **No** float por errores de redondeo en dinero.

### Ubicación

- Lat/lon WGS84 para haversine en regla geo-imposible.

### Identificador

- Origen: cliente (permite idempotencia end-to-end).
- Duplicados: estrategia en `15-idempotency.md` (implementación opcional sem. 1).
