# Nodo 04: Preparar aviso al resto

- **ID en n8n**: `c0e236fc-2112-4d00-8ab0-3879d43c159d`
- **Workflow / archivo**: Registrar compra (`nYSR0XPXOvnZEz0b`).
- **Tipo**: `n8n-nodes-base.code` (v2).
- **Nombre visible**: Preparar aviso al resto
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo; versión publicada `8cbeed6c-642a-4018-a567-a2a0dd98c969`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T15:56:28.451Z`. Productivo; versión publicada `8cbeed6c-642a-4018-a567-a2a0dd98c969`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

- **Descripción**: Recupera el resultado SQL por nombre. Si hubo listas registradas arma el texto con lugares y excluye al dentista que confirmó; si no, devuelve texto vacío.
- **Rol en el sistema**: Recupera el resultado SQL por nombre. Si hubo listas registradas arma el texto con lugares y excluye al dentista que confirmó; si no, devuelve texto vacío.
- **Credenciales**: N/A.
- **Entradas**: `Call 'Sincronizar pantalla de stock'` (main, output 0 → entrada 0)

## Parámetros técnicos


```json
{
  "mode": "runOnceForAllItems"
}
```

**`jsCode` literal:**

```javascript
const r = $('Registrar compra').first().json.resultado || {};
const reg = r.registradas || [];
if (!reg.length || !r.consultorio_id) return [{ json: { texto: '' } }];
const lugares = reg.map(l => l.proveedor === 'Sin proveedor' ? 'lo que no tiene proveedor' : l.proveedor);
const lista = lugares.length > 1
  ? lugares.slice(0, -1).join(', ') + ' y ' + lugares[lugares.length - 1]
  : lugares[0];
return [{ json: {
  consultorio_id: r.consultorio_id,
  excepto_dentista_id: $('When Executed by Another Workflow').first().json.dentista_id,
  texto: `${r.dentista_nombre} ya cargó la compra de ${lista}. No hace falta que me la confirmes.`
} }];
```

## Expresiones clave

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Recupera el resultado SQL por nombre. Si hubo listas registradas arma el texto con lugares y excluye al dentista que confirmó; si no, devuelve texto vacío.

## Salidas

`{consultorio_id, excepto_dentista_id, texto}`; si no registró listas o falta consultorio, `{texto: ""}`.

`¿Avisar al resto?` (main, output 0 → entrada 0)

N/A; ver código/condiciones y destino de cada salida.

## Conexiones

- **Nodo(s) anterior(es)**: `Call 'Sincronizar pantalla de stock'` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `¿Avisar al resto?` (main, output 0 → entrada 0)

## Manejo de errores (configuración)

N/A (falla y detiene el workflow con el comportamiento por defecto; sin reintentos explícitos).

- **Error del workflow**: Sin `settings.errorWorkflow`.

## Notas / gotchas

N/A; ver código/condiciones y destino de cada salida.

La sincronización está fijada en consultorio 1; revisar antes de incorporar otro consultorio. La escritura de compra ya ocurrió si Sheets falla después. El resultado usa campos originales del nodo SQL, no la salida de Sheets.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T15:56:28.451Z`.
