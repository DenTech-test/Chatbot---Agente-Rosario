# Nodo 03: Evaluar coincidencias

- **ID en n8n**: `dd3ec16c-df19-42f5-ba82-1727faf7b331`
- **Workflow / archivo**: "Ajustar stock" (`EDgQdsBlFBtw5kWW`).
- **Tipo**: Code (`n8n-nodes-base.code`, v2, JavaScript)
- **Nombre visible**: Evaluar coincidencias
- **Grupo funcional**: Validación del insumo antes del ajuste
- **Estado**: Productivo

- **Descripción**:
  Convierte el resultado de `Buscar insumo` en un ítem explícito: `ok` con
  los datos para el ajuste, o `no_encontrado` con un mensaje.

- **Rol en el sistema**:
  Absorbe el `{}` que produce `alwaysOutputData` cuando no hay fila y reúne
  el `delta` y la `nota` del trigger para los nodos siguientes. El nombre
  "coincidencias" es un resto de cuando se buscaba por texto: hoy el id es
  único y ya no existe el caso ambiguo.

- **Credenciales**: N/A.

- **Entradas**: filas de `Buscar insumo` y, por nombre de nodo,
  `When Executed by Another Workflow`.

- **Parámetros técnicos**: código completo:

```js
const rows = $input.all().map(i => i.json).filter(r => r && r.id);
const trigger = $('When Executed by Another Workflow').first().json;

if (rows.length === 0) {
  return [{ json: {
    resultado: 'no_encontrado',
    mensaje: 'Ese insumo no está cargado en tu consultorio.'
  } }];
}

return [{ json: {
  resultado: 'ok',
  insumo_id: rows[0].id,
  insumo_nombre: rows[0].nombre,
  unidad_consumo: rows[0].unidad_consumo,
  delta: trigger.delta,
  dentista_id: trigger.dentista_id,
  nota: trigger.nota ?? null
} }];
```

- **Expresiones clave**: `$('When Executed by Another Workflow').first().json`
  → lee el trigger por nombre de nodo.

- **Comportamiento**: ver arriba.

- **Salidas**:
  - Con fila: `{ resultado: 'ok', insumo_id, insumo_nombre, unidad_consumo, delta, dentista_id, nota }`.
  - Sin fila: `{ resultado: 'no_encontrado', mensaje }`.
  - A `If: ¿insumo resuelto?`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Buscar insumo`.
  - Nodo(s) siguiente(s): `If: ¿insumo resuelto?` (Output 0).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Este nodo se referencia por nombre desde `Actualizar stock_actual` y
    `Respuesta ok`; si se lo renombra hay que actualizar esas expresiones.

- **Historial de cambios**:
  - 2026-09-23 (paso 34d): se sacó el caso `ambiguo`; código nuevo.
  - 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
    2026-09-23T19:10:36.396Z).
