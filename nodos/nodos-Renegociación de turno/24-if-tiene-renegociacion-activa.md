# Nodo 24: If: ¿tiene renegociación activa?

- **ID en n8n**: `1e6b6ec0-31e2-4f7e-a89a-edb0594f748b`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: If: ¿tiene renegociación activa?
- **Grupo funcional**: Enrutamiento cliente/renegociación (Fase 3)
- **Estado**: Productivo, probado en producción el 2026-08-11.

- **Descripción**:
  Decide si el mensaje del paciente va a "Renegociación de turno" (si tiene una negociación pendiente) o al flujo normal de pacientes (`Edit Fields` → `AI Agent`).

- **Rol en el sistema**:
  Bifurcación completa de qué agente responde — mismo patrón que `If: ¿es dentista?`, aplicado un nivel más adentro (dentro de la rama paciente).

- **Credenciales**: N/A.

- **Entradas**: `{ id, turno_id, dentista_id, tratamiento_id }` o ítem vacío, de `Buscar renegociación activa`.

- **Parámetros técnicos**:
  - Condición: `{{ $json.id !== undefined }}` `is true` (tipo boolean, `caseSensitive: true`, `typeValidation: strict`).

- **Expresiones clave**:
  - `$json.id !== undefined` → mismo patrón de condición que `Cliente existe` (chequea si la query anterior devolvió fila real o quedó vacía por `alwaysOutputData`).

- **Comportamiento**: `true` si `Buscar renegociación activa` encontró una fila `pendiente`.

- **Salidas**: mismo ítem, sin transformar.

- **Conexiones**:
  - Nodo(s) anterior(es): `Buscar renegociación activa`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | true | `$json.id !== undefined` | `Call 'Renegociación de turno'` (Cerebro) |
    | false | sin renegociación pendiente | `Edit Fields` (flujo normal de pacientes, sin cambios) |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: N/A.

- **Historial de cambios**:
  - 2026-08-11: nodo creado (paso 5 del plan), `n8n_validate_workflow`: 0 errores.
