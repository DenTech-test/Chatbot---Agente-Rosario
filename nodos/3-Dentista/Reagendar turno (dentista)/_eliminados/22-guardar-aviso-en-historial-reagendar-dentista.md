# Nodo 22: Guardar aviso en historial (reagendar dentista)

- **ID en n8n**: `1fe744bf-7e74-4da6-afe8-72d0eb2b1b45`

- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).

- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.7)

- **Nombre visible**: Guardar aviso en historial (reagendar dentista)

- **Grupo funcional**: Aviso al paciente — registro en historial

- **Estado**: Productivo.

- **Descripción**:

  Guarda el mensaje de aviso de reagendado en `mensajes_historial`, con
  `rol = 'assistant'`.

- **Rol en el sistema**:

  Sin este registro, el "Cerebro del agente" no tendría en su contexto que
  el paciente ya fue avisado si responde algo relacionado.

- **Credenciales**:

  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**:

  - Ítem de `Avisar al paciente (reagendar dentista)` → `Guardar aviso en historial (reagendar dentista)` (`main`, output 0 → input 0).

- **Parámetros técnicos**:

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$('Preparar mensaje de reagendado').item.json.conversationId, $('Traer turno').item.json.telefono_paciente, $('Preparar mensaje de reagendado').item.json.mensajeReagendado] }}"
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
={{ [$('Preparar mensaje de reagendado').item.json.conversationId, $('Traer turno').item.json.telefono_paciente, $('Preparar mensaje de reagendado').item.json.mensajeReagendado] }}
```

- **Comportamiento**:

  - Inserta en `mensajes_historial` el aviso con `rol = 'assistant'`, usando conversación, teléfono y mensaje de los nodos nombrados en `queryReplacement`. Después pasa al nodo de respuesta final.

- **Salidas**:

  - Resultado del INSERT. `alwaysOutputData: true` mantiene una salida aun si no hay filas; con error continúa por la salida regular. No es el objeto final que recibe el agente.
  - Sigue por `Guardar aviso en historial (reagendar dentista)` → `Responder éxito` (`main`, output 0 → input 0).

- **Conexiones**:

  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Avisar al paciente (reagendar dentista)` | `main` / 0 | `Guardar aviso en historial (reagendar dentista)` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Guardar aviso en historial (reagendar dentista)` | `main` / 0 | `Responder éxito` / 0 |

- **Manejo de errores (configuración)**:

  - `onError`: `continueRegularOutput`.
  - `retryOnFail`: `true`; `maxTries: 3`, `waitBetweenTries: 3000` ms.
  - `alwaysOutputData`: `true`; mantiene la salida con 0 filas.

- **Notas / gotchas**:

  - La consulta no tiene `RETURNING`; `alwaysOutputData: true` mantiene el recorrido hasta `Responder…`. El historial puede fallar sin cambiar el resultado de una acción ya aplicada.

- **Historial de cambios**:

  - 2026-09-12/16 (aprox.): nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido.
  - 2026-10-03 (fecha-en-avisos): `onError: continueRegularOutput`. Verificado contra n8n (updatedAt 2026-10-03T02:28:55.144Z).
  - 2026-10-25: documentado W4 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:01:44.963Z`.
