# Nodo 03: Armar precios

- **ID en n8n**: `4b34c8c1-c34c-4fea-8950-548c38afcc77`
- **Workflow / archivo**: "Consultar precios" (`8zsPQItpmQqBjxc6`).
- **Tipo**: `n8n-nodes-base.code`, v2.
- **Nombre visible**: Armar precios
- **Grupo funcional**: 2-Paciente — consulta de precios.
- **Estado**: Productivo (publicado).
- **Descripción**: Arma una respuesta por tratamiento y una respuesta explícita cuando no hay precios.
- **Rol en el sistema**: Entrega importes formateados y evita que una consulta sin filas deje al agente sin respuesta.
- **Credenciales**: N/A.
- **Entradas**: Filas de `Precios del tratamiento`: `tratamiento_id`, `tratamiento`, `dentista_id`, `dentista`, `precio`, `tipo`; o un ítem vacío si no hay filas.
- **Parámetros técnicos**:

```javascript
// Con 0 filas, el Postgres (alwaysOutputData) entrega 1 item sin campos:
// se filtra y se devuelve un item explícito, nunca una lista vacía
// (patrón "sub-workflow sin respuesta").
const filas = $input.all().map(i => i.json).filter(f => f.tratamiento);

if (filas.length === 0) {
  return [{ json: { sin_precio: true, mensaje: 'No hay precio cargado para ese tratamiento.' } }];
}

// "$ 45.000": separador de miles con punto. El precio es entero (integer).
const plata = n => '$ ' + String(n).replace(/\B(?=(\d{3})+(?!\d))/g, '.');

const porTratamiento = new Map();
for (const f of filas) {
  if (!porTratamiento.has(f.tratamiento_id)) {
    porTratamiento.set(f.tratamiento_id, { tratamiento: f.tratamiento, general: null, dentistas: [] });
  }
  const g = porTratamiento.get(f.tratamiento_id);
  if (f.dentista_id == null) g.general = f;
  else g.dentistas.push(f);
}

const salida = [];
for (const g of porTratamiento.values()) {
  const todas = [g.general, ...g.dentistas].filter(Boolean);
  // Varía si hay más de una combinación distinta de precio y tipo.
  const distintas = new Set(todas.map(f => f.precio + '|' + f.tipo));
  const varia = distintas.size > 1;
  const precios = todas.map(f => f.precio);
  const algunoDesde = todas.some(f => f.tipo === 'desde');
  salida.push({
    json: {
      tratamiento: g.tratamiento,
      // false = solo algunos dentistas tienen precio: nunca es "el precio de todos".
      cubre_a_todos: g.general !== null,
      precio_general_texto: g.general ? plata(g.general.precio) : null,
      tipo_general: g.general ? g.general.tipo : null,
      por_dentista: g.dentistas.map(f => ({
        dentista: f.dentista,
        dentista_id: f.dentista_id,
        precio_texto: plata(f.precio),
        tipo: f.tipo
      })),
      varia_por_dentista: varia,
      // Rango solo si varía. Con algún "desde" no hay tope: hasta_texto queda null.
      desde_texto: varia ? plata(Math.min(...precios)) : null,
      hasta_texto: varia && !algunoDesde ? plata(Math.max(...precios)) : null
    }
  });
}
return salida;
```

- **Modo / lenguaje**: `runOnceForAllItems` / `javaScript`.

- **Expresiones clave**: N/A (sin expresiones `{{…}}` en este nodo).
- **Comportamiento**: Agrupa las filas por tratamiento. Una fila sin `dentista_id` es el precio general; las demás forman `por_dentista`. Compara combinaciones de precio y tipo para calcular `varia_por_dentista`. Solo si varía genera `desde_texto`; genera `hasta_texto` únicamente cuando varía y ningún precio es de tipo `desde`. Formatea importes enteros con `$ ` y puntos de miles.
- **Salidas**: Una fila por tratamiento: `tratamiento`, `cubre_a_todos` (hay precio general), `precio_general_texto`, `tipo_general`, `por_dentista: [{ dentista, dentista_id, precio_texto, tipo }]`, `varia_por_dentista`, `desde_texto` y `hasta_texto`. Sin filas: `{ sin_precio: true, mensaje: "No hay precio cargado para ese tratamiento." }`.
- **Conexiones**:
  - Nodo(s) anterior(es): Precios del tratamiento.
  - Nodo(s) siguiente(s): N/A (hoja; devuelve al invocador).

- **Manejo de errores (configuración)**: `onError: stopWorkflow`; sin reintentos ni salida de error conectada.
- **Notas / gotchas**: El precio general habilita `cubre_a_todos`; tener precios de algunos dentistas no implica cobertura de todos. El rango se calcula sobre todas las filas del tratamiento, incluido el precio general. No escribe en la base. `settings` publicado: `availableInMCP: true`, `executionOrder: v1`; sin `errorWorkflow` configurado.
- **Historial de cambios**:
  - 2026-10-18: nota creada contra n8n-nativo; publicado = borrador, `updatedAt` `2026-10-18T17:22:32.732Z`.

