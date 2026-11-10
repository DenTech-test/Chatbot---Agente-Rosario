# Nodo 02: Turnos afectados

- **ID en n8n**: `320335fc-b93b-4cb2-b95d-b129724ea91c`
- **Workflow / archivo**: "Detectar turnos afectados" (`QQNHlE4sFH5Lt74l`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6, `executeQuery`)
- **Nombre visible**: Turnos afectados
- **Grupo funcional**: Detección de solapamiento (Fase 3)
- **Estado**: Productivo.

- **Descripción**:
  Query que encuentra los turnos confirmados que quedan pisados por el rango recién bloqueado, para el mismo dentista y día.

- **Rol en el sistema**:
  Es el chequeo central de toda la Fase 3 — si esta query devuelve 0 filas, no se manda ningún mensaje ni se crea ninguna fila de renegociación (el resto del workflow simplemente no tiene items que procesar).

- **Credenciales**: `Postgres account` (Postgres).

- **Entradas**: `{ dentista_id, fecha, hora_inicio, hora_fin, motivo, account_id }`, de `When Executed by Another Workflow`.

**Fuente**: `n8n-nativo.get_workflow_details`, versión publicada `984476e3-d2c7-45c9-9bcf-735cf8716f0d`; `updatedAt: 2026-11-09T17:36:20.415Z`; leído el 2026-11-09. Publicado = borrador.

- **Parámetros técnicos**:

- Reintento: 3 intentos, 3000 ms entre intentos.

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$json.dentista_id, $json.fecha, $json.hora_inicio, $json.hora_fin] }}"
  }
}
```

**`query` literal:**

```sql
SELECT t.id AS turno_id, t.cliente_id, t.tratamiento_id, t.hora_inicio, t.hora_fin,
       c.numero AS telefono, c.nombre AS nombre_paciente,
       c.idioma AS idioma,
       tr.nombre AS tratamiento
FROM turnos t
JOIN clientes c ON c.id = t.cliente_id
JOIN tratamientos tr ON tr.id = t.tratamiento_id
WHERE t.dentista_id = $1
  AND t.fecha = $2
  AND t.estado = 'confirmado'
  AND t.hora_inicio < $4
  AND t.hora_fin > $3
  AND NOT EXISTS (SELECT 1 FROM renegociaciones_activas r
                  WHERE r.turno_id = t.id AND r.estado = 'pendiente')
```

- **Expresiones clave**:

**`options.queryReplacement`**:

```text
={{ [$json.dentista_id, $json.fecha, $json.hora_inicio, $json.hora_fin] }}
```

- **Comportamiento**: Devuelve una fila por cada turno confirmado que se solapa con el bloqueo, incluyendo `tratamiento_id` (necesario más adelante para que "Renegociación de turno" pueda llamar a "Consultar disponibilidad" sin inventar el dato — agregado en el paso 7 del plan tras un bug real).

La consulta agrega el idioma del paciente y la llamada lo pasa desde Turnos afectados. La semilla [SISTEMA] sigue en español: Renegociación decide el idioma de respuesta.

- **Salidas**: `{ turno_id, cliente_id, tratamiento_id, hora_inicio, hora_fin, telefono, nombre_paciente, tratamiento }` (0 o más filas).

- **Conexiones**:
  - Nodo(s) anterior(es): `When Executed by Another Workflow`.
  - Nodo(s) siguiente(s): `Loop Over Items`.

- **Manejo de errores (configuración)**: N/A (comportamiento por defecto de n8n).

- **Notas / gotchas**:
  - **Por qué NOT EXISTS (decisión 3 de turnos-antes-de-salida)**: un turno que cruza dos bloqueos y ya tiene renegociación pendiente no recibe un segundo aviso que confunda al paciente. Al excluirlo antes del loop, el INSERT ya no choca con el índice único parcial de pendientes en el caso secuencial. ON CONFLICT DO NOTHING dejaría un ítem vacío que podría seguir por Chatwoot y la llamada al agente.
  - **Riesgo aceptado**: si dos bloqueos del mismo dentista y día corren en el mismo segundo, ambas consultas pueden pasar antes de insertar y el segundo INSERT aún puede fallar. No hay candado; se acepta porque requiere dos bloqueos superpuestos casi simultáneos y Telegram muestra el error. El caso habitual, uno después del otro, queda cubierto.
  - `tratamiento_id` se sumó al SELECT en el paso 7 del plan (2026-08-11) — no estaba en el diseño original del paso 3, se agregó cuando se detectó que "Renegociación de turno" no tenía forma de saber ese dato sin arriesgarse a inventarlo (ver la nota 08 de este workflow y la nota 05 ("AI Agent") de "Renegociación de turno" para el resto de la cadena de este fix).

- **Historial de cambios**:

- 2026-11-09: Soporte de idioma pt-BR con respaldo en español; parámetros contrastados con la versión publicada.
  - 2026-08-11: nodo creado (paso 3 del plan).
  - 2026-08-11: sumado `t.tratamiento_id` al SELECT (paso 7, fix del bug de `dentista_id`/`tratamiento_id` faltantes en "Renegociación de turno").
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-08T13:19:57.372Z); renumerada de 03 a 02, sin cambios de contenido.

  - 2026-10-31: NOT EXISTS excluye turnos con renegociación pendiente para evitar un segundo aviso y el choque del INSERT (turnos-antes-de-salida, publicado 01/11).
