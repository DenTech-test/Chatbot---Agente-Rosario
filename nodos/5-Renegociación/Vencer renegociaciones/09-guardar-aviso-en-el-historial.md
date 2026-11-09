# Nodo 09: Guardar aviso en el historial

- **ID en n8n**: `7d3a4c0c-cb63-49bd-8259-38d44e36b221`
- **Workflow / archivo**: "Vencer renegociaciones" (`Lrwhqj6rgUkI7zDc`).
- **Tipo**: `n8n-nodes-base.postgres`, v2.7.
- **Nombre visible**: Guardar aviso en el historial
- **Grupo funcional**: 5-Renegociación — Vencer renegociaciones.
- **Estado**: Productivo.

- **Descripción**: Guarda el mismo mensaje enviado, con rol assistant, y vuelve al loop incluso si falla el registro.

- **Rol en el sistema**: Decisión 2: marcar primero conserva la guarda contra una renegociación ya resuelta. Si falla la cancelación, volver a pendiente permite reintentar en la próxima corrida; cada rama vuelve al loop para no abandonar los ítems siguientes. La fecha del aviso se forma antes del envío (tema 40).

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`, tipo `postgres`).

- **Entradas**: ítems desde los orígenes listados en Conexiones. Los nombres, tipos y expresiones del contrato están completos en Parámetros técnicos; las expresiones con `$('…')` leen el nodo indicado y no el resultado del anterior.

**Fuente**: `n8n-nativo.get_workflow_details`, versión publicada `3b76ac1f-7786-4d0b-b957-fcf8577ad75c`; `updatedAt: 2026-11-09T17:36:08.407Z`; leído el 2026-11-09. Publicado = borrador.

- **Parámetros técnicos**:

- Reintento: 3 intentos, 3000 ms entre intentos.

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$('Renegociaciones a vencer').item.json.conversation_id, $('Renegociaciones a vencer').item.json.paciente_telefono, $('Mensaje por idioma').item.json.mensajeCierre] }}"
  }
}
```

**`query` literal:**

```sql
INSERT INTO mensajes_historial (conversation_id, telefono, rol, contenido)
VALUES ($1, $2, 'assistant', $3)
```

- **Expresiones clave**:

**`options.queryReplacement`**:

```text
={{ [$('Renegociaciones a vencer').item.json.conversation_id, $('Renegociaciones a vencer').item.json.paciente_telefono, $('Mensaje por idioma').item.json.mensajeCierre] }}
```

- **Comportamiento**: Guarda el mismo mensaje enviado, con rol assistant, y vuelve al loop incluso si falla el registro.

- **Salidas**: Filas devueltas por la consulta o resultado de escritura. Sin `alwaysOutputData`: si devuelve 0 ítems, el recorrido se corta en este nodo y los sucesores no corren. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Avisar al paciente` | `main` / 0 | `Guardar aviso en el historial` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Guardar aviso en el historial` | `main` / 0 | `Loop Over Items` / 0 |

- **Manejo de errores (configuración)**:
  - {"onError": "continueRegularOutput"}
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - La guarda no elimina la carrera con un reagendo ya en curso; el plan acepta ese riesgo (un candado en la base queda fuera de alcance).

- **Historial de cambios**:

- 2026-11-09: Soporte de idioma pt-BR con respaldo en español; parámetros contrastados con la versión publicada.
  - 2026-09-08 (`renegociacion-vencida.md`, Parte A): nodo creado.
  - 2026-09-24: primera documentación (L7).
  - 2026-10-12: tanda-renegociacion; Guarda el mismo mensaje enviado, con rol assistant, y vuelve al loop incluso si falla el registro. Decisión 2: marcar primero conserva la guarda contra una renegociación ya resuelta. Si falla la cancelación, volver a pendiente permite reintentar en la próxima corrida; cada rama vuelve al loop para no abandonar los ítems siguientes. La fecha del aviso se forma antes del envío (tema 40). Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:38.564Z`.
