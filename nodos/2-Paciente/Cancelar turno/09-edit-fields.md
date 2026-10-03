# Nodo 09: Edit Fields

- **ID en n8n**: `dbd2b438-9caa-44f6-8488-c38fe9b50e19`
- **Workflow / archivo**: `"Cancelar turno"` (`PG4C3sSwatVgIMjx`)
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Edit Fields
- **Grupo funcional**: Respuesta de error al agente
- **Estado**: Productivo

- **Descripción**:
  Arma la respuesta que recibe "Cerebro del agente" cuando el turno a
  cancelar no existe, no es del cliente, o ya no está confirmado.

- **Rol en el sistema**:
  Es el mensaje de salida del sub-workflow para el caso de error.

- **Credenciales**:
  N/A

- **Entradas**:
  - Ítem vacío/sin `dentista_id` — viene de `If` (rama false). Desde el
    2026-10-02 llega de verdad (ver `02-traer-turno.md`).

- **Parámetros técnicos**:
  - Asigna `mensaje` = `"No encontré ese turno como vigente: puede que ya se haya cancelado o movido."`
    (string)
  - Asigna `cancelado` = `false` (boolean)
  - Asigna `motivo` = `"turno_no_encontrado"` (string; id del assignment:
    `motivo-turno-no-encontrado`)

- **Expresiones clave**:
  N/A (valores fijos, no expresiones)

- **Comportamiento**:
  Reemplaza el item con un objeto fijo. El `motivo` es la señal para el
  agente (regla 5 del Cerebro): no es un error ni se reintenta, el turno ya
  no está vigente; vuelve a consultar los turnos del paciente.

- **Salidas**:
  - `{ mensaje: "No encontré ese turno como vigente: puede que ya se haya cancelado o movido.",
    cancelado: false, motivo: "turno_no_encontrado" }`
  - Nodo terminal (no tiene salida conectada).

- **Conexiones**:
  - Nodo(s) anterior(es): `If` (rama false)
  - Nodo(s) siguiente(s): `None`

- **Manejo de errores (configuración)**:
  N/A

- **Notas / gotchas**:
  El mensaje no distingue entre "el turno no existe", "no es tuyo" y "ya
  estaba cancelado": todas devuelven el mismo texto.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-15T23:20:09.302Z);
    movida a `nodos/2-Paciente/Cancelar turno/`, renumerada de `04` a `09`
    (orden real del flujo); sin cambios de contenido.
  - 2026-10-02 (`Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md`): `mensaje` nuevo (antes "Ese turno ya no está disponible para cancelar.") y campo nuevo `motivo: "turno_no_encontrado"`. Revisada contra n8n (updatedAt 2026-10-02T23:55:56.868Z).
