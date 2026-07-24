# 13 — Almacenamiento de objetos

## Contenedor

- Nombre: `identity-documents`
- Acceso público: **None**
- Analistas: acceso temporal delegado (SAS de delegación de usuario / MI) — sem. 2 UI

## Redundancia

**Standard_LRS** — mínimo coste; evidencia en una región. Justificación: presupuesto free tier; RPO multi-región fuera de alcance sem. 1.

## Lifecycle

- Prefijo `cases/`: cool tras 30 días.
- Eliminación: no automática hasta definir retención financiera.

## Convención de nombres

```text
cases/{caseId}/{uuid}.{ext}
```

`ext` derivado del MIME detectado. El nombre de archivo del usuario **no** se usa.
