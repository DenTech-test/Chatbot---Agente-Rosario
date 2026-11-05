# Nodo 10: Armar hoja del mes

- **ID en n8n**: `c094fa0b-bbb1-4427-a57f-eda3fcd7d7ba`
- **Workflow / archivo**: "Sincronizar pantalla de stock" (`Cycu3ROINJr965W0`).
- **Tipo**: `n8n-nodes-base.code` (v2).
- **Nombre visible**: Armar hoja del mes
- **Grupo funcional**: Sincronizar pantalla de stock, grupo `7-Stock`.
- **Estado**: Productivo; publicado = borrador.
- **`updatedAt` documentado**: `2026-10-22T03:22:15.017Z`.

- **Descripción**: Agrupa los movimientos por día y construye values para cada mes. Sin movimientos genera una fila explícita; entrega la tabla al borrado de la pestaña.
- **Rol en el sistema**: Arma la hoja como lista de filas para escribirla de una sola vez con la API de Sheets (el nodo de Google Sheets no puede escribir títulos ni filas vacías entre datos).
- **Credenciales**: N/A.
- **Entradas**: `Consultar movimientos del mes` (main, salida 0 → entrada 0)

## Parámetros técnicos

`jsCode` literal:

```js
const DIAS = ['domingo','lunes','martes','miércoles','jueves','viernes','sábado'];
const filas = $input.all().map(i => i.json).filter(f => f.dia);

return $('Meses a sincronizar').all().map(m => {
  const values = [];
  let diaActual = null;
  for (const f of filas.filter(f => f.mes === m.json.mes)) {
    if (f.dia !== diaActual) {
      if (diaActual !== null) values.push(['']);
      const fecha = DateTime.fromISO(f.dia);
      values.push([`${DIAS[fecha.weekday % 7].toUpperCase()} ${fecha.toFormat('dd/MM')}`]);
      values.push(['Hora', 'Dentista', 'Qué pasó', 'Motivo']);
      diaActual = f.dia;
    }
    values.push([f.hora, f.dentista, f.que_paso, f.motivo]);
  }
  if (values.length === 0) values.push(['Sin movimientos este mes todavía.']);
  return { json: { pestana: m.json.pestana, values } };
});
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Descarta el ítem vacío que deja `alwaysOutputData` (`filter(f => f.dia)`); para cada mes, agrupa las filas por día y arma: título del día en mayúscula (ej. `MARTES 29/09`), fila de encabezados `Hora / Dentista / Qué pasó / Motivo`, y una fila por movimiento. Un mes sin filas queda con `Sin movimientos este mes todavía.`.
- **Salidas**: `{pestana: string, values: array[]}` por mes; sin movimientos, una fila con el aviso explícito.

- **Conexiones**:
  - Nodo(s) anterior(es): `Consultar movimientos del mes` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - `Vaciar pestaña del mes` (main, salida 0 → entrada 0).

- **Manejo de errores (configuración)**: N/A: comportamiento por defecto; un error detiene el workflow.
- **Notas / gotchas**: `DIAS[fecha.weekday % 7]`: en Luxon el domingo es 7, y `7 % 7 = 0` corresponde a `'domingo'`. La guarda `filter(f => f.dia)` evita usar `DateTime.fromISO` con el `{}` de una consulta sin filas.

## Historial de cambios

- 2026-09-23 (`today's plan/control-de-stock.md`, paso 39c): nodo creado
    (nodo 9 del diseño).
  - 2026-09-28 (L10b): nota nueva, escrita contra n8n (updatedAt
    2026-09-28T21:55:59.476Z).
- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
