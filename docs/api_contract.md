# API contract (resumen)

Ver también `10-transaction-contract.md` y OpenAPI implícito en Zod schemas.

## POST /api/transactions

```json
{
  "id": "tx-001",
  "accountId": "acc-42",
  "amountMinor": 1599,
  "currency": "USD",
  "occurredAt": "2026-07-24T12:00:00.000Z",
  "location": { "latitude": 4.711, "longitude": -74.072 },
  "merchantId": "m-9",
  "merchantCategory": "electronics"
}
```

Respuesta `202`:

```json
{
  "id": "tx-001",
  "status": "accepted",
  "receivedAt": "2026-07-24T12:00:01.000Z"
}
```

## POST /api/documents

`multipart/form-data`: `caseId`, `file`.
