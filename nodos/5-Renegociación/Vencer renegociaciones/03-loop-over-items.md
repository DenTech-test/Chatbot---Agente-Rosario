# Nodo 03: Loop Over Items

- **ID en n8n**: `a7e33e2b-cb96-4fbe-8a03-72fab3083c20`
- **Workflow / archivo**: "Vencer renegociaciones" (`Lrwhqj6rgUkI7zDc`).
- **Tipo**: Split In Batches (`n8n-nodes-base.splitInBatches`, v3)
- **Nombre visible**: Loop Over Items
- **Grupo funcional**: Barrido de mantenimiento (`renegociacion-vencida.md`, Parte A)
- **Estado**: Productivo.

- **Descripción**:
  Procesa las renegociaciones vencidas de a una (batch size por defecto, 1) — cada una implica escrituras en la base, una llamada a un sub-workflow y una llamada a la API de Chatwoot, así que serializar es más seguro y no hay apuro real.

- **Rol en el sistema**:
  Mismo patrón que `Loop Over Items` en "Detectar turnos afectados" (nota 03) y en "Renegociación de turno" (nota 14).

- **Credenciales**: N/A.

- **Entradas**: filas de `Renegociaciones a vencer` (0 o más).

- **Parámetros técnicos**: `options: {}` (batch size por defecto, 1 ítem por vuelta).

- **Expresiones clave**: N/A.

- **Comportamiento**: Output 0 (done) sin conexión — el workflow termina ahí si no queda nada por procesar. Output 1 (loop) entrega la renegociación actual a `Marcar renegociación vencida`, y recibe la vuelta desde `Guardar aviso en el historial` o `Avisar gap por telegram` (las dos ramas terminales del procesamiento de cada fila).

- **Salidas**: ítem actual del lote, o nada si ya se procesaron todos.

- **Conexiones**:
  - Nodo(s) anterior(es): `Renegociaciones a vencer`; también recibe la vuelta desde `Guardar aviso en el historial` y desde `Avisar gap por telegram`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (done) | no quedan más renegociaciones vencidas por procesar | (ninguno, fin del workflow) |
    | Output 1 (loop) | queda al menos una | `Marcar renegociación vencida` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: N/A.

- **Historial de cambios**:
  - 2026-09-08 (`renegociacion-vencida.md`, Parte A): nodo creado.
  - 2026-09-24: primera documentación (L7).
