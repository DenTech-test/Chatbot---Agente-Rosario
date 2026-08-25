# Nodo 09: Wait

- **ID en n8n**: `49864d02-5bc0-4d51-9f4f-9dc7ccbb835a`
- **Workflow / archivo**: `flows/flow.json` (Agente rosario)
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
  - Amount: 10 (segundos, por default de n8n cuando no se especifica unidad distinta).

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
  - Cada mensaje que llega dentro de esos 10 segundos dispara su propia ejecución del workflow completo (incluyendo su propio `Wait`), y todas terminan intentando leer/procesar el mismo buffer — el nodo `Verificar debounce` (12) es el que evita que se procese más de una vez el mismo lote, comparando `source_id` contra el último mensaje guardado.
  - Si se necesita ajustar la ventana de debounce, este es el único lugar donde cambiar el tiempo.

- **Historial de cambios**:
  - 2026-07-15: Nota creada a partir del flow.json exportado.
