# 12 — Códigos de estado HTTP

| Escenario | Código |
|-----------|--------|
| Transacción aceptada | 202 |
| Payload inválido / contrato | 400 |
| Transacción no encontrada | 404 |
| Conflicto idempotencia (futuro) | 409 |
| Archivo demasiado grande | 413 |
| Tipo MIME no permitido / spoof | 415 |
| Error interno | 500 |
| Health OK | 200 |
| Documento cargado | 201 |

Mensajes de error: genéricos, sin stack traces ni detalles internos.
