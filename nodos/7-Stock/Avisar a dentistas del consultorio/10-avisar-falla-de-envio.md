# Nodo 10: Avisar falla de envío

- **ID en n8n**: `ddd96817-96a7-419a-85ee-ab22d363e6e0`
- **Workflow / archivo**: Avisar a dentistas del consultorio (`otYrSWpO3WHdnBSQ`).
- **Tipo**: `n8n-nodes-base.telegram` (v1.2).
- **Nombre visible**: Avisar falla de envío
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo; versión publicada `578001ee-3de3-479c-882a-54e731159b87`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T16:39:34.986Z`. Productivo; versión publicada `578001ee-3de3-479c-882a-54e731159b87`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

- **Descripción**: Avisa a Dueño de la falla de Chatwoot y qué hacer: si se repite, revisar Chatwoot; los críticos se reintentan en otra pasada. Vuelve al loop.
- **Rol en el sistema**: Avisa a Dueño de la falla de Chatwoot y qué hacer: si se repite, revisar Chatwoot; los críticos se reintentan en otra pasada. Vuelve al loop.
- **Credenciales**: Aviso de errores (id `MPve2V985WcfShFv`, tipo `telegramApi`).
- **Entradas**: `Enviar al dentista` (main, output 1 → entrada 0)

## Parámetros técnicos


```json
{
  "resource": "message",
  "operation": "sendMessage",
  "chatId": "<TELEGRAM_CHAT_ID>",
  "additionalFields": {
    "appendAttribution": false
  }
}
```

**`text` literal:**

```text
=[{{NOMBRE_CLINICA}}] No pude mandar un aviso de stock a {{ $('Loop Over Items').item.json.dentista_nombre }}: falló el envío por Chatwoot.
Qué hacer: si pasa una vez, nada (el aviso de críticos se reintenta solo en la próxima pasada). Si se repite, revisá que Chatwoot esté andando. Es tema tuyo, no de la clínica.
```

## Expresiones clave

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Avisa a Dueño de la falla de Chatwoot y qué hacer: si se repite, revisar Chatwoot; los críticos se reintentan en otra pasada. Vuelve al loop.

## Salidas

Respuesta de Telegram (o error continuado); se usa solo para volver al loop.

`Loop Over Items` (main, output 0 → entrada 0)

N/A; ver código/condiciones y destino de cada salida.

## Conexiones

- **Nodo(s) anterior(es)**: `Enviar al dentista` (main, output 1 → entrada 0)
- **Nodo(s) siguiente(s)**: `Loop Over Items` (main, output 0 → entrada 0)

## Manejo de errores (configuración)


```json
{
  "onError": "continueRegularOutput"
}
```


- **Error del workflow**: `GauPCQRT2vpzfG9C` (Notificación de error).

## Notas / gotchas

N/A; ver código/condiciones y destino de cada salida.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T16:39:34.986Z`.
