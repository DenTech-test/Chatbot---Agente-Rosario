# Nodo 14: Loop Over Items

- **ID en n8n**: `43abc2ae-149c-4d4c-9a98-8c1493abf397`
- **Workflow / archivo**: "Renegociación de turno" (`qaIjHARdOqVI2nIt`).
- **Tipo**: `n8n-nodes-base.splitInBatches`, v3.
- **Nombre visible**: Loop Over Items
- **Grupo funcional**: 5-Renegociación — Renegociación de turno.
- **Estado**: Productivo.

- **Descripción**: Entrega un mensaje por vuelta. Solo avanza cuando HTTP Request terminó el envío anterior.

- **Rol en el sistema**: Decisiones 1 y 4: el turno aún no tiene horario nuevo; la apertura debe decir que el dentista no puede atenderlo. Los datos fijos de la clínica evitan promesas de averiguarlos después. Contexto, punto 7, y cambio 2: el envío debe terminar antes de avanzar al mensaje siguiente.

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

- **Comportamiento**: Entrega un mensaje por vuelta. Solo avanza cuando HTTP Request terminó el envío anterior.

- **Salidas**: Output 0: done (sin destino). Output 1: loop, un ítem por vuelta (batchSize no configurado; valor por defecto 1). Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Limpiar mensajes` | `main` / 0 | `Loop Over Items` / 0 |
  | `HTTP Request` | `main` / 0 | `Loop Over Items` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Loop Over Items` | `main` / 1 | `Esperar 2 segundos` / 0 |

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto; un error detiene la ejecución.
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - N/A.

- **Historial de cambios**:
  - 2026-08-11: nodo creado (paso 4 del plan).
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-17T01:14:49.727Z); renumerada de 19 a 14, sin cambios de contenido.
  - 2026-10-12: tanda-renegociacion; Entrega un mensaje por vuelta. Solo avanza cuando HTTP Request terminó el envío anterior. Decisiones 1 y 4: el turno aún no tiene horario nuevo; la apertura debe decir que el dentista no puede atenderlo. Los datos fijos de la clínica evitan promesas de averiguarlos después. Contexto, punto 7, y cambio 2: el envío debe terminar antes de avanzar al mensaje siguiente. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:37.942Z`.
