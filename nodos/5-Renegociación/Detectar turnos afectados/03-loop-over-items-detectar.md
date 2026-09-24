# Nodo 03: Loop Over Items

- **ID en n8n**: `afe82c92-13da-403e-84d3-f1352373f439`
- **Workflow / archivo**: "Detectar turnos afectados" (`QQNHlE4sFH5Lt74l`).
- **Tipo**: Split In Batches (`n8n-nodes-base.splitInBatches`, v3)
- **Nombre visible**: Loop Over Items
- **Grupo funcional**: Loop de procesamiento por turno afectado (Fase 3)
- **Estado**: Productivo, probado en producción el 2026-08-11.

- **Descripción**:
  Procesa los turnos afectados de a uno (batch size 1, valor por defecto), en vez de en paralelo — decisión 7 del plan.

- **Rol en el sistema**:
  Evita ráfagas paralelas de llamadas a la API de Chatwoot y al `AI Agent` de "Renegociación de turno" cuando un bloqueo pisa varios turnos — no hay apuro real en avisar a todos en el mismo segundo, y procesar de a uno evita carreras raras si dos turnos afectados fueran del mismo paciente.

- **Credenciales**: N/A.

- **Entradas**: filas de `Turnos afectados` (0 o más).

- **Parámetros técnicos**: `options: {}` (batch size por defecto, 1 item por vuelta).

- **Expresiones clave**: N/A.

- **Comportamiento**: Output 0 (done, cuando se terminan los items) no tiene conexión — el workflow simplemente termina ahí si no queda nada por procesar. Output 1 (loop) entrega el turno actual a `Insertar renegociaciones`, y recibe de vuelta la conexión desde `Call 'Renegociación de turno'` para pasar al siguiente turno del lote.

- **Salidas**: ítem actual del lote, o nada si ya se procesaron todos.

- **Conexiones**:
  - Nodo(s) anterior(es): `Turnos afectados`; también recibe la vuelta desde `Call 'Renegociación de turno'`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (done) | no quedan más turnos afectados por procesar | (ninguno, fin del workflow) |
    | Output 1 (loop) | queda al menos un turno afectado | `Insertar renegociaciones` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Mismo patrón exacto que el `Loop Over Items` del tramo final de "Cerebro del agente" y de "Renegociación de turno" (nota 14) — batch size 1, vuelta explícita al mismo nodo para consumir el siguiente item.

- **Historial de cambios**:
  - 2026-08-11: nodo creado (paso 3 del plan). Bug encontrado y corregido en la misma sesión: la conexión de vuelta desde `Call 'Renegociación de turno'` faltaba, el loop no avanzaba al siguiente turno afectado.
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-08T13:19:57.372Z); renumerada de 04 a 03, sin cambios de contenido.
