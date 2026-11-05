# Nodo 07: Esperar pestaña

- **ID en n8n**: `5b1d8d8e-8819-46eb-8ef9-443ec58336d7`
- **Workflow / archivo**: "Sincronizar pantalla de stock" (`Cycu3ROINJr965W0`).
- **Tipo**: `n8n-nodes-base.merge` (v3.2).
- **Nombre visible**: Esperar pestaña
- **Grupo funcional**: Sincronizar pantalla de stock, grupo `7-Stock`.
- **Estado**: Productivo; publicado = borrador.
- **`updatedAt` documentado**: `2026-10-22T03:22:15.017Z`.

- **Descripción**: Espera las dos entradas y devuelve los meses de Input 2. La salida consulta los movimientos antes de borrar la pestaña.
- **Rol en el sistema**: Sincroniza dos ramas: la pestaña tiene que estar creada antes de vaciarla, pero lo que sigue necesita los ítems de `Meses a sincronizar` y no la salida irregular de `Create sheet` (0, 1 o 2 ítems o un error). Sin este nodo, los nodos siguientes, que leen `$('Meses a sincronizar').item`, fallarían el día 1.
- **Credenciales**: N/A.
- **Entradas**: `Meses a sincronizar` (main, salida 0 → entrada 1); `Create sheet` (main, salida 0 → entrada 0)

## Parámetros técnicos

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "mode": "chooseBranch",
  "useDataOfInput": 2
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: No arranca hasta que llegan los dos inputs; entonces emite los datos del Input 2 (los ítems de `Meses a sincronizar`).
- **Salidas**: 1 o 2 ítems `{ consultorio_id, mes, pestana }`, a `Consultar movimientos del mes`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Meses a sincronizar` (main, salida 0 → entrada 1); `Create sheet` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - `Consultar movimientos del mes` (main, salida 0 → entrada 0).

- **Manejo de errores (configuración)**: N/A: comportamiento por defecto; un error detiene el workflow.
- **Notas / gotchas**: Depende de que `Create sheet` tenga `alwaysOutputData` (nota 06): si no sale ningún ítem por la entrada 0, el Merge se quedaría esperando. Es el parche de la ejecución 9163 del 2026-09-23 (`today's plan/control-de-stock.md`, paso 39c, nodo 6b).

## Historial de cambios

- 2026-09-23 (`today's plan/control-de-stock.md`, paso 39c): nodo creado
    (nodo 6b del diseño).
  - 2026-09-28 (L10b): nota nueva, escrita contra n8n (updatedAt
    2026-09-28T21:55:59.476Z).
- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
