# Nodo 02: Traer turno (Reagendar turno (dentista))

- **ID en n8n**: `839cd87f-2182-4ae3-9083-f4bcd76fcbaf`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`), clon de `Traer turno` en "Reagendar turno" (`ffX2QZ5G98mx0J4U`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Traer turno
- **Grupo funcional**: Validación de autorización antes de reagendar (lado dentista)
- **Estado**: Productivo.

- **Descripción**:
  Busca el turno por `id`, exigiendo que pertenezca al `dentista_id` que lo
  pide y esté `confirmado`, trayendo también los datos de contacto del
  paciente/dentista y si el turno todavía es futuro.

- **Rol en el sistema**:
  Mismo rol que el nodo homónimo de "Cancelar turno (dentista)": punto único
  donde se aplica la autorización por `dentista_id`, y también donde se
  calcula `es_futuro` y se traen los datos que necesita la cadena de aviso al
  paciente (`today's plan/notificacion-acciones-dentista.md`, Función 3).

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**:
  - `{ dentista_id, turno_id, nueva_fecha, nueva_hora_inicio }`.
  - Viene de: `Reagendar turno` (trigger).

**Fuente**: `n8n-nativo.get_workflow_details`, versión publicada `593334e9-65c7-473a-abd6-5d3a9007091d`; `updatedAt: 2026-11-09T19:32:34.996Z`; leído el 2026-11-09. Publicado = borrador.

- **Parámetros técnicos**:

- Reintento: 3 intentos, 3000 ms entre intentos.

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{[ $json.turno_id, $json.dentista_id] }}"
  }
}
```

**`query` literal:**

```sql
SELECT t.id, t.fecha, t.hora_inicio, t.hora_fin, t.dentista_id, t.cliente_id, t.tratamiento_id,
       t.google_event_id, c.google_calendar_id, c.nombre AS nombre_dentista,
       cli.numero AS telefono_paciente, cli.nombre AS nombre_paciente, cli.idioma AS idioma_paciente,
       (t.fecha + t.hora_inicio) > (now() AT TIME ZONE 'America/Argentina/Buenos_Aires') AS es_futuro
FROM turnos t
JOIN clientes c ON c.id = t.dentista_id
JOIN clientes cli ON cli.id = t.cliente_id
WHERE t.id = $1 AND t.dentista_id = $2 AND t.estado = 'confirmado'
```

- **Expresiones clave**:

**`options.queryReplacement`**:

```text
={{[ $json.turno_id, $json.dentista_id] }}
```

- **Comportamiento**: Si hay match, devuelve `id`, `fecha`, `hora_inicio`,
  `hora_fin`, `dentista_id`, `cliente_id`, `tratamiento_id`,
  `google_event_id`, `google_calendar_id`, `nombre_dentista`,
  `telefono_paciente`, `nombre_paciente`, `idioma_paciente`, `es_futuro`. Si no hay match, la
  query devuelve 0 filas pero el nodo emite igual **un ítem vacío**
  (`alwaysOutputData: true`).

  La consulta agrega idioma_paciente desde clientes.idioma. El aviso usa el idioma del paciente, independientemente del idioma del dentista.

- **Salidas**: los campos de arriba (incluido `idioma_paciente`), o un ítem vacío `{}` si no matchea. Va a: `If: ¿turno existe?` (siempre).

- **Conexiones**:
  - Nodo(s) anterior(es): `Reagendar turno` (trigger).
  - Nodo(s) siguiente(s): `If: ¿turno existe?`.

- **Manejo de errores (configuración)**:

  - `onError`: no configurado.
  - `retryOnFail`: `true`.
  - `maxTries`: `3`.
  - `waitBetweenTries`: `3000`.
  - `alwaysOutputData`: `true`.
  - `executeOnce`: no configurado.
  - Si falla, detiene el workflow después de agotar los reintentos configurados.

- **Notas / gotchas**:
  - **Turno que ya no está vigente**: con `alwaysOutputData: true`, un
    `turno_id` inválido/no autorizado ya no corta el sub-workflow sin
    devolver nada: llega al `If`, va a `Edit Fields` y el llamador ("Asesor
    dentista") recibe `motivo: "turno_no_encontrado"`. Antes (hasta el
    2026-10-02) recibía "The workflow did not return a response" (tema 1 de
    `today's plan/hallazgos-documentacion.md`). Mismo cambio que "Traer
    turno" de "Cancelar turno (dentista)".
  - **Zona horaria**: `es_futuro` compara contra la hora de {{CIUDAD}}
    (`AT TIME ZONE`), porque Supabase corre en UTC. Con `now()` solo, un
    turno de hoy se daba por "pasado" hasta 3 h antes de lo real (corregido
    el 2026-09-26, plan archivado en
    `Archivo/Reagendar turno/planes/2026-09-28.md`).
  - Query ampliada respecto a la nota vieja (que solo traía `dentista_id`,
    `tratamiento_id`, `google_event_id`, `google_calendar_id`): ahora también
    trae `id`, `fecha`, `hora_inicio`, `hora_fin`, `cliente_id`,
    `nombre_dentista`, `telefono_paciente`, `nombre_paciente` — datos que
    necesita la cadena de aviso al paciente.

- **Historial de cambios**:

- 2026-11-09: Soporte de idioma pt-BR con respaldo en español; parámetros contrastados con la versión publicada.
  - 2026-08-09: nodo clonado del original con el cambio de columna de autorización.
  - 2026-09-12/16 (aprox.): query ampliada para traer los datos de contacto
    que necesita la cadena de aviso al paciente
    (`today's plan/notificacion-acciones-dentista.md`, Función 3).
  - 2026-09-24 (L6): nota revisada contra n8n (updatedAt
    2026-09-16T22:54:36.622Z); renumerada de 22 a 02; reescrita con la query
    real y el gotcha de zona horaria/sub-workflow sin respuesta.
  - 2026-09-26: `es_futuro` pasa a comparar contra la hora de {{CIUDAD}}
    (`AT TIME ZONE`). Publicado y verificado.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido; la query ya traía el `AT TIME ZONE` (cambio del 2026-09-26, ya descrito arriba).
  - 2026-10-02 (`Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md`): `alwaysOutputData: true` agregado al nodo (antes: sin respuesta con 0 filas). Revisada contra n8n (updatedAt 2026-10-02T23:55:58.842Z); query sin cambios.
  - 2026-10-26: cotejado con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-25T22:53:39.593Z`.
