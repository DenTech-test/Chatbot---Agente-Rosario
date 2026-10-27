# Nodo 23: Guardar aviso en historial (agendar dentista)

- **ID en n8n**: `4d337268-43d4-4adb-ad7a-a19a63311fae`

- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).

- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.7)

- **Nombre visible**: Guardar aviso en historial (agendar dentista)

- **Grupo funcional**: Aviso al paciente — registro en historial

- **Estado**: Productivo.

- **Descripción**:

  Guarda el mensaje de aviso en `mensajes_historial`, como si lo hubiera
  dicho el asistente.

- **Rol en el sistema**:

  Sin este registro, el "Cerebro del agente" no tendría en su memoria/contexto
  que el paciente ya fue avisado si responde algo relacionado — mismo patrón
  que usa "Vencer renegociaciones" al avisar cancelaciones.

- **Credenciales**:

  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**:

  - Ítem de `Avisar al paciente (agendar dentista)` → `Guardar aviso en historial (agendar dentista)` (`main`, output 0 → input 0).

- **Parámetros técnicos**:

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$('Preparar mensaje de agendado').item.json.conversationId, $('Traer datos de contacto').item.json.telefono_paciente, $('Preparar mensaje de agendado').item.json.mensajeAgendado] }}"
  }
}
```

`query` completa:

```sql
INSERT INTO mensajes_historial (conversation_id, telefono, rol, contenido)
VALUES ($1, $2, 'assistant', $3)
```

- **Expresiones clave**:

```text
={{ [$('Preparar mensaje de agendado').item.json.conversationId, $('Traer datos de contacto').item.json.telefono_paciente, $('Preparar mensaje de agendado').item.json.mensajeAgendado] }}
```

- **Comportamiento**:

  - Inserta en `mensajes_historial` el aviso con `rol = 'assistant'`, usando conversación, teléfono y mensaje de los nodos nombrados en `queryReplacement`. Después pasa al nodo de respuesta final.

- **Salidas**:

  - Resultado del INSERT. `alwaysOutputData: true` mantiene una salida aun si no hay filas; con error continúa por la salida regular. No es el objeto final que recibe el agente.
  - Sigue por `Guardar aviso en historial (agendar dentista)` → `Responder éxito` (`main`, output 0 → input 0).

- **Conexiones**:

  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Avisar al paciente (agendar dentista)` | `main` / 0 | `Guardar aviso en historial (agendar dentista)` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Guardar aviso en historial (agendar dentista)` | `main` / 0 | `Responder éxito` / 0 |

- **Manejo de errores (configuración)**:

  - `onError`: `continueRegularOutput`.
  - `retryOnFail`: `true`; `maxTries: 3`, `waitBetweenTries: 3000` ms.
  - `alwaysOutputData`: `true`; mantiene la salida con 0 filas.

- **Notas / gotchas**:

  - La consulta no tiene `RETURNING`; `alwaysOutputData: true` mantiene el recorrido hasta `Responder…`. El historial puede fallar sin cambiar el resultado de una acción ya aplicada.

- **Historial de cambios**:

  - 2026-09-12: nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-03 (fecha-en-avisos): `onError: continueRegularOutput`, para que una falla del guardado no tire el sub-workflow. Verificado contra n8n (updatedAt 2026-10-03T02:28:37.899Z).
  - 2026-10-06 (tanda 1): Cadena de aviso completa con `onError: continueRegularOutput` (nodos 18-23). Verificado contra la versión publicada
    `1238d9a0-c31f-4b7b-9ffe-777920fb7426` (updatedAt 2026-10-06T22:18:23.817Z).
  - 2026-10-25: documentado W2 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:01:29.582Z`.
