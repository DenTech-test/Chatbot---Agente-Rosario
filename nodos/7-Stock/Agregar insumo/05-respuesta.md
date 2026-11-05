# Nodo 05: Respuesta

- **ID en n8n**: `cd233e26-2f3a-4112-a7b0-62106a9270b7`
- **Workflow / archivo**: "Agregar insumo" (`8vA87uY3ucUcZoJ7`).
- **Tipo**: `n8n-nodes-base.code` (v2).
- **Nombre visible**: Respuesta
- **Grupo funcional**: Agregar insumo, grupo `7-Stock`.
- **Estado**: Productivo; publicado = borrador.
- **`updatedAt` documentado**: `2026-11-01T01:39:15.830Z`.

- **Descripción**: Devuelve el resultado original de Agregar insumo a la base, tanto después de sincronizar un alta ok como directamente para resultados que no agregaron nada.
- **Rol en el sistema**: Es lo que recibe el agente Stock: un único resultado, haya sincronizado o no.
- **Credenciales**: N/A.
- **Entradas**: `Call 'Sincronizar pantalla de stock'` (main, salida 0 → entrada 0); `¿Se agregó?` (main, salida 1 → entrada 0)

## Parámetros técnicos

`jsCode` literal:

```js
return [{ json: $('Agregar insumo a la base').first().json.resultado }];
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Devuelve el resultado original de Agregar insumo a la base, tanto después de sincronizar un alta ok como directamente para resultados que no agregaron nada.
- **Salidas**: El JSON original: `{resultado, mensaje, consultorio_id, insumo: {id,nombre,stock_actual,unidad,stock_minimo}|null, movimientos}`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Call 'Sincronizar pantalla de stock'` (main, salida 0 → entrada 0); `¿Se agregó?` (main, salida 1 → entrada 0)
  - Nodo(s) siguiente(s):
  - None (nodo final).

- **Manejo de errores (configuración)**: N/A: comportamiento por defecto; un error detiene el workflow.
- **Notas / gotchas**: N/A.

## Historial de cambios

- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
