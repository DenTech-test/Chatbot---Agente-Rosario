# Nodo 15: Esperar 2 segundos

- **ID en n8n**: `9c056ca1-e37c-4f6e-9315-c497c27a0644`
- **Workflow / archivo**: "Renegociación de turno" (`qaIjHARdOqVI2nIt`).
- **Tipo**: `n8n-nodes-base.wait`, v1.1.
- **Nombre visible**: Esperar 2 segundos
- **Grupo funcional**: 5-Renegociación — Renegociación de turno.
- **Estado**: Productivo.

- **Descripción**: Espera antes de enviar cada fragmento; su única salida alimenta HTTP Request.

- **Rol en el sistema**: Decisiones 1 y 4: el turno aún no tiene horario nuevo; la apertura debe decir que el dentista no puede atenderlo. Los datos fijos de la clínica evitan promesas de averiguarlos después. Contexto, punto 7, y cambio 2: el envío debe terminar antes de avanzar al mensaje siguiente.

- **Credenciales**:
  - N/A.

- **Entradas**: ítems desde los orígenes listados en Conexiones. Los nombres, tipos y expresiones del contrato están completos en Parámetros técnicos; las expresiones con `$('…')` leen el nodo indicado y no el resultado del anterior.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "amount": 2
}
```

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
  - N/A.

- **Comportamiento**: Espera antes de enviar cada fragmento; su única salida alimenta HTTP Request.

- **Salidas**: Ítems según los parámetros técnicos. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Loop Over Items` | `main` / 1 | `Esperar 2 segundos` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Esperar 2 segundos` | `main` / 0 | `HTTP Request` / 0 |

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto; un error detiene la ejecución.
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - N/A.

- **Historial de cambios**:
  - 2026-08-11: nodo creado (paso 4 del plan).
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-17T01:14:49.727Z); renumerada de 20 a 15, sin cambios de contenido.
  - 2026-10-12: tanda-renegociacion; Espera antes de enviar cada fragmento; su única salida alimenta HTTP Request. Decisiones 1 y 4: el turno aún no tiene horario nuevo; la apertura debe decir que el dentista no puede atenderlo. Los datos fijos de la clínica evitan promesas de averiguarlos después. Contexto, punto 7, y cambio 2: el envío debe terminar antes de avanzar al mensaje siguiente. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:37.942Z`.
