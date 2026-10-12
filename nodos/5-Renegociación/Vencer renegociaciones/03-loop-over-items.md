# Nodo 03: Loop Over Items

- **ID en n8n**: `a7e33e2b-cb96-4fbe-8a03-72fab3083c20`
- **Workflow / archivo**: "Vencer renegociaciones" (`Lrwhqj6rgUkI7zDc`).
- **Tipo**: `n8n-nodes-base.splitInBatches`, v3.
- **Nombre visible**: Loop Over Items
- **Grupo funcional**: 5-Renegociación — Vencer renegociaciones.
- **Estado**: Productivo.

- **Descripción**: Procesa las renegociaciones una por una. Las ramas de guarda, cancelación, recuperación y aviso regresan al loop para continuar la tanda.

- **Rol en el sistema**: Decisión 2: marcar primero conserva la guarda contra una renegociación ya resuelta. Si falla la cancelación, volver a pendiente permite reintentar en la próxima corrida; cada rama vuelve al loop para no abandonar los ítems siguientes. La fecha del aviso se forma antes del envío (tema 40).

- **Credenciales**:
  - N/A.

- **Entradas**: ítems desde los orígenes listados en Conexiones. Los nombres, tipos y expresiones del contrato están completos en Parámetros técnicos; las expresiones con `$('…')` leen el nodo indicado y no el resultado del anterior.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "options": {}
}
```

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
  - N/A.

- **Comportamiento**: Procesa las renegociaciones una por una. Las ramas de guarda, cancelación, recuperación y aviso regresan al loop para continuar la tanda.

- **Salidas**: Output 0: done (sin destino). Output 1: loop, un ítem por vuelta (batchSize no configurado; valor por defecto 1). Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Renegociaciones a vencer` | `main` / 0 | `Loop Over Items` / 0 |
  | `Guardar aviso en el historial` | `main` / 0 | `Loop Over Items` / 0 |
  | `Avisar gap por telegram` | `main` / 0 | `Loop Over Items` / 0 |
  | `¿Se marcó?` | `main` / 1 | `Loop Over Items` / 0 |
  | `Avisar falla de cancelación por telegram` | `main` / 0 | `Loop Over Items` / 0 |
  | `Avisar turno no vigente por telegram` | `main` / 0 | `Loop Over Items` / 0 |
  | `Avisar falla de aviso por telegram` | `main` / 0 | `Loop Over Items` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Loop Over Items` | `main` / 1 | `Marcar renegociación vencida` / 0 |

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto; un error detiene la ejecución.
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - La guarda no elimina la carrera con un reagendo ya en curso; el plan acepta ese riesgo (un candado en la base queda fuera de alcance).

- **Historial de cambios**:
  - 2026-09-08 (`renegociacion-vencida.md`, Parte A): nodo creado.
  - 2026-09-24: primera documentación (L7).
  - 2026-10-12: tanda-renegociacion; Procesa las renegociaciones una por una. Las ramas de guarda, cancelación, recuperación y aviso regresan al loop para continuar la tanda. Decisión 2: marcar primero conserva la guarda contra una renegociación ya resuelta. Si falla la cancelación, volver a pendiente permite reintentar en la próxima corrida; cada rama vuelve al loop para no abandonar los ítems siguientes. La fecha del aviso se forma antes del envío (tema 40). Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:38.564Z`.
