# Nodo 18: ¿Turno encontrado?

- **ID en n8n**: `67be3d2f-36cc-400d-bf4e-6c61a8167dda`
- **Workflow / archivo**: "Sincronizar turno con Calendar" (`EiYAShjmkhLNSSpj`).
- **Tipo**: `n8n-nodes-base.if`, v2.3.
- **Nombre visible**: ¿Turno encontrado?
- **Grupo funcional**: Guarda de existencia del turno
- **Estado**: Productivo.

- **Descripción**: Comprueba que el SELECT devolvió un `id` antes de elegir una operación de Calendar.

- **Rol en el sistema**: Evita acceder a un turno inexistente y asegura una respuesta al llamador.

- **Credenciales**: N/A.

- **Entradas**: `{ id, estado, fecha, hora_inicio, hora_fin, google_event_id, tratamiento_id, cliente_id, google_calendar_id }` o `{}`.
  Viene de `Traer turno completo` (main, Output 0, entrada 0).

- **Parámetros técnicos**:

```json
{
  "conditions": {
    "options": {
      "caseSensitive": true,
      "typeValidation": "loose",
      "version": 3
    },
    "conditions": [
      {
        "id": "exists-id",
        "leftValue": "={{ $json.id }}",
        "rightValue": "",
        "operator": {
          "type": "number",
          "operation": "exists",
          "singleValue": true
        }
      }
    ],
    "combinator": "and"
  },
  "looseTypeValidation": true,
  "options": {}
}
```

- **Expresiones clave**:

```text
={{ $json.id }}
```

- **Comportamiento**: Si existe `id`, continúa con la decisión por estado. Si no existe, devuelve turno no encontrado sin llamar a Calendar.

- **Salidas**: El ítem de entrada, sin transformar.
  Va a `¿estado = 'cancelado'?` (Output 0); `Marcar turno no encontrado` (Output 1).

- **Conexiones**:
  - Nodo(s) anterior(es): `Traer turno completo` (main, Output 0, entrada 0).
  - Nodo(s) siguiente(s): `¿estado = 'cancelado'?` (Output 0, entrada 0); `Marcar turno no encontrado` (Output 1, entrada 0).

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (true) | el campo evaluado existe | `¿estado = 'cancelado'?` |
| Output 1 (false) | el campo evaluado no existe | `Marcar turno no encontrado` |

- **Manejo de errores (configuración)**: N/A (detiene el workflow si falla).
  Sin `onError`, `retryOnFail`, `alwaysOutputData` ni `executeOnce`.

- **Notas / gotchas**: `exists` comprueba presencia; no comprueba que el valor sea mayor que cero. `typeValidation: loose` y `looseTypeValidation: true` permiten IDs numéricos recibidos como texto.

- **Historial de cambios**:
  - 2026-10-06 (tanda 1): nodo nuevo. Documentado contra la versión publicada
    `34736c88-4847-4c4e-8d81-5c52860ab4d7` (updatedAt 2026-10-06T22:18:22.282Z).
