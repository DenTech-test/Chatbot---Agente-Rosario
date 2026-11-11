# Nodo 18: Edit Fields

- **ID en n8n**: `378d06cb-729a-48e8-97b8-bcc8cf27f8a4`
- **Workflow / archivo**: `"Reagendar turno"` (`ffX2QZ5G98mx0J4U`)
- **Tipo**: Set (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Edit Fields
- **Grupo funcional**: Validación de titularidad del turno — respuesta de error
- **Estado**: Productivo

- **Descripción**:
  Arma una respuesta fija de error para cuando el turno a reagendar no
  existe, no está confirmado, o no pertenece al cliente.

- **Rol en el sistema**:
  Es el nodo terminal de la rama de error de `If: ¿turno existe?` — le da
  al agente un mensaje concreto para comunicarle al cliente.

- **Credenciales**:
  N/A

- **Entradas**:
  - Ítem vacío/sin `dentista_id` (rama false de `If: ¿turno existe?`).
    Desde el 2026-10-02 llega de verdad (ver `02-traer-turno.md`).

- **Parámetros técnicos**:
  - Assignments:
    - `mensaje` (string) = `"No encontré ese turno como vigente: puede que ya se haya cancelado o movido."`
    - `disponible` (boolean) = `false`
    - `motivo` (string) = `"turno_no_encontrado"` (id del assignment:
      `motivo-turno-no-encontrado`)

- **Expresiones clave**:
  N/A (valor fijo, no expresión)

- **Comportamiento**:
  Reemplaza el item de entrada con los tres campos fijos. `disponible: false`
  se parece al resultado de "el horario ya no está disponible" (que el
  prompt manda a resolver ofreciendo otro horario), por eso se suma `motivo`:
  es la señal inequívoca para el agente (regla 5 del Cerebro) de que el
  turno ya no está vigente y no hay que ofrecer otro horario, sino volver a
  consultar los turnos del paciente.

- **Salidas**:
  - `{ mensaje: "No encontré ese turno como vigente: puede que ya se haya cancelado o movido.",
    disponible: false, motivo: "turno_no_encontrado" }`.
  - Nodo terminal (sin conexiones salientes).

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿turno existe?` (rama false)
  - Nodo(s) siguiente(s): `None`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n).

- **Notas / gotchas**:
  La documentación archivada solo registraba el campo `mensaje` en este
  nodo; el nodo real en n8n también asigna `disponible = false`.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial (solo campo `mensaje` registrado).
  - 2026-09-24: Nota reescrita contra n8n (updatedAt 2026-08-16T21:06:56.442Z);
    movida a `nodos/2-Paciente/Reagendar turno/`, renumerada de `04` a
    `18` (orden real del flujo); agregado el campo `disponible` que
    faltaba en la nota vieja.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:02.827Z); sin cambios.
  - 2026-10-02 (`Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md`): `mensaje` nuevo (antes "Ese turno ya no está disponible para reagendar.") y campo nuevo `motivo: "turno_no_encontrado"`. Revisada contra n8n (updatedAt 2026-10-02T23:55:58.008Z).
  - 2026-11-11: revisada contra n8n (`updatedAt` `2026-10-28T02:48:35.015Z`, versión publicada `5efcb4f5-d7d0-43d0-81f9-2763fbc2aa5c` = borrador); sin cambios.
