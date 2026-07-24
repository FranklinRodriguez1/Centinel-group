# 14 — Garantías de entrega (cola)

Cola: Azure Storage Queue `ingest`.

## Escenarios

### 1. Consumidor lee y falla antes de confirmar

El mensaje vuelve a ser visible tras el visibility timeout → **at-least-once**.

### 2. Fallos reiterados

Tras `dequeueCount` alto → mover a poison queue / DLQ (política a fijar; p.ej. umbral 5). Justificar en implementación del consumidor (sem. 2).

### 3. Cola crece más rápido de lo que se vacía

Backpressure: la API sigue persistiendo; la cola absorbe ráfagas. Mitigar con escala del consumidor / alertas de profundidad (sem. 3).

## Validación sem. 1

Escritura y lectura validadas (script/manual + evidencia en `evidence/queue/`).
