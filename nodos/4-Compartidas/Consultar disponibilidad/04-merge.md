# Nodo 04: Merge

- **ID en n8n**: `4d348453-4ffe-45f2-ae4a-0ac42db1da34`
- **Workflow / archivo**: "Consultar disponibilidad" (`O0HPAy2gzbT3uveh`).
- **Tipo**: `n8n-nodes-base.merge`, v3.2.
- **Nombre visible**: Merge
- **Grupo funcional**: 4-Compartidas — Consultar disponibilidad.
- **Estado**: Productivo.
- **Descripción**: Sincroniza ocupados y duración antes de consultar el horario de atención.
- **Rol en el sistema**: El Code sigue leyendo por nombre las fuentes originales. Horario de atención ejecuta una vez.
- **Credenciales**: N/A.
- **Entradas**: `Turnos ocupados del día` (main, output 0 → input 0); `Duración del tratamiento` (main, output 0 → input 1) Los campos leídos figuran completos en los parámetros.

- **Parámetros técnicos** (publicado; solo datos de instalación sustituidos por marcadores):

```json
{
  "mode": "combine",
  "combineBy": "combineByPosition",
  "options": {
    "includeUnpaired": true
  }
}
```

- **Expresiones clave**: las expresiones literales están en los bloques anteriores; `$json` lee la entrada actual y `$('Nombre')` recupera la salida de ese nodo.
- **Comportamiento**: Sincroniza ocupados y duración antes de consultar el horario de atención.
- **Salidas**: Combina por posición con includeUnpaired=true y envía los ítems a Horario de atención.

- **Conexiones** (una fila por conexión; incluye entradas y salidas):

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `Turnos ocupados del día` | main / 0 | `Merge` / 0 |
| `Duración del tratamiento` | main / 0 | `Merge` / 1 |
| `Merge` | main / 0 | `Horario de atención` / 0 |

- **Manejo de errores (configuración)**: `onError=stopWorkflow (por defecto)`; `retryOnFail=false`; `alwaysOutputData=false`.
- **Notas / gotchas**: El Code sigue leyendo por nombre las fuentes originales. Horario de atención ejecuta una vez.
- **Versión consultada**: `updatedAt=2026-10-18T19:19:52.205Z`; `activeVersionId=c4c5bba8-3cf2-43f2-b03b-157aedf7588d`; publicado idéntico al borrador. Leído con n8n-nativo el 2026-10-20. `updatedAt` es la fecha de guardado reportada por n8n, no una fecha de publicación separada.

- **Historial de cambios**:
  - 2026-10-20: documentación del publicado de horario por dentista; Sincroniza ocupados y duración antes de consultar el horario de atención.

### Historial anterior
- 2026-08-07: Documentación inicial en
    `Archivo/Consultar disponibilidad/nodes/04-merge.md`.
  - 2026-09-24: nota escrita en `nodos/4-Compartidas/Consultar disponibilidad/`
    (estructura nueva del L4), sin cambios de comportamiento respecto al
    borrador archivado. Verificada contra n8n (updatedAt
    2026-08-23T17:02:46.951Z).
