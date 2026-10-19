# Nodo 02: Conversaciones a archivar

- **ID en n8n**: `4cf69735-477e-40ee-a18a-b621c0dcff26`
- **Workflow / archivo**: "Limpieza - Resumir y purgar mensajes_historial" (`JdPyPr0gZHzYdD3z`)
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6, Execute Query)
- **Nombre visible**: Conversaciones a archivar
- **Grupo funcional**: forma parte de la limpieza periódica de `mensajes_historial`
- **Estado**: Productivo

- **Descripción**:
  Detecta qué conversaciones llevan más de 90 días inactivas y todavía no
  tienen un resumen generado.

- **Rol en el sistema**:
  Es el filtro que decide qué se procesa esta corrida — evita reprocesar
  conversaciones que ya fueron resumidas, y respeta la ventana de retención
  cruda de 90 días acordada con Dueño (tiempo suficiente para auditar un
  reclamo reciente sin tocar nada).

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  N/A (dispara sin datos de entrada relevantes, solo la señal del trigger)

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operation: Execute Query
  - Query:
    ```sql
    SELECT conversation_id, telefono, MAX(created_at) AS ultimo_mensaje, COUNT(*) AS cantidad_mensajes
    FROM mensajes_historial
    WHERE conversation_id NOT IN (SELECT conversation_id FROM resumenes_conversaciones)
    GROUP BY conversation_id, telefono
    HAVING MAX(created_at) < NOW() - INTERVAL '90 days';
    ```

- **Expresiones clave**:
  N/A (query estática, sin parámetros de reemplazo)

- **Comportamiento**:
  Agrupa `mensajes_historial` por conversación, excluye las que ya aparecen
  en `resumenes_conversaciones` (ya procesadas) y se queda solo con las que
  llevan más de 90 días sin mensajes nuevos. Cada fila resultante es una
  conversación a procesar esta corrida.

- **Salidas**:
  - Un item por conversación: `{ conversation_id, telefono, ultimo_mensaje, cantidad_mensajes }`.
  - Va a `Loop conversaciones`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Schedule Trigger`
  - Nodo(s) siguiente(s): `Loop conversaciones`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n)

- **Notas / gotchas**:
  El intervalo `90 days` está confirmado en producción (2026-08-10) — es un
  parámetro ajustable sin migración si el volumen de la clínica crece y hace
  falta acortar la ventana.

- **Historial de cambios**:
  - 2026-08-05: Creación del nodo, activo desde entonces.
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-08-07T15:53:11.167Z); sin cambios de contenido (solo formato del campo "Workflow / archivo").
