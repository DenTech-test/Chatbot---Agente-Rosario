# Nodo 10: Armar hoja del mes

- **ID en n8n**: `c094fa0b-bbb1-4427-a57f-eda3fcd7d7ba`
- **Workflow / archivo**: "Sincronizar pantalla de stock" (`Cycu3ROINJr965W0`).
- **Tipo**: Code (`n8n-nodes-base.code`, v2, JavaScript, "Run Once for All Items")
- **Nombre visible**: Armar hoja del mes
- **Grupo funcional**: Historial de movimientos por mes (pestañas "Movimientos ...")
- **Estado**: Productivo

- **Descripción**:
  Convierte las filas de la consulta en la tabla completa de cada pestaña:
  un título por día, encabezados repetidos por día y una fila vacía entre
  días. Devuelve un ítem por mes con `{ pestana, values }`.

- **Rol en el sistema**:
  Arma la hoja como lista de filas para escribirla de una sola vez con la API
  de Sheets (el nodo de Google Sheets no puede escribir títulos ni filas
  vacías entre datos).

- **Credenciales**: N/A.

- **Entradas**: las filas `{ mes, dia, hora, dentista, que_paso, motivo }` de
  `Consultar movimientos del mes` (`$input.all()`), y los ítems de `Meses a
  sincronizar` (por nombre de nodo).

- **Parámetros técnicos**: JavaScript, código completo:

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

- **Expresiones clave**: `$('Meses a sincronizar').all()` (los meses a
  escribir).

- **Comportamiento**: descarta el ítem vacío que deja `alwaysOutputData`
  (`filter(f => f.dia)`); para cada mes, agrupa las filas por día y arma:
  título del día en mayúscula (ej. `MARTES 29/09`), fila de encabezados
  `Hora / Dentista / Qué pasó / Motivo`, y una fila por movimiento. Un mes sin
  filas queda con `Sin movimientos este mes todavía.`.

- **Salidas**: 1 o 2 ítems `{ pestana: string, values: string[][] }`, a
  `Escribir hoja del mes`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Consultar movimientos del mes`.
  - Nodo(s) siguiente(s): `Escribir hoja del mes` (Output 0).

- **Manejo de errores (configuración)**: sin `onError`, sin `retryOnFail`,
  sin `alwaysOutputData`. Siempre devuelve al menos un ítem por mes.

- **Notas / gotchas**:
  - **Guarda contra el ítem vacío**: `filter(f => f.dia)` evita el patrón
    "alwaysOutputData con 0 filas manda `{}`" (sección 5 de
    `today's plan/documentacion-flujos.md`); usa `DateTime.fromISO(f.dia)` solo
    con filas que traen día.
  - `DIAS[fecha.weekday % 7]`: en Luxon el domingo es 7, y `7 % 7 = 0`
    corresponde a `'domingo'`.
  - Escribe encima de A1: si el mes no tiene movimientos, queda solo el texto
    de "Sin movimientos...".

- **Historial de cambios**:
  - 2026-09-23 (`today's plan/control-de-stock.md`, paso 39c): nodo creado
    (nodo 9 del diseño).
  - 2026-09-28 (L10b): nota nueva, escrita contra n8n (updatedAt
    2026-09-28T21:55:59.476Z).
