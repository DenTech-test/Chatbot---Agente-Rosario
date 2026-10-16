# Nodo 07: Armar respuesta

- **ID en n8n**: `f4ce568a-af81-4d26-86ff-13d71ed11def`
- **Workflow / archivo**: Registrar compra (`nYSR0XPXOvnZEz0b`).
- **Tipo**: `n8n-nodes-base.code` (v2).
- **Nombre visible**: Armar respuesta
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo; versión publicada `8cbeed6c-642a-4018-a567-a2a0dd98c969`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T15:56:28.451Z`. Productivo; versión publicada `8cbeed6c-642a-4018-a567-a2a0dd98c969`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

- **Descripción**: Devuelve resultado error, sin_consultorio, excepcion_invalida, ok, ya_cargada o sin_pendientes según el resultado SQL; conserva registradas, items, stock_nuevo, ya_cargadas, no_encontradas y excepciones_invalidas.
- **Rol en el sistema**: Devuelve resultado error, sin_consultorio, excepcion_invalida, ok, ya_cargada o sin_pendientes según el resultado SQL; conserva registradas, items, stock_nuevo, ya_cargadas, no_encontradas y excepciones_invalidas.
- **Credenciales**: N/A.
- **Entradas**: `¿Avisar al resto?` (main, output 1 → entrada 0); `Call 'Avisar a dentistas del consultorio'` (main, output 0 → entrada 0)

## Parámetros técnicos


```json
{
  "mode": "runOnceForAllItems"
}
```

**`jsCode` literal:**

```javascript
const t = $('When Executed by Another Workflow').first().json;
if (!t.dentista_id) return [{ json: { resultado: 'error', mensaje: 'Falta dentista_id' } }];
const r = $('Registrar compra').first().json.resultado;
if (!r) return [{ json: { resultado: 'error', mensaje: 'No se pudo registrar la compra' } }];
if (r.sin_consultorio) return [{ json: { resultado: 'sin_consultorio' } }];
let resultado = 'sin_pendientes';
if (r.excepciones_invalidas.length) resultado = 'excepcion_invalida';
else if (r.registradas.length) resultado = 'ok';
else if (r.ya_cargadas.length) resultado = 'ya_cargada';
const { dentista_nombre, consultorio_id, ...resto } = r;
return [{ json: { resultado, ...resto } }];
```

## Expresiones clave

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Devuelve resultado error, sin_consultorio, excepcion_invalida, ok, ya_cargada o sin_pendientes según el resultado SQL; conserva registradas, items, stock_nuevo, ya_cargadas, no_encontradas y excepciones_invalidas.

## Salidas

`{resultado, registradas, items, stock_nuevo, ya_cargadas, no_encontradas, excepciones_invalidas}`; resultado: ok, ya_cargada, sin_pendientes, excepcion_invalida, sin_consultorio o error.

None (devuelve el resultado al llamador o termina esta rama).

N/A; ver código/condiciones y destino de cada salida.

## Conexiones

- **Nodo(s) anterior(es)**: `¿Avisar al resto?` (main, output 1 → entrada 0); `Call 'Avisar a dentistas del consultorio'` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: None (devuelve el resultado al llamador o termina esta rama).

## Manejo de errores (configuración)


```json
{
  "executeOnce": true
}
```


- **Error del workflow**: Sin `settings.errorWorkflow`.

## Notas / gotchas

N/A; ver código/condiciones y destino de cada salida.

La sincronización está fijada en consultorio 1; revisar antes de incorporar otro consultorio. La escritura de compra ya ocurrió si Sheets falla después. El resultado usa campos originales del nodo SQL, no la salida de Sheets.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T15:56:28.451Z`.
