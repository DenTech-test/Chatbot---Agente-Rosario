# Nodo 17: Marcar sync fallida

- **ID en n8n**: `1b867c65-6046-46b7-a408-9f4972300b67`
- **Workflow / archivo**: "Sincronizar turno con Calendar" (`EiYAShjmkhLNSSpj`).
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Marcar sync fallida
- **Grupo funcional**: sincronización con Google Calendar — creación de evento
- **Estado**: Productivo

- **Descripción**:
  Marca el resultado del sub-workflow como fallido cuando la creación del
  evento nuevo también falló — el último punto de fallo posible del
  sub-workflow.

- **Rol en el sistema**:
  Es el fondo del pozo: si llegó acá, ni actualizar (o no había nada que
  actualizar) ni crear el evento funcionaron. El llamador (Agendar/
  Reagendar/Cancelar turno) recibe `sync_exitosa: false` y decide qué
  hacer (rollback, marcar el turno con error, avisar por Telegram, según
  el flujo).

- **Credenciales**: N/A.

- **Entradas**: ítem de `Crear turno en Google Calendar1` (salida de
  error).

- **Parámetros técnicos**:
  - Assignment: `sync_exitosa` = `false` (boolean).

- **Expresiones clave**: N/A.

- **Comportamiento**: agrega `sync_exitosa: false` al ítem.

- **Salidas**: `{ ..., sync_exitosa: false }`. Nodo final del workflow —
  sin conexiones salientes (`connections` lo declara explícitamente con un
  array vacío, no solo ausente).

- **Conexiones**:
  - Nodo(s) anterior(es): `Crear turno en Google Calendar1` (salida de
    error).
  - Nodo(s) siguiente(s): `None` (nodo final).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  A diferencia de `Marcar borrado fallido` (nodo 07), este nodo no agrega
  un campo `motivo` — solo `sync_exitosa: false`. Quien llama a este
  sub-workflow y llega a este caso no recibe un texto explicativo del
  motivo del fallo, solo el boolean.

- **Historial de cambios**:
  - Fecha exacta no registrada en el proyecto (workflow creado 2026-08-14):
    documentación inicial.
  - 2026-09-24: nota creada por primera vez en
    `nodos/6-Calendar/Sincronizar turno con Calendar/` (L4), verificada
    contra n8n (updatedAt 2026-09-06T20:49:08.954Z).
