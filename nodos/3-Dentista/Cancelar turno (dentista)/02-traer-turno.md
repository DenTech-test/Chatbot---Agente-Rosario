# Nodo 02: Traer turno (Cancelar turno (dentista))

- **ID en n8n**: `31fd18cd-596e-4c94-be00-ec352add4500`
- **Workflow / archivo**: "Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`), clon de `Traer turno` en "Cancelar turno" (`PG4C3sSwatVgIMjx`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Traer turno
- **Grupo funcional**: Validación de autorización antes de cancelar (lado dentista)
- **Estado**: Productivo.

- **Descripción**:
  Busca el turno por `id`, exigiendo que pertenezca al `dentista_id` que lo
  pide y que esté `confirmado`, trayendo además los datos de contacto del
  paciente y del dentista para armar el aviso de cancelación.

- **Rol en el sistema**:
  Es el punto exacto donde se aplica la autorización (filtra por
  `dentista_id` en vez de `cliente_id`, como el original de pacientes) y
  también el único lugar donde el workflow trae los datos de contacto que
  necesita la cadena de aviso al paciente agregada por
  `today's plan/notificacion-acciones-dentista.md` (Función 2).

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**:
  - `{ turno_id, dentista_id }`.
  - Viene de: `When Executed by Another Workflow`.

**Fuente**: `n8n-nativo.get_workflow_details`, versión publicada `49f5a56f-5cfd-44e9-a1d4-30987974fa5f`; `updatedAt: 2026-11-09T19:32:34.722Z`; leído el 2026-11-09. Publicado = borrador.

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
SELECT t.id, t.dentista_id, t.cliente_id, t.tratamiento_id, t.fecha, t.hora_inicio,
       t.google_event_id, c.google_calendar_id, c.nombre AS nombre_dentista,
       cli.numero AS telefono_paciente, cli.nombre AS nombre_paciente, cli.idioma AS idioma_paciente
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

- **Comportamiento**: Si hay match, devuelve 1 fila con `id`, `dentista_id`,

La consulta agrega idioma_paciente desde clientes.idioma. El aviso usa el idioma del paciente, independientemente del idioma del dentista.
  `cliente_id`, `tratamiento_id`, `fecha`, `hora_inicio`, `google_event_id`,
  `google_calendar_id`, `nombre_dentista`, `telefono_paciente`,
  `nombre_paciente`, `idioma_paciente`. Si no hay match (turno inexistente, no `confirmado`, o
  de otro dentista), la query devuelve 0 filas pero el nodo emite igual **un
  ítem vacío** (`alwaysOutputData: true`).

- **Salidas**:
  - `{ id, dentista_id, cliente_id, tratamiento_id, fecha, hora_inicio, google_event_id, google_calendar_id, nombre_dentista, telefono_paciente, nombre_paciente, idioma_paciente }`, o un ítem vacío `{}` si no matchea. Va a: `If`.

- **Conexiones**:
  - Nodo(s) anterior(es): `When Executed by Another Workflow`.
  - Nodo(s) siguiente(s): `If`.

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
    `turno_id` que no matchea (no existe, ya no está `confirmado`, o es de
    otro dentista) ya no corta el sub-workflow sin respuesta: llega al `If`,
    va a `Edit Fields` y el llamador ("Asesor dentista") recibe
    `motivo: "turno_no_encontrado"`. Antes (hasta el 2026-10-02) recibía "The
    workflow did not return a response" (tema 1 de
    `today's plan/hallazgos-documentacion.md`).
  - Query ampliada respecto a la nota vieja (que solo traía `dentista_id`,
    `google_event_id`, `google_calendar_id`): ahora también trae `id`,
    `cliente_id`, `tratamiento_id`, `fecha`, `hora_inicio`,
    `nombre_dentista`, `telefono_paciente`, `nombre_paciente` — datos que
    necesita la cadena de aviso al paciente agregada en 2026-09-12/16.
  - Único cambio de autorización respecto al original de pacientes:
    `t.dentista_id = $2` en vez de `t.cliente_id = $2`.

- **Historial de cambios**:

- 2026-11-09: Soporte de idioma pt-BR con respaldo en español; parámetros contrastados con la versión publicada.
  - 2026-08-09: nodo clonado del original con el cambio de columna de autorización.
  - 2026-09-12/16 (aprox.): query ampliada para traer los datos de contacto
    que necesita la cadena de aviso al paciente (`today's plan/notificacion-acciones-dentista.md`, Función 2).
  - 2026-09-24 (L6): nota revisada contra n8n (updatedAt
    2026-09-16T22:57:50.479Z); renumerada de 16 a 02; reescrita con la query
    real (la nota vieja documentaba una versión anterior, más chica, del
    `SELECT`) y el gotcha de sub-workflow sin respuesta.
  - 2026-10-02 (`Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md`): `alwaysOutputData: true` agregado al nodo (antes: sin respuesta con 0 filas). Revisada contra n8n (updatedAt 2026-10-02T23:55:58.523Z); query sin cambios.
  - 2026-10-26: cotejado con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-25T22:53:51.241Z`.
