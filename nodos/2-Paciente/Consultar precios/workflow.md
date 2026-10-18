# Workflow: Consultar precios

- **ID del workflow**: `8zsPQItpmQqBjxc6`
- **Grupo**: `2-Paciente`
- **Estado**: Productivo (publicado)
- **`updatedAt` documentado**: 2026-10-18T17:22:32.732Z

## Propósito

Consulta los precios cargados de un tratamiento o de todos y devuelve importes ya escritos para que el Cerebro responda sin calcular ni inventar cifras.

## Quién lo llama

| Workflow que lo llama (ID) | Nodo que lo llama | Tipo (Execute Workflow / toolWorkflow) |
|---|---|---|
| Cerebro del agente (`5ap95dap1xBGUVTw`) | `Call 'Consultar precios'` | toolWorkflow |

## Entrada (trigger)

- `tratamiento_id` (number). `0` consulta todos los tratamientos; un ID concreto filtra ese tratamiento. La query convierte un valor ausente o nulo en `0`.
- Descripción literal de la tool:

```text
Devuelve el precio de un tratamiento con la plata ya escrita: el precio general (precio_general_texto, tipo_general), el de cada dentista que cobra distinto (por_dentista, con su tipo), si cubre a todos los dentistas (cubre_a_todos) y, si varía, el rango (desde_texto, hasta_texto). Con tratamiento_id 0 devuelve todos. Si no hay precio cargado devuelve sin_precio: true. Usar solo cuando el paciente pregunta cuánto sale algo.
```

- Expresión literal del input:

```text
={{ $fromAI('tratamiento_id', 'tratamiento_id de la tabla de tratamientos; 0 si pide la lista entera de precios', 'number') }}
```

- Contrato de la llamada: `nodos/2-Paciente/Cerebro del agente/40-call-consultar-precios.md`.

## Nodos, en orden

### 1. When Executed by Another Workflow — `n8n-nodes-base.executeWorkflowTrigger`, v1.2 — ID `6a38ef8d-b683-4ce3-9e2d-44d12b69bf92`
- **Qué hace**: Recibe el ID numérico del tratamiento desde la tool del Cerebro.
- **Parámetros / query / expresiones**:

```json
{
  "inputSource": "workflowInputs",
  "workflowInputs": {
    "values": [
      {
        "name": "tratamiento_id",
        "type": "number"
      }
    ]
  }
}
```

- **Credencial**: N/A.
- **Manejo de errores**: N/A (por defecto, detiene ante error).
- **Nota de nodo**: `01-when-executed-by-another-workflow.md`.

### 2. Precios del tratamiento — `n8n-nodes-base.postgres`, v2.6 — ID `db8fd2cf-dccf-440b-8c13-9a4effc1be12`
- **Qué hace**: Lee precios, tratamiento y dentista; devuelve los IDs y el precio como enteros.
- **Parámetros / query / expresiones**:

```json
{
  "operation": "executeQuery",
  "query": "SELECT p.tratamiento_id::int AS tratamiento_id,\n       tr.nombre             AS tratamiento,\n       p.dentista_id::int    AS dentista_id,\n       d.nombre              AS dentista,\n       p.precio::int         AS precio,\n       p.tipo\nFROM precios_tratamientos p\nJOIN tratamientos tr ON tr.id = p.tratamiento_id\nLEFT JOIN clientes d ON d.id = p.dentista_id\nWHERE ($1::int = 0 OR p.tratamiento_id = $1::int)\nORDER BY tr.id, d.nombre NULLS FIRST",
  "options": {
    "queryReplacement": "={{ $json.tratamiento_id ?? 0 }}"
  }
}
```

- **Credencial**: `Postgres account` (id `BxgCJtUlvqAcshZQ`).
- **Manejo de errores**: `alwaysOutputData: true`, `onError: stopWorkflow`, `retryOnFail: true`, `maxTries: 3`, `waitBetweenTries: 3000` (3 intentos en total; 3 s entre intentos). Sin salida de error conectada.
- **Nota de nodo**: `02-precios-del-tratamiento.md`.

### 3. Armar precios — `n8n-nodes-base.code`, v2 — ID `4b34c8c1-c34c-4fea-8950-548c38afcc77`
- **Qué hace**: Arma una respuesta por tratamiento y una respuesta explícita cuando no hay precios.
- **Parámetros / query / expresiones**:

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

- **Credencial**: N/A.
- **Manejo de errores**: `onError: stopWorkflow`; sin reintentos ni salida de error conectada.
- **Nota de nodo**: `03-armar-precios.md`.

## Conexiones

1. `When Executed by Another Workflow` → `Precios del tratamiento`: output `main` 0 → input `main` 0.
2. `Precios del tratamiento` → `Armar precios`: output `main` 0 → input `main` 0.

## Salida

Una fila por tratamiento: `tratamiento`, `cubre_a_todos` (hay precio general), `precio_general_texto`, `tipo_general`, `por_dentista: [{ dentista, dentista_id, precio_texto, tipo }]`, `varia_por_dentista`, `desde_texto` y `hasta_texto`. Sin filas: `{ sin_precio: true, mensaje: "No hay precio cargado para ese tratamiento." }`.

Con 0 filas, `alwaysOutputData: true` de Postgres entrega un ítem vacío. `Armar precios` lo filtra y devuelve `sin_precio`: el sub-workflow responde también sin precios.

## Notas / gotchas

Agrupa las filas por tratamiento. Una fila sin `dentista_id` es el precio general; las demás forman `por_dentista`. Compara combinaciones de precio y tipo para calcular `varia_por_dentista`. Solo si varía genera `desde_texto`; genera `hasta_texto` únicamente cuando varía y ningún precio es de tipo `desde`. Formatea importes enteros con `$ ` y puntos de miles.

El precio general habilita `cubre_a_todos`; tener precios de algunos dentistas no implica cobertura de todos. El rango se calcula sobre todas las filas del tratamiento, incluido el precio general. No escribe en la base. `settings` publicado: `availableInMCP: true`, `executionOrder: v1`; sin `errorWorkflow` configurado.

El prompt v40 del Cerebro solo consulta precios cuando el paciente los pide. Elige el precio del dentista cuando corresponde; si falta, puede usar el general si cubre a todos. Sin dentista elegido usa el precio común o el rango. Precios faltantes, descuentos, obras sociales, cuotas y presupuestos particulares se derivan con el pipeline 5.

## Historial de cambios

- 2026-10-18: workflow nuevo publicado, documentado completo contra n8n-nativo (publicado = borrador; versión `9f91e4eb-f748-438e-b8d4-e1d8ee491454`). 3 nodos y 2 conexiones verificados. Incluye retry de `Precios del tratamiento`: 3 intentos / 3 s.

