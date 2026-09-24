# Nodo 11: Marcar sync exitosa1

- **ID en n8n**: `1dfc2cd7-63d2-408c-9ebc-6355e4600f0f`
- **Workflow / archivo**: "Sincronizar turno con Calendar" (`EiYAShjmkhLNSSpj`).
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Marcar sync exitosa1
- **Grupo funcional**: sincronización con Google Calendar — rama de crear/actualizar
- **Estado**: Productivo

- **Descripción**:
  Marca el resultado del sub-workflow como exitoso, tras actualizar
  correctamente el evento existente.

- **Rol en el sistema**:
  Punto de salida "éxito" de la sub-rama de actualización (ver
  `06-marcar-sync-exitosa3.md` sobre el patrón de los 4 nodos `Set` de
  éxito repartidos en el workflow).

- **Credenciales**: N/A.

- **Entradas**: ítem de `Actualizar evento` (salida de éxito).

- **Parámetros técnicos**:
  - Assignment: `sync_exitosa` = `true` (boolean).

- **Expresiones clave**: N/A.

- **Comportamiento**: agrega `sync_exitosa: true` al ítem.

- **Salidas**: `{ ..., sync_exitosa: true }`. Nodo final del workflow (sin
  conexiones salientes).

- **Conexiones**:
  - Nodo(s) anterior(es): `Actualizar evento` (salida de éxito).
  - Nodo(s) siguiente(s): `None` (nodo final).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: N/A.

- **Historial de cambios**:
  - Fecha exacta no registrada en el proyecto (workflow creado 2026-08-14):
    documentación inicial.
  - 2026-09-24: nota creada por primera vez en
    `nodos/6-Calendar/Sincronizar turno con Calendar/` (L4), verificada
    contra n8n (updatedAt 2026-09-06T20:49:08.954Z).
