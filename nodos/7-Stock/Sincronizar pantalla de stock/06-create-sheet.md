# Nodo 06: Create sheet

- **ID en n8n**: `d5189c05-43f7-4a51-b4dd-04646048c623`
- **Workflow / archivo**: "Sincronizar pantalla de stock" (`Cycu3ROINJr965W0`).
- **Tipo**: Google Sheets (`n8n-nodes-base.googleSheets`, v4.7)
- **Nombre visible**: Create sheet (en el diseño se llamaba `Crear pestaña del mes`)
- **Grupo funcional**: Historial de movimientos por mes (pestañas "Movimientos ...")
- **Estado**: Productivo

- **Descripción**:
  Crea en la planilla la pestaña `Movimientos <mes> <año>` de cada mes a
  sincronizar. Si la pestaña ya existe, Google devuelve error y se sigue.

- **Rol en el sistema**:
  Asegura que la pestaña exista antes de vaciarla y escribirla. La primera
  sincronización de cada mes la crea; el resto de las veces falla a propósito.

- **Credenciales**: "Google Sheets account - Agente Rosario" (id
  `yZzNAA4Kta6xCF1G`), Google Sheets OAuth2.

- **Entradas**: 1 o 2 ítems `{ consultorio_id, mes, pestana }` de `Meses a
  sincronizar`.

- **Parámetros técnicos**:
  - `operation`: `create` (recurso sheet).
  - `documentId`: modo `list`, valor `<SHEET_ID_STOCK>`
    ("Control de stock").
  - `title`: `={{ $json.pestana }}`; `options`: `{}`.

- **Expresiones clave**: `={{ $json.pestana }}` → nombre de la pestaña a crear.

- **Comportamiento**: crea una pestaña por ítem. Si ya existe, Google
  devuelve error y el nodo continúa igual. Lo que sale de este nodo no se usa:
  `Esperar pestaña` solo lo usa para saber que terminó.

- **Salidas**: si crea la pestaña, un ítem con los datos de la pestaña nueva;
  si ya existía, `alwaysOutputData` fuerza un ítem vacío. Va a `Esperar
  pestaña` (entrada 0, la "Input 1").

- **Conexiones**:
  - Nodo(s) anterior(es): `Meses a sincronizar`.
  - Nodo(s) siguiente(s): `Esperar pestaña` (Output 0, entrada 0).

- **Manejo de errores (configuración)**: `onError: continueRegularOutput` y
  `alwaysOutputData: true`. Sin `retryOnFail`.

- **Notas / gotchas**:
  - **Corrección del 2026-09-23 (ejec. 9163)**: con la pestaña ya creada el
    nodo termina "bien" pero sin ningún ítem, y el sub-workflow se cortaba ahí
    sin avisar; `alwaysOutputData` lo evita. Aun así, el día 1 (2 meses) puede
    salir 1 ítem (uno crea, el otro falla) o 1 ítem vacío ligado a los dos
    meses, y `.item` no sabría a qué mes corresponde: por eso existe
    `Esperar pestaña`, que descarta esta salida y deja pasar los ítems de
    `Meses a sincronizar`.
  - `alwaysOutputData` sigue siendo necesario para que a `Esperar pestaña`
    llegue algo y no se quede esperando.
  - Un error real (Google caído, credencial vencida) también se traga acá;
    lo detecta el nodo siguiente que escribe.

- **Historial de cambios**:
  - 2026-09-23 (`today's plan/control-de-stock.md`, paso 39c): nodo creado y
    corrección de `alwaysOutputData`.
  - 2026-09-28 (L10b): nota nueva, escrita contra n8n (updatedAt
    2026-09-28T21:55:59.476Z).
  - 2026-09-28: corrección post-auditoría (L11b): "Salidas" decía entrada 1; lo real es la entrada 0 ("Input 1"), como dice "Conexiones".
