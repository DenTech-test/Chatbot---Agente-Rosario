# Nodo 08: Marcar resultado

- **ID en n8n**: `9e0f10cf-1b30-4391-a887-41e06fb14b17`.
- **Workflow / archivo**: Enviar recordatorios de turnos (`I8WHgH3sbXWp5EE8`); fuente: workflow real de n8n, no un JSON local.
- **Tipo**: `n8n-nodes-base.postgres`, v2.7.
- **Nombre visible**: Marcar resultado.
- **Grupo funcional**: 8-Programados — selección, reserva y envío de recordatorios.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO a propósito hasta la salida.

- **Descripción**: Marca enviado, sin_conversacion o fallido en la fila ya reservada.

- **Rol en el sistema**: Conserva el intento incluso si falla: no reintentar evita duplicados o cobros ante un resultado incierto (decisión 5).

- **Credenciales**:
  - `Postgres account` (ID `BxgCJtUlvqAcshZQ`, tipo `postgres`).

- **Entradas**: Resultado o error de la llamada; reserva_id del ítem enlazado de Armar recordatorio.

- **Parámetros técnicos** (borrador; no existe versión publicada; datos de clínica sustituidos por marcadores):
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$('Armar recordatorio').item.json.reserva_id, $json.enviado === true ? 'enviado' : ($json.motivo === 'sin_conversacion' ? 'sin_conversacion' : 'fallido'), $json.conversation_id || ''] }}"
  }
}
```

`query` completo:

```sql
update recordatorios_enviados set estado = $2, conversation_id = nullif($3, '') where id = $1
```

- **Expresiones clave** (literales; los nombres de campo indican el dato leído):
```text
={{ [$('Armar recordatorio').item.json.reserva_id, $json.enviado === true ? 'enviado' : ($json.motivo === 'sin_conversacion' ? 'sin_conversacion' : 'fallido'), $json.conversation_id || ''] }}
```

- **Comportamiento**: Marca enviado, sin_conversacion o fallido en la fila ya reservada. enviado===true incluye ok_sin_memoria; motivo=sin_conversacion conserva ese estado y cualquier otro caso es fallido. conversation_id vacío se guarda NULL. Si falla el UPDATE queda reservado y requiere revisión manual. Observación (a) de «Resultados de Probar»: con `alwaysOutputData: true` y `onError: continueErrorOutput`, un fallo sale por las dos salidas: error y un ítem vacío por la normal. En Reservar aviso, la normal pasa por ¿Se reservó? → false; en Marcar resultado vuelve directo al loop. En la ejecución 14634 hubo 4 vueltas al loop para 2 ítems: no repitió ni salteó ítems, pero los Telegram llegaron cruzados. Se documenta lo observado, sin cambiar el cableado.

- **Salidas**: Resultado de UPDATE o ítem vacío por alwaysOutputData hacia el loop; error hacia Telegram.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Call 'Avisar al paciente'` | `main` / 0 | `Marcar resultado` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Marcar resultado` | `main` / 0 | `Loop Over Items` / 0 |
  | `Marcar resultado` | `main` / 1 | `Avisar falla al marcar por Telegram` / 0 |

- **Manejo de errores (configuración)**:
  - `onError: continueErrorOutput`.
  - `alwaysOutputData`: true.
  - `retryOnFail` no configurado: sin reintentos explícitos.
  - Workflow: `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error), para errores no capturados en producción.

- **Notas / gotchas**:
  - enviado===true incluye ok_sin_memoria; motivo=sin_conversacion conserva ese estado y cualquier otro caso es fallido. conversation_id vacío se guarda NULL. Si falla el UPDATE queda reservado y requiere revisión manual. Observación (a) de «Resultados de Probar»: con `alwaysOutputData: true` y `onError: continueErrorOutput`, un fallo sale por las dos salidas: error y un ítem vacío por la normal. En Reservar aviso, la normal pasa por ¿Se reservó? → false; en Marcar resultado vuelve directo al loop. En la ejecución 14634 hubo 4 vueltas al loop para 2 ítems: no repitió ni salteó ítems, pero los Telegram llegaron cruzados. Se documenta lo observado, sin cambiar el cableado.

- **Historial de cambios**:

  - 2026-10-16: documentación inicial de recordatorios-configurables, contrastada con `n8n-nativo/get_workflow_details`; `updatedAt = 2026-10-16T02:09:43.952Z`, versión `2209ba75-643b-4b1e-99f9-75d1b96c6035`. Solo borrador; no publicar hasta la salida.

