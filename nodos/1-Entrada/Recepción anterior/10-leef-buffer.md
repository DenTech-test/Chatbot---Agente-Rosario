# Nodo 10: Leef buffer

- **ID en n8n**: `3408ab7a-fb0c-4929-b66a-2c698630d441`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
- **Tipo**: Redis (`n8n-nodes-base.redis`, v1)
- **Nombre visible**: Leef buffer
- **Grupo funcional**: Buffer de Redis (debounce de mensajes)
- **Estado**: Productivo

- **Descripción**:
  Lee de Redis la lista completa de mensajes acumulados durante la ventana de espera para esta conversación.

- **Rol en el sistema**:
  Es el paso que recupera todo lo que se acumuló en `Guardar en buffer` mientras corría el `Wait`, para poder decidir (en el siguiente nodo) si esta ejecución puntual es la que debe procesar el lote o si ya lo hizo otra ejecución.

- **Credenciales**:
  - `Redis account` (id `aXg4118Ge2gpTbDW`).

- **Entradas**:
  - Salida de `Wait`, que conserva los datos de `Buscar rol`; la clave se obtiene desde `Edit Fields`.
  - Viene de: `Wait`.

- **Parámetros técnicos**:
  - Operación: `get`.
  - Property name de salida: `message`.
  - Key: `={{ $('Edit Fields').first().json.conversation_id }}_buffer`.

- **Expresiones clave**:
  - `={{ $('Edit Fields').first().json.conversation_id }}_buffer` → misma key usada por `Guardar en buffer`, para leer la lista completa.

- **Comportamiento**:
  Devuelve todos los elementos acumulados en la lista Redis (array de strings JSON, uno por mensaje empujado).

- **Salidas**:
  - `message`: array de strings, cada uno un JSON serializado de un mensaje individual.
  - Va a: `Verificar debounce`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Wait` (salida 0 → entrada 0, `main`).
  - Nodo(s) siguiente(s): `Verificar debounce` (salida 0 → entrada 0, `main`).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - `Buscar rol` reemplaza el item previo: `$json.conversation_id` ya no es la fuente de la clave. Se usa `$('Edit Fields').first()` para recuperar el valor original.
  - El nombre visible tiene un typo ("Leef" en vez de "Leer") — se mantiene tal cual aparece en el canvas de n8n, no se corrige acá para no perder la trazabilidad con el ID real del nodo.

- **Historial de cambios**:
  - 2026-10-05: Clave del buffer desde `Edit Fields.first()`, para conservar la conversación tras `Buscar rol` (respuesta-rapida-dentista). Verificado en la versión publicada con `get_workflow_details` de `n8n-nativo` (igual al borrador); `updatedAt` de `n8n_list_workflows`: `2026-10-05T04:34:22.488Z`.
  - 2026-07-15: Nota creada a partir del flow.json exportado (con el ID de un workflow anterior, "Agente rosario").
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-17T16:28:05.740Z); corregido el ID en n8n y el ID de la credencial; movida a `nodos/1-Entrada/Recepción anterior/`.

## Estado y buffer

- **Key pattern**: `={{ $('Edit Fields').first().json.conversation_id }}_buffer` (misma key que `Guardar en buffer`).
- **Operación**: `get`.
- **TTL**: N/A (no aplica a una lectura).
- **Propósito del buffer/debounce**: recuperar el lote completo acumulado para decidir, en `Verificar debounce`, si esta ejecución es la que debe procesarlo.
