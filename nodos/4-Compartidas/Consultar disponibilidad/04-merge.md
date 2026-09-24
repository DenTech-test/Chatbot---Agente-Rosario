# Nodo 04: Merge

- **ID en n8n**: `4d348453-4ffe-45f2-ae4a-0ac42db1da34`
- **Workflow / archivo**: "Consultar disponibilidad" (`O0HPAy2gzbT3uveh`).
- **Tipo**: Merge (`n8n-nodes-base.merge`, v3.2)
- **Nombre visible**: Merge
- **Grupo funcional**: consulta de disponibilidad
- **Estado**: Productivo

- **Descripción**:
  Une en un solo punto de ejecución las dos ramas paralelas (`Turnos
  ocupados del día` y `Duración del tratamiento`) antes de pasar a
  `Calcular slots libres`.

- **Rol en el sistema**:
  No combina datos campo a campo — su función real es sincronizar: asegurar
  que ambas queries terminaron antes de que corra el nodo de cálculo, que
  necesita los resultados de las dos.

- **Credenciales**: N/A.

- **Entradas**:
  - Input 0: salida de `Turnos ocupados del día`.
  - Input 1: salida de `Duración del tratamiento`.

- **Parámetros técnicos**:
  - Mode: Combine.
  - Combine By: Combine By Position.
  - Options → Include Unpaired Items: true.

- **Expresiones clave**: N/A.

- **Comportamiento**:
  Con `combineByPosition` e `includeUnpaired: true`, el resultado combinado
  de este nodo no se usa directamente — `Calcular slots libres` vuelve a
  leer los datos originales por nombre de nodo (`$('Turnos ocupados del
  día')`, `$('Duración del tratamiento')`) en vez de depender del output de
  `Merge`. El Merge acá cumple un rol de barrera de sincronización, no de
  fuente de datos.

- **Salidas**: va a `Calcular slots libres`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Turnos ocupados del día` (input 0), `Duración del
    tratamiento` (input 1).
  - Nodo(s) siguiente(s): `Calcular slots libres`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  Si `Turnos ocupados del día` no devuelve filas (día sin turnos ocupados),
  `includeUnpaired: true` evita que el Merge se "trabe" esperando un par —
  deja pasar igual el resultado de `Duración del tratamiento`.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial en
    `Archivo/Consultar disponibilidad/nodes/04-merge.md`.
  - 2026-09-24: nota escrita en `nodos/4-Compartidas/Consultar disponibilidad/`
    (estructura nueva del L4), sin cambios de comportamiento respecto al
    borrador archivado. Verificada contra n8n (updatedAt
    2026-08-23T17:02:46.951Z).
