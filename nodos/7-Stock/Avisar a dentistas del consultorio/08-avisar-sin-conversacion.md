# Nodo 08: Avisar sin conversación

- **ID en n8n**: `bdc5bbe5-126f-4fe6-bae0-93f260e1da40`
- **Workflow / archivo**: Avisar a dentistas del consultorio (`otYrSWpO3WHdnBSQ`).
- **Tipo**: `n8n-nodes-base.telegram` (v1.2).
- **Nombre visible**: Avisar sin conversación
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo; versión publicada `578001ee-3de3-479c-882a-54e731159b87`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T16:39:34.986Z`. Productivo; versión publicada `578001ee-3de3-479c-882a-54e731159b87`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

- **Descripción**: Avisa a Dueño que la clínica debe pedir al dentista que mande un hola al asistente una sola vez; vuelve al loop.
- **Rol en el sistema**: Avisa a Dueño que la clínica debe pedir al dentista que mande un hola al asistente una sola vez; vuelve al loop.
- **Credenciales**: Aviso de errores (id `MPve2V985WcfShFv`, tipo `telegramApi`).
- **Entradas**: `¿Tiene conversación?` (main, output 1 → entrada 0)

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
=[{{NOMBRE_CLINICA}}] No pude mandar un aviso de stock a {{ $('Loop Over Items').item.json.dentista_nombre }}: nunca le escribió al asistente, así que no hay chat donde mandárselo.
Qué hacer: pedile a la clínica que {{ $('Loop Over Items').item.json.dentista_nombre }} le mande un "hola" al número del asistente desde su WhatsApp. Es una sola vez; la clínica no tiene que tocar nada más.
```

## Expresiones clave

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Avisa a Dueño que la clínica debe pedir al dentista que mande un hola al asistente una sola vez; vuelve al loop.

## Salidas

Respuesta de Telegram (o error continuado); se usa solo para volver al loop.

`Loop Over Items` (main, output 0 → entrada 0)

N/A; ver código/condiciones y destino de cada salida.

## Conexiones

- **Nodo(s) anterior(es)**: `¿Tiene conversación?` (main, output 1 → entrada 0)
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
