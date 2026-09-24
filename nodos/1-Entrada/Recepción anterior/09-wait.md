# Nodo 09: Wait

- **ID en n8n**: `b6fa810d-42b3-4f3e-b12b-0e82acb8d0bd`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
- **Tipo**: Wait (`n8n-nodes-base.wait`, v1.1)
- **Nombre visible**: Wait
- **Grupo funcional**: Buffer de Redis (debounce de mensajes)
- **Estado**: Productivo

- **Descripción**:
  Pausa la ejecución 10 segundos antes de leer el buffer, dando tiempo a que lleguen mensajes adicionales del mismo cliente.

- **Rol en el sistema**:
  Es la ventana de tiempo del debounce: si el cliente manda varios mensajes seguidos (ej. varios audios o varias líneas de texto separadas), cada ejecución individual espera este tiempo antes de intentar procesar el buffer completo como uno solo.

- **Credenciales**: N/A.

- **Entradas**:
  - Resultado del push a Redis (no se usa el dato en sí, solo dispara la espera).
  - Viene de: `Guardar en buffer`.

- **Parámetros técnicos**:
  - Amount: `10` (segundos, por default de n8n cuando no se especifica unidad distinta).
  - `webhookId` interno de reanudación (autogenerado por n8n para este tipo de nodo, `8a99e420-a05e-4f20-a0d8-fa669690a66a`): no es un dato de negocio, no requiere configuración manual.

- **Expresiones clave**: N/A.

- **Comportamiento**:
  Simplemente detiene la ejecución del workflow por el tiempo configurado y continúa.

- **Salidas**:
  - Mismo dato de entrada, sin modificar.
  - Va a: `Leef buffer`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Guardar en buffer`.
  - Nodo(s) siguiente(s): `Leef buffer`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Cada mensaje que llega dentro de esos 10 segundos dispara su propia ejecución del workflow completo (incluyendo su propio `Wait`), y todas terminan intentando leer/procesar el mismo buffer — el nodo `Verificar debounce` (11) es el que evita que se procese más de una vez el mismo lote, comparando `source_id` contra el último mensaje guardado.
  - Si se necesita ajustar la ventana de debounce, este es el único lugar donde cambiar el tiempo.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado (con el ID de un workflow anterior, "Agente rosario").
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-17T16:28:05.740Z); corregido el ID en n8n; movida a `nodos/1-Entrada/Recepción anterior/`.
