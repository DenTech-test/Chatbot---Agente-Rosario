# Nodo 14: Avisar falla de detección por Telegram

- **ID en n8n**: `d7b7dbe1-5212-4405-ad23-6e73213d5332`
- **Workflow / archivo**: "Bloquear horario" (`pysarHA4RAN2DVit`).
- **Tipo**: `n8n-nodes-base.telegram`, v1.2.
- **Nombre visible**: Avisar falla de detección por Telegram
- **Grupo funcional**: 3-Dentista — Bloquear horario.
- **Estado**: Productivo; versión publicada idéntica al borrador.

- **Descripción**: Intenta avisar que hay un bloqueo guardado con detección fallida y posibles pacientes sin avisar.

- **Rol en el sistema**: Intenta avisar que hay un bloqueo guardado con detección fallida y posibles pacientes sin avisar.

- **Credenciales**: `Aviso de errores` (id `MPve2V985WcfShFv`, tipo `telegramApi`).

- **Entradas**: `If: ¿Falló la detección?` (`main`, salida 0 → entrada 0). Los campos usados se detallan en los parámetros literales.

- **Parámetros técnicos**:

```json
{
  "resource": "message",
  "operation": "sendMessage",
  "chatId": "<TELEGRAM_CHAT_ID>",
  "text": "=Se guardó el bloqueo {{ $('Insertar bloqueo').first().json.id }} del dentista {{ $('Insertar bloqueo').first().json.dentista_id }} ({{ $('Insertar bloqueo').first().json.fecha }} de {{ $('Insertar bloqueo').first().json.hora_inicio }} a {{ $('Insertar bloqueo').first().json.hora_fin }}), pero falló la búsqueda de turnos afectados en {{ $json.fallidos }} de {{ $json.total }} tramos. Puede que haya pacientes sin avisar: revisar a mano.",
  "additionalFields": {}
}
```



- **Expresiones clave**: completas en los parámetros anteriores; se conservan las referencias por nombre de nodo.

- **Comportamiento**: Intenta avisar que hay un bloqueo guardado con detección fallida y posibles pacientes sin avisar.

- **Salidas**: Respuesta de Telegram o error regular; continúa a Responder resultado del bloqueo.

- **Conexiones**:

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `If: ¿Falló la detección?` | `main` / 0 | `Avisar falla de detección por Telegram` / 0 |
| `Avisar falla de detección por Telegram` | `main` / 0 | `Responder resultado del bloqueo` / 0 |

- **Manejo de errores (configuración)**:

  - `onError`: `"continueRegularOutput"`.
  - `retryOnFail`: no configurado.
  - `maxTries`: no configurado.
  - `waitBetweenTries`: no configurado.
  - `alwaysOutputData`: no configurado.
  - `executeOnce`: no configurado.

- **Notas / gotchas**: Usa el primer bloqueo con `.first()` después del Code que agrupa ítems; el texto conserva el conteo `fallidos / total`. No confirma que Telegram se haya entregado.

- **Historial de cambios**:


  - 2026-10-26: documentación contrastada con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-26T23:29:28.909Z`.
