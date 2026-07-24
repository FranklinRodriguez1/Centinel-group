# 15 — Estrategia de idempotencia

## Punto seguro de ACK

Confirmar al cliente **solo después** de persistir la transacción cruda con éxito.

Orden: validar → persistir → (publish sem. 2) → ACK `202`.

Si el cliente reintenta tras timeout:

- Mismo `id` ya persistido → responder ACK idempotente (200/202) **sin** duplicar efectos (implementación opcional sem. 1; obligatoria documentada).

## Comportamiento ante duplicados

| Caso | Comportamiento |
|------|----------------|
| Mismo `id`, mismo payload | ACK sin re-escritura destructiva |
| Mismo `id`, payload distinto | 409 Conflict (recomendado) |

Persistencia en memoria local no garantiza idempotencia entre instancias; en Azure usar store con clave = `id`.
