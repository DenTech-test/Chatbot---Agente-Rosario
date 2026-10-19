# Nodo 08b: Buscar rol

- **ID en n8n**: `12502659-8ffc-4256-b511-e81984d501f0`
- **Workflow / archivo**: "Recepción anterior" (`v0AU0ExcDt4flZK9`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6).
- **Nombre visible**: Buscar rol
- **Grupo funcional**: Buffer y selección de la duración del debounce
- **Estado**: Productivo

- **Descripción**:
  Consulta el rol del remitente por su número de teléfono antes de la espera.

- **Rol en el sistema**:
  Permite que `Wait` espere 6 segundos para un dentista y 10 para el resto, sin consumir tokens del agente.

- **Credenciales**:
  - Postgres: `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**:
  - Recibe la salida de `Guardar en buffer`; el teléfono se lee desde `Edit Fields`, campo `Número de teléfono` (valor de ejemplo: `<tel-redactado>`).

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - `operation`: `executeQuery`.
  - `query`:

    ```sql
    SELECT rol FROM clientes WHERE numero = $1 LIMIT 1
    ```

  - `options.queryReplacement`:

    ```javascript
    ={{ $('Edit Fields').first().json['Número de teléfono'] }}
    ```

  - `alwaysOutputData`: `true`.
  - `onError`: `continueRegularOutput`.

- **Expresiones clave**:
  - `={{ $('Edit Fields').first().json['Número de teléfono'] }}` → parámetro `$1` de la consulta, tomado del mensaje original.

- **Comportamiento**:
  Devuelve como máximo una fila con `rol`. Con 0 filas, `alwaysOutputData: true` entrega un item vacío y permite que `Wait` continúe con 10 segundos.

- **Salidas**:
  - Una fila `{ rol }` si encuentra el número; `{}` si no encuentra filas.
  - Va a `Wait` por la salida principal 0.

- **Conexiones**:
  - `Guardar en buffer` salida 0 → `Buscar rol` entrada 0 (`main`).
  - `Buscar rol` salida 0 → `Wait` entrada 0 (`main`).

- **Manejo de errores (configuración)**:
  - `onError: continueRegularOutput`; sin reintentos configurados ni rama de error separada. Si falla la consulta, continúa por la salida principal; sin `rol: dentista`, `Wait` espera 10 segundos.

- **Notas / gotchas**:
  - Su salida reemplaza los datos que venían del buffer: `Leef buffer` debe obtener `conversation_id` desde `$('Edit Fields').first()`, no desde `$json`.
  - La comparación de `Wait` es exacta: solo `rol === 'dentista'` reduce la espera.
  - Numeración `08b` para insertar esta nota sin renumerar las existentes.

- **Historial de cambios**:
  - 2026-10-05: nodo nuevo de `respuesta-rapida-dentista`, documentado contra `get_workflow_details` de `n8n-nativo`; publicado igual al borrador (`509ac926-1672-4249-b45d-ad4127cf264f`). `updatedAt` de `n8n_list_workflows`: `2026-10-05T04:34:22.488Z`.
