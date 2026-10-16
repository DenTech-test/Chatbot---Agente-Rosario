# Nodo 06: Armar recordatorio

- **ID en n8n**: `4ad066b5-e584-4921-8265-54bbd343043b`.
- **Workflow / archivo**: Enviar recordatorios de turnos (`I8WHgH3sbXWp5EE8`); fuente: workflow real de n8n, no un JSON local.
- **Tipo**: `n8n-nodes-base.code`, v2.
- **Nombre visible**: Armar recordatorio.
- **Grupo funcional**: 8-Programados — selección, reserva y envío de recordatorios.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO a propósito hasta la salida.

- **Descripción**: Arma el recordatorio con nombre opcional, día, hora y dentista.

- **Rol en el sistema**: Entrega el texto del bot sin pedir confirmación ni agregar estados del turno (decisiones 1 y 8).

- **Credenciales**:
  - N/A.

- **Entradas**: id de la reserva y candidato original del Loop Over Items: fecha_txt, dias_hasta, nombre_paciente, hora, nombre_dentista y telefono.

- **Parámetros técnicos** (borrador; no existe versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "mode": "runOnceForEachItem",
  "language": "javaScript"
}
```

`jsCode` completo:

```javascript
const a = $('Loop Over Items').item.json;
const dias = ['domingo', 'lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado'];
const [y, m, d] = String(a.fecha_txt).split('-').map(Number);
const dia = dias[new Date(Date.UTC(y, m - 1, d)).getUTCDay()];
const faltan = Number(a.dias_hasta);
const cuando = faltan === 0 ? 'de hoy'
  : faltan === 1 ? `de mañana ${dia} ${d}/${m}`
  : `del ${dia} ${d}/${m}`;
const saludo = a.nombre_paciente ? `Hola ${a.nombre_paciente}` : 'Hola';
const mensaje = `${saludo}, te recuerdo tu turno ${cuando} a las ${a.hora} con ${a.nombre_dentista}. Si no podés venir avisame y lo movemos`;
return { json: { reserva_id: $json.id, telefono: a.telefono, mensaje } };
```

- **Expresiones clave** (literales; los nombres de campo indican el dato leído):
  - N/A.

- **Comportamiento**: Arma el recordatorio con nombre opcional, día, hora y dentista. Usa Date.UTC/getUTCDay para el día; distingue hoy, mañana y otras fechas. Sin nombre, saluda Hola. Mensaje termina con «Si no podés venir avisame y lo movemos».

- **Salidas**: `{ reserva_id, telefono, mensaje }`.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Se reservó?` | `main` / 0 | `Armar recordatorio` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Armar recordatorio` | `main` / 0 | `Call 'Avisar al paciente'` / 0 |

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto, un fallo detiene el workflow.
  - `alwaysOutputData`: no configurado.
  - `retryOnFail` no configurado: sin reintentos explícitos.
  - Workflow: `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error), para errores no capturados en producción.

- **Notas / gotchas**:
  - Usa Date.UTC/getUTCDay para el día; distingue hoy, mañana y otras fechas. Sin nombre, saluda Hola. Mensaje termina con «Si no podés venir avisame y lo movemos».

- **Historial de cambios**:

  - 2026-10-16: documentación inicial de recordatorios-configurables, contrastada con `n8n-nativo/get_workflow_details`; `updatedAt = 2026-10-16T02:09:43.952Z`, versión `2209ba75-643b-4b1e-99f9-75d1b96c6035`. Solo borrador; no publicar hasta la salida.

