# Nodo 04: Edit Fields

- **ID en n8n**: `dbd2b438-9caa-44f6-8488-c38fe9b50e19`
- **Workflow / archivo**: `Cancelar turno.json`
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Edit Fields
- **Grupo funcional**: forma parte del flujo Calendario — respuesta de error al agente
- **Estado**: Productivo

- **Descripción**:
  Arma la respuesta que recibe "Cerebro del agente" cuando el turno a
  cancelar no existe, no es del cliente, o ya no está confirmado.

- **Rol en el sistema**:
  Es el mensaje de salida del sub-workflow para el caso de error — el agente
  lo usa para informarle al cliente que no se pudo cancelar.

- **Credenciales**:
  N/A

- **Entradas**:
  - Item vacío/sin `dentista_id` — viene de `If` (rama false).

- **Parámetros técnicos**:
  - Asigna `mensaje` = `"Ese turno ya no está disponible para cancelar."` (string)

- **Expresiones clave**:
  N/A (valor fijo, no expresión)

- **Comportamiento**:
  Reemplaza el item con un objeto fijo de error.

- **Salidas**:
  - `{ mensaje: "Ese turno ya no está disponible para cancelar." }`
  - Nodo terminal (no tiene salida conectada).

- **Conexiones**:
  - Nodo(s) anterior(es): `If` (rama false)
  - Nodo(s) siguiente(s): None (fin del sub-workflow en esta rama)

- **Manejo de errores (configuración)**:
  N/A

- **Notas / gotchas**:
  El mensaje es genérico: no distingue entre "el turno no existe", "no es
  tuyo" y "ya estaba cancelado" — todas esas situaciones devuelven el mismo
  texto.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
