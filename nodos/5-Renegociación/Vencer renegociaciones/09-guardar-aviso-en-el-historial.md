# Nodo 09: Guardar aviso en el historial

- **ID en n8n**: `7d3a4c0c-cb63-49bd-8259-38d44e36b221`
- **Workflow / archivo**: "Vencer renegociaciones" (`Lrwhqj6rgUkI7zDc`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.7, `executeQuery`)
- **Nombre visible**: Guardar aviso en el historial
- **Grupo funcional**: Barrido de mantenimiento (`renegociacion-vencida.md`, Parte A)
- **Estado**: Productivo.

- **Descripción**:
  Guarda el mensaje de cierre en `mensajes_historial`, con `rol = 'assistant'` — mismo patrón que "Insertar mensaje assistant" en "Renegociación de turno" (nota 11).

- **Rol en el sistema**:
  Mantiene `mensajes_historial` como historial completo de texto del sistema, consistente con el resto del proyecto, aunque este mensaje no lo haya generado un `AI Agent`.

- **Credenciales**: `Postgres account` (`BxgCJtUlvqAcshZQ`).

- **Entradas**: `{ ..., mensajeCierre }` de `Avisar al paciente`.

- **Parámetros técnicos**:
  - Operation: `executeQuery`.
  - Query:
    ```sql
    INSERT INTO mensajes_historial (conversation_id, telefono, rol, contenido)
    VALUES ($1, $2, 'assistant', $3)
    ```
  - Query Replacement:
    ```
    ={{ [$('Renegociaciones a vencer').item.json.conversation_id, $('Renegociaciones a vencer').item.json.paciente_telefono, $('Preparar mensaje de cierre').item.json.mensajeCierre] }}
    ```

- **Expresiones clave**:
  - `$('Preparar mensaje de cierre').item.json.mensajeCierre` → el mismo texto exacto que se mandó por WhatsApp en el nodo anterior, no una segunda copia de la expresión (ver nota 07).

- **Comportamiento**: Un INSERT por cada renegociación vencida avisada por WhatsApp.

- **Salidas**: no se consume → vuelta a `Loop Over Items`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Avisar al paciente`.
  - Nodo(s) siguiente(s): `Loop Over Items` (vuelta).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: N/A.

- **Historial de cambios**:
  - 2026-09-08 (`renegociacion-vencida.md`, Parte A): nodo creado.
  - 2026-09-24: primera documentación (L7).
