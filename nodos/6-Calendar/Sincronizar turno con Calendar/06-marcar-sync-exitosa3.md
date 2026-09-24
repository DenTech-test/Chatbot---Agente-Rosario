# Nodo 06: Marcar sync exitosa3

- **ID en n8n**: `06d2f197-0975-48e7-994f-9d3ddc077a8f`
- **Workflow / archivo**: "Sincronizar turno con Calendar" (`EiYAShjmkhLNSSpj`).
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Marcar sync exitosa3
- **Grupo funcional**: sincronización con Google Calendar — rama de borrado
- **Estado**: Productivo

- **Descripción**:
  Marca el resultado del sub-workflow como exitoso, tras borrar
  correctamente el evento de Calendar.

- **Rol en el sistema**:
  Es uno de los 4 puntos de salida "éxito" del sub-workflow (junto con
  `Marcar sync exitosa`, `Marcar sync exitosa1` y `Marcar sync exitosa2`) —
  cada rama del árbol de decisión que termina bien escribe `sync_exitosa:
  true` de forma independiente, en vez de converger a un único nodo de
  éxito.

- **Credenciales**: N/A.

- **Entradas**: ítem de `Borrar turno en Google Calendar` (salida de
  éxito).

- **Parámetros técnicos**:
  - Assignment: `sync_exitosa` = `true` (boolean).

- **Expresiones clave**: N/A.

- **Comportamiento**: agrega `sync_exitosa: true` al ítem.

- **Salidas**: `{ ..., sync_exitosa: true }`. Nodo final del workflow (sin
  conexiones salientes).

- **Conexiones**:
  - Nodo(s) anterior(es): `Borrar turno en Google Calendar` (salida de
    éxito).
  - Nodo(s) siguiente(s): `None` (nodo final).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  El sufijo numérico `3` en el nombre visible viene de que n8n autogenera
  nombres únicos cuando se copian/pegan nodos `Set` iguales — no tiene
  significado propio (ver también `Marcar sync exitosa1` y `Marcar sync
  exitosa2`).

- **Historial de cambios**:
  - Fecha exacta no registrada en el proyecto (workflow creado 2026-08-14):
    documentación inicial.
  - 2026-09-24: nota creada por primera vez en
    `nodos/6-Calendar/Sincronizar turno con Calendar/` (L4), verificada
    contra n8n (updatedAt 2026-09-06T20:49:08.954Z).
