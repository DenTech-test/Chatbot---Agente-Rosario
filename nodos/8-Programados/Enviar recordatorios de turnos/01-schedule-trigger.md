# Nodo 01: Schedule Trigger

- **ID en n8n**: `75e41959-4a3c-43a1-a66b-54d7bafe2c08`.
- **Workflow / archivo**: Enviar recordatorios de turnos (`I8WHgH3sbXWp5EE8`); fuente: workflow real de n8n, no un JSON local.
- **Tipo**: `n8n-nodes-base.scheduleTrigger`, v1.2.
- **Nombre visible**: Schedule Trigger.
- **Grupo funcional**: 8-Programados — selección, reserva y envío de recordatorios.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO a propósito hasta la salida.

- **Descripción**: Programa una corrida cada 15 minutos.

- **Rol en el sistema**: Revisa los horarios configurados sin depender de mensajes entrantes.

- **Credenciales**:
  - N/A.

- **Entradas**: N/A: disparo horario sin inputs.

- **Parámetros técnicos** (borrador; no existe versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "rule": {
    "interval": [
      {
        "field": "minutes",
        "minutesInterval": 15
      }
    ]
  }
}
```

- **Expresiones clave** (literales; los nombres de campo indican el dato leído):
  - N/A.

- **Comportamiento**: Programa una corrida cada 15 minutos. BORRADOR sin publicar y APAGADO a propósito. Publicar lo prende; esperar la salida, D1 y plantilla Meta (decisión 7). timezone del workflow: America/Argentina/Buenos_Aires; las consultas usan la zona de recordatorios_ajustes.

- **Salidas**: Ítem del Schedule Trigger hacia Avisos que tocan.

- **Conexiones**:
  - Nodo(s) anterior(es): None.

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Schedule Trigger` | `main` / 0 | `Avisos que tocan` / 0 |

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto, un fallo detiene el workflow.
  - `alwaysOutputData`: no configurado.
  - `retryOnFail` no configurado: sin reintentos explícitos.
  - Workflow: `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error), para errores no capturados en producción.

- **Notas / gotchas**:
  - BORRADOR sin publicar y APAGADO a propósito. Publicar lo prende; esperar la salida, D1 y plantilla Meta (decisión 7). timezone del workflow: America/Argentina/Buenos_Aires; las consultas usan la zona de recordatorios_ajustes.

- **Historial de cambios**:

  - 2026-10-16: documentación inicial de recordatorios-configurables, contrastada con `n8n-nativo/get_workflow_details`; `updatedAt = 2026-10-16T02:09:43.952Z`, versión `2209ba75-643b-4b1e-99f9-75d1b96c6035`. Solo borrador; no publicar hasta la salida.

