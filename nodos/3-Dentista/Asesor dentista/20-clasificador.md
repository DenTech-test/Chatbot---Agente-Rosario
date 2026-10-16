# Nodo 20: Clasificador

- **ID en n8n**: `5a62ed95-8427-4e4e-8e87-3c9477b81285`
- **Workflow / archivo**: Asesor dentista (`ATCmt3cnHKezcwZw`).
- **Tipo**: `@n8n/n8n-nodes-langchain.chainLlm` (v1.9).
- **Nombre visible**: Clasificador
- **Grupo funcional**: Clasificación stock/agenda.
- **Estado**: Productivo; versión publicada `9c00d238-9ab7-4147-91ba-83e427598553`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-14T22:58:07.724Z`. Productivo; versión publicada `9c00d238-9ab7-4147-91ba-83e427598553`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

- **Descripción**: Clasifica stock o agenda. Agrega respuestas a listas pendientes y el dato Lista de compra pendiente. Desde la corrección publicada el 14/10, el respaldo para mensajes cortos sin contexto solo usa la lista si Turnos sin marcar es no, preservando el ruteo del cierre de día.
- **Rol en el sistema**: Clasifica stock o agenda. Agrega respuestas a listas pendientes y el dato Lista de compra pendiente. Desde la corrección publicada el 14/10, el respaldo para mensajes cortos sin contexto solo usa la lista si Turnos sin marcar es no, preservando el ruteo del cierre de día.
- **Credenciales**: N/A.
- **Entradas**: `Último mensaje del bot` (main, output 0 → entrada 0); `OpenAI Chat Model1` (ai_languageModel, output 0 → entrada 0)

## Parámetros técnicos


```json
{
  "promptType": "define",
  "batching": {}
}
```

**`text` literal:**

```text
=Clasificá el mensaje que un dentista le manda a su asistente de WhatsApp.

stock: insumos y materiales del consultorio. Cuánto queda de algo, compras, roturas, recuentos, materiales usados en un turno, agregar un insumo, la lista de compras. También va a stock, si "Turnos sin marcar" es sí, la respuesta al cierre del día: quién vino, quién faltó, "vinieron todos", a qué turno se refiere. También va a stock, si "Lista de compra pendiente" es sí, la respuesta a la lista de compras: "compré todo", "ya compramos", "listo, compré", "no había X", "traje 2 cajas de X".
agenda: todo lo demás. Turnos, bloqueos, disponibilidad, pacientes, saludos, agradecimientos, preguntas generales. Si "Turnos sin marcar" es no, "faltó X" es agenda.

Si el mensaje es corto y depende de lo anterior ("sí", "dale", "intenta de nuevo", un número), decidí por el último mensaje del bot. Si "Turnos sin marcar" es no, "Lista de compra pendiente" es sí y el último mensaje del bot no lo explica, es stock.

Respondé solo una palabra: stock o agenda.

Turnos sin marcar: {{ $('Edit Fields').item.json.cierre_pendiente ? 'sí' : 'no' }}
Lista de compra pendiente: {{ $('Edit Fields').item.json.lista_pendiente ? 'sí' : 'no' }}
Último mensaje del bot: {{ $json.ultimo_bot || '(ninguno)' }}
Mensaje del dentista: {{ $('Edit Fields').item.json.chatInput }}
```

## Expresiones clave

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Clasifica stock o agenda. Agrega respuestas a listas pendientes y el dato Lista de compra pendiente. Desde la corrección publicada el 14/10, el respaldo para mensajes cortos sin contexto solo usa la lista si Turnos sin marcar es no, preservando el ruteo del cierre de día.

## Salidas

`{text: "stock" | "agenda"}`; If: ¿Es stock? normaliza la respuesta. Sin memoria ni output parser.

`If: ¿Es stock?` (main, output 0 → entrada 0)

N/A; ver código/condiciones y destino de cada salida.

## Conexiones

- **Nodo(s) anterior(es)**: `Último mensaje del bot` (main, output 0 → entrada 0); `OpenAI Chat Model1` (ai_languageModel, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `If: ¿Es stock?` (main, output 0 → entrada 0)

## Manejo de errores (configuración)

N/A (falla y detiene el workflow con el comportamiento por defecto; sin reintentos explícitos).

- **Error del workflow**: Sin `settings.errorWorkflow`.

## Notas / gotchas

N/A; ver código/condiciones y destino de cada salida.

## Configuración de IA

- **Modelo**: `gpt-5.6-luna`, vía `OpenAI Chat Model1`.
- **Temperature / parámetros de generación**: en `21-openai-chat-model1.md`; sin memoria ni tools.
- **System prompt**: campo `text` copiado íntegro arriba (`promptType: define`, sin output parser).
- **Tools adjuntas**: N/A.
- **Memoria / contexto**: `ultimo_bot` y booleanos de `Edit Fields`; no usa memoria propia.

### Cambio publicado del 14/10 (4.6b)

La regla de respaldo para mensajes cortos dejó de usar solamente lista pendiente + último mensaje que no explica la respuesta. Ahora exige además **"Turnos sin marcar" es no**. Así, una respuesta al cierre con turnos pendientes no se fuerza a stock por el solo hecho de tener lista pendiente. Texto exacto nuevo:

> Si "Turnos sin marcar" es no, "Lista de compra pendiente" es sí y el último mensaje del bot no lo explica, es stock.

Versión publicada `9c00d238-9ab7-4147-91ba-83e427598553`, `updatedAt: 2026-10-14T22:58:07.724Z`. El banco del plan pasó de 90/94 a 92/94 y 93/94; los 8 casos nuevos de lista pendiente pasaron. Esos resultados son evidencia histórica del plan, no pruebas ejecutadas en esta documentación.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-14T22:58:07.724Z`.
