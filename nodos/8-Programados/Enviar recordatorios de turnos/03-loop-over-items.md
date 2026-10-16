# Nodo 03: Loop Over Items

- **ID en n8n**: `5765d8c4-e96b-4c55-ae57-38fbf88e5f8b`.
- **Workflow / archivo**: Enviar recordatorios de turnos (`I8WHgH3sbXWp5EE8`); fuente: workflow real de n8n, no un JSON local.
- **Tipo**: `n8n-nodes-base.splitInBatches`, v3.
- **Nombre visible**: Loop Over Items.
- **Grupo funcional**: 8-Programados — selección, reserva y envío de recordatorios.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO a propósito hasta la salida.

- **Descripción**: Procesa los candidatos de a uno con batchSize=1.

- **Rol en el sistema**: Aísla cada reserva, envío y resultado antes de pasar al paciente siguiente.

- **Credenciales**:
  - N/A.

- **Entradas**: Candidatos de Avisos que tocan y retornos de ¿Se reservó?, Marcar resultado y ambos Telegram de error.

- **Parámetros técnicos** (borrador; no existe versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "batchSize": 1,
  "options": {}
}
```

- **Expresiones clave** (literales; los nombres de campo indican el dato leído):
  - N/A.

- **Comportamiento**: Procesa los candidatos de a uno con batchSize=1. No usa reset. Las ramas de fallo vuelven al mismo loop; ver observación (a) en Reservar aviso y Marcar resultado.

- **Salidas**: Output 1 (loop): siguiente candidato hacia Reservar aviso. Output 0 (done): sin conexión.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Avisos que tocan` | `main` / 0 | `Loop Over Items` / 0 |
  | `¿Se reservó?` | `main` / 1 | `Loop Over Items` / 0 |
  | `Marcar resultado` | `main` / 0 | `Loop Over Items` / 0 |
  | `Avisar falla al reservar por Telegram` | `main` / 0 | `Loop Over Items` / 0 |
  | `Avisar falla al marcar por Telegram` | `main` / 0 | `Loop Over Items` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Loop Over Items` | `main` / 1 | `Reservar aviso` / 0 |

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto, un fallo detiene el workflow.
  - `alwaysOutputData`: no configurado.
  - `retryOnFail` no configurado: sin reintentos explícitos.
  - Workflow: `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error), para errores no capturados en producción.

- **Notas / gotchas**:
  - No usa reset. Las ramas de fallo vuelven al mismo loop; ver observación (a) en Reservar aviso y Marcar resultado.

- **Historial de cambios**:

  - 2026-10-16: documentación inicial de recordatorios-configurables, contrastada con `n8n-nativo/get_workflow_details`; `updatedAt = 2026-10-16T02:09:43.952Z`, versión `2209ba75-643b-4b1e-99f9-75d1b96c6035`. Solo borrador; no publicar hasta la salida.

