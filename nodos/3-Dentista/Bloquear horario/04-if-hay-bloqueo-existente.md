# Nodo 04: If: ¿Hay bloqueo existente?

- **ID en n8n**: `84bfaaa3-b437-4964-960c-9e621450c80e`
- **Workflow / archivo**: "Bloquear horario" (`pysarHA4RAN2DVit`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: If: ¿Hay bloqueo existente?
- **Grupo funcional**: Enrutamiento entre "ya estaba todo bloqueado" e "insertar lo que falta"
- **Estado**: Productivo

- **Descripción**:
  Decide, en base al resultado de `Calcular tramos sin cubrir`, si el rango
  pedido ya estaba completamente bloqueado (`ya_bloqueado: true`, no hay
  nada nuevo que insertar) o si falta cubrir al menos un tramo.

- **Rol en el sistema**:
  Es la bifurcación que evita insertar filas duplicadas cuando el dentista
  pide bloquear un rango que, total o parcialmente, ya estaba bloqueado de
  antes.

- **Credenciales**: N/A.

- **Entradas**: ítems de `Calcular tramos sin cubrir` (con `ya_bloqueado:
  true`, o sin ese campo si son tramos a insertar).

- **Parámetros técnicos**:
  - Condición: `{{ $json.ya_bloqueado === true }}` (boolean, `is true`).

- **Expresiones clave**:
  - `{{ $json.ya_bloqueado === true }}` → solo es `true` en los ítems que
    "Calcular tramos sin cubrir" devolvió cuando no quedó ningún tramo sin
    cubrir.

- **Comportamiento**: Si `ya_bloqueado` es `true`, toma la rama `true`
  (corto circuito, sin insertar nada); si no, toma la rama `false` (hay que
  insertar los tramos que llegaron).

- **Salidas**: mismo ítem que recibió, sin transformarlo.

- **Conexiones**:
  - Nodo(s) anterior(es): `Calcular tramos sin cubrir`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (true) | `$json.ya_bloqueado === true` | `Bloqueo ya existente` |
    | Output 1 (false) | cualquier otro caso (tramos a insertar) | `Insertar bloqueo` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **Este nodo ya existía antes del rediseño de cobertura parcial** (ver
    `02-chequear-bloqueo-existente.md`) — lo que cambió con
    `plan maestro de mejora/cobertura-parcial-bloqueo.md` (paso 2b) fue
    exclusivamente su condición, para leer el `ya_bloqueado` que ahora
    calcula `Calcular tramos sin cubrir` en vez del criterio anterior (no
    documentado en ningún plan del repo). Las dos ramas de destino
    (`Bloqueo ya existente` / `Insertar bloqueo`) se mantuvieron sin
    cambios (confirmado explícitamente por el paso 2c del plan).

- **Historial de cambios**:
  - 2026-09-0x (fecha exacta no registrada en ningún plan del repo; ya
    activo el 2026-09-05 según `Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md`): nodo
    creado como parte del diseño original, sin nota propia hasta este lote.
  - 2026-09-2x (`plan maestro de mejora/cobertura-parcial-bloqueo.md`, paso
    2b): condición cambiada a `{{ $json.ya_bloqueado === true }}`.
  - 2026-09-24 (L5): nota nueva, escrita contra n8n (updatedAt
    2026-09-11T23:19:35.699Z).
