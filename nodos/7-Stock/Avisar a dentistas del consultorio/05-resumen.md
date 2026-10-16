# Nodo 05: Resumen

- **ID en n8n**: `d4dee398-96de-49fe-93cc-578d63f3df2f`
- **Workflow / archivo**: Avisar a dentistas del consultorio (`otYrSWpO3WHdnBSQ`).
- **Tipo**: `n8n-nodes-base.code` (v2).
- **Nombre visible**: Resumen
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo; versión publicada `578001ee-3de3-479c-882a-54e731159b87`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T16:39:34.986Z`. Productivo; versión publicada `578001ee-3de3-479c-882a-54e731159b87`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

- **Descripción**: Devuelve un ítem {ok: true, dentistas, enviados}; enviados suma las salidas 0 de Enviar al dentista en todas las corridas del loop, incluso si luego falla el historial.
- **Rol en el sistema**: Devuelve un ítem {ok: true, dentistas, enviados}; enviados suma las salidas 0 de Enviar al dentista en todas las corridas del loop, incluso si luego falla el historial.
- **Credenciales**: N/A.
- **Entradas**: `¿Hay a quién avisar?` (main, output 1 → entrada 0); `Loop Over Items` (main, output 0 → entrada 0)

## Parámetros técnicos


```json
{
  "mode": "runOnceForAllItems"
}
```

**`jsCode` literal:**

```javascript
const dentistas = $('Dentistas del consultorio').all().filter(i => i.json.dentista_id);
// Cada vuelta del loop es una corrida distinta de 'Enviar al dentista':
// se suman los ítems de la salida 0 (envío bien) de todas las corridas.
let enviados = 0;
for (let r = 0; r < dentistas.length; r++) {
  try { enviados += $('Enviar al dentista').all(0, r).length; } catch (e) {}
}
return [{ json: { ok: true, dentistas: dentistas.length, enviados } }];
```

## Expresiones clave

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Devuelve un ítem {ok: true, dentistas, enviados}; enviados suma las salidas 0 de Enviar al dentista en todas las corridas del loop, incluso si luego falla el historial.

## Salidas

`{ok: true, dentistas, enviados}`; enviados suma todos los envíos exitosos, no solo la última vuelta del loop.

None (devuelve el resultado al llamador o termina esta rama).

N/A; ver código/condiciones y destino de cada salida.

## Conexiones

- **Nodo(s) anterior(es)**: `¿Hay a quién avisar?` (main, output 1 → entrada 0); `Loop Over Items` (main, output 0 → entrada 0)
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

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T16:39:34.986Z`.
