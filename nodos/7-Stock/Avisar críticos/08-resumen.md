# Nodo 08: Resumen

- **ID en n8n**: `2afd52d1-2f9d-4437-854a-47724eb5d537`
- **Workflow / archivo**: Avisar críticos (`GQnLCLDo45VTzuBd`).
- **Tipo**: `n8n-nodes-base.code` (v2).
- **Nombre visible**: Resumen
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo; versión publicada `aeddb877-5424-4ab0-b777-912fe3dfd097`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T15:56:53.889Z`. Productivo; versión publicada `aeddb877-5424-4ab0-b777-912fe3dfd097`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

- **Descripción**: Devuelve un solo ítem {ok: true, avisos, a_reintentar}; a_reintentar cuenta insumos desmarcados, no dentistas.
- **Rol en el sistema**: Devuelve un solo ítem {ok: true, avisos, a_reintentar}; a_reintentar cuenta insumos desmarcados, no dentistas.
- **Credenciales**: N/A.
- **Entradas**: `Desmarcar no enviados` (main, output 0 → entrada 0)

## Parámetros técnicos


```json
{
  "mode": "runOnceForAllItems"
}
```

**`jsCode` literal:**

```javascript
const j = $('Juntar no enviados').first().json;
return [{ json: { ok: true, avisos: j.avisos, a_reintentar: j.ids.length } }];
```

## Expresiones clave

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Devuelve un solo ítem {ok: true, avisos, a_reintentar}; a_reintentar cuenta insumos desmarcados, no dentistas.

## Salidas

`{ok: true, avisos, a_reintentar}`; a_reintentar cuenta insumos.

None (devuelve el resultado al llamador o termina esta rama).

N/A; ver código/condiciones y destino de cada salida.

## Conexiones

- **Nodo(s) anterior(es)**: `Desmarcar no enviados` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: None (devuelve el resultado al llamador o termina esta rama).

## Manejo de errores (configuración)


```json
{
  "executeOnce": true
}
```


- **Error del workflow**: `GauPCQRT2vpzfG9C` (Notificación de error).

## Notas / gotchas

N/A; ver código/condiciones y destino de cada salida.

Se conserva el ítem vacío cuando no hay críticos para devolver un resumen a Sincronizar. Puede llamar al enviador con consultorio 0 sin mandar mensajes. Se deja así por decisión del 13/10. Un crítico incluido en la lista de mañana también puede producir su aviso urgente: ambos mensajes se conservan a propósito.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T15:56:53.889Z`.
