# Nodo 02: Precios del tratamiento

- **ID en n8n**: `db8fd2cf-dccf-440b-8c13-9a4effc1be12`
- **Workflow / archivo**: "Consultar precios" (`8zsPQItpmQqBjxc6`).
- **Tipo**: `n8n-nodes-base.postgres`, v2.6.
- **Nombre visible**: Precios del tratamiento
- **Grupo funcional**: 2-Paciente — consulta de precios.
- **Estado**: Productivo (publicado).
- **Descripción**: Lee precios, tratamiento y dentista; devuelve los IDs y el precio como enteros.
- **Rol en el sistema**: Obtiene los precios reales desde la base sin depender de la memoria del agente.
- **Credenciales**: `Postgres account` (id `BxgCJtUlvqAcshZQ`), servicio Postgres.
- **Entradas**: `{ tratamiento_id: number }` desde `When Executed by Another Workflow`.
- **Parámetros técnicos**:

```json
{
  "operation": "executeQuery",
  "query": "SELECT p.tratamiento_id::int AS tratamiento_id,\n       tr.nombre             AS tratamiento,\n       p.dentista_id::int    AS dentista_id,\n       d.nombre              AS dentista,\n       p.precio::int         AS precio,\n       p.tipo\nFROM precios_tratamientos p\nJOIN tratamientos tr ON tr.id = p.tratamiento_id\nLEFT JOIN clientes d ON d.id = p.dentista_id\nWHERE ($1::int = 0 OR p.tratamiento_id = $1::int)\nORDER BY tr.id, d.nombre NULLS FIRST",
  "options": {
    "queryReplacement": "={{ $json.tratamiento_id ?? 0 }}"
  }
}
```


- **Expresiones clave**: `={{ $json.tratamiento_id ?? 0 }}` → usa 0 si falta el ID o es nulo.
- **Comportamiento**: Consulta `precios_tratamientos`, hace JOIN con `tratamientos` y LEFT JOIN con `clientes`. Filtra por ID salvo con 0; ordena por tratamiento y nombre de dentista, primero el general.
- **Salidas**: Filas con `tratamiento_id`, `tratamiento`, `dentista_id` (nullable), `dentista` (nullable), `precio` y `tipo` hacia `Armar precios`. Con 0 filas emite un ítem vacío por `alwaysOutputData: true`.
- **Conexiones**:
  - Nodo(s) anterior(es): When Executed by Another Workflow.
  - Nodo(s) siguiente(s): Armar precios.
  - `Precios del tratamiento` → `Armar precios`, output `main` 0 → input `main` 0.

- **Manejo de errores (configuración)**: `alwaysOutputData: true`, `onError: stopWorkflow`, `retryOnFail: true`, `maxTries: 3`, `waitBetweenTries: 3000` (3 intentos en total; 3 s entre intentos). Sin salida de error conectada.
- **Notas / gotchas**: Con 0 filas el flujo sigue a `Armar precios`; allí se convierte el ítem vacío en `sin_precio`. Los reintentos son de una lectura y no duplican escrituras.
- **Historial de cambios**:
  - 2026-10-18: nota creada contra n8n-nativo; publicado = borrador, `updatedAt` `2026-10-18T17:22:32.732Z`.

