# Nodo 07: Guardar conversation_id en renegociación

- **ID en n8n**: `27ef6bc4-d11e-4d3f-837c-a0cfdda4de38`
- **Workflow / archivo**: "Detectar turnos afectados" (`QQNHlE4sFH5Lt74l`).
- **Tipo**: `n8n-nodes-base.postgres`, v2.7.
- **Nombre visible**: Guardar conversation_id en renegociación
- **Grupo funcional**: 5-Renegociación — Detectar turnos afectados.
- **Estado**: Productivo.

- **Descripción**: Guarda la conversación vigente en la renegociación y devuelve su id para continuar hacia la apertura.

- **Rol en el sistema**: Decisión 1: formar fecha y hora antes de invocar al agente evita texto literal sin evaluar y errores del modelo al calcular el día. El motivo se da como contexto interno, sin exponer detalles personales del dentista.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`, tipo `postgres`).

- **Entradas**: ítems desde los orígenes listados en Conexiones. Los nombres, tipos y expresiones del contrato están completos en Parámetros técnicos; las expresiones con `$('…')` leen el nodo indicado y no el resultado del anterior.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$('Buscar conversación vigente').item.json.payload.sort((a,b) => b.last_activity_at - a.last_activity_at)[0].id, $('Insertar renegociaciones').item.json.id] }}"
  }
}
```

`query` completo:

```sql
UPDATE renegociaciones_activas
SET conversation_id = $1
WHERE id = $2
RETURNING id
```

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
```text
={{ [$('Buscar conversación vigente').item.json.payload.sort((a,b) => b.last_activity_at - a.last_activity_at)[0].id, $('Insertar renegociaciones').item.json.id] }}
```

- **Comportamiento**: Guarda la conversación vigente en la renegociación y devuelve su id para continuar hacia la apertura.

- **Salidas**: Filas devueltas por la consulta o resultado de escritura. Sin `alwaysOutputData`: si devuelve 0 ítems, el recorrido se corta en este nodo y los sucesores no corren. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Buscar conversación vigente` | `main` / 0 | `Guardar conversation_id en renegociación` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Guardar conversation_id en renegociación` | `main` / 0 | `Call 'Renegociación de turno'` / 0 |

- **Manejo de errores (configuración)**:
  - {"onError": "continueRegularOutput"}
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - Mejora del borrador del 02/10 publicada con esta tanda: RETURNING id y continueRegularOutput. No tiene alwaysOutputData; sin ítems no se ejecuta el Call siguiente.

- **Historial de cambios**:
  - 2026-09-08 (`today's plan/plan maestro de mejora/renegociacion-vencida.md`, Parte A): nodo creado entre `Buscar conversación vigente` y `Call 'Renegociación de turno'` (antes conectados directo), con `RETURNING id` + `onError: continueRegularOutput`. `n8n_validate_workflow` confirmado limpio salvo el falso positivo de `typeVersion 2.7` (n8n 2.65.1 crea el nodo Postgres en v2.7, el catálogo del MCP solo llega a 2.6).
  - 2026-09-24: nota nueva — el nodo existía en n8n desde el 2026-09-08 pero nunca había tenido nota propia (no estaba entre las 26 notas originales de la Fase 3, movidas por el L0).
  - 2026-10-12: tanda-renegociacion; Guarda la conversación vigente en la renegociación y devuelve su id para continuar hacia la apertura. Decisión 1: formar fecha y hora antes de invocar al agente evita texto literal sin evaluar y errores del modelo al calcular el día. El motivo se da como contexto interno, sin exponer detalles personales del dentista. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:37.377Z`.
