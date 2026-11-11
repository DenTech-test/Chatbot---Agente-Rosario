# Nodo 18: Traer datos de contacto

- **ID en n8n**: `baadc5cd-01c9-46da-9703-dacebeb2ea20`
- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).
- **Tipo**: `n8n-nodes-base.postgres`, v2.7.
- **Nombre visible**: Traer datos de contacto
- **Grupo funcional**: 3-Dentista — Agendar turno (dentista).
- **Estado**: Productivo.

- **Descripción**: Consulta teléfono y nombre del paciente y el nombre del dentista para preparar el aviso.

- **Rol en el sistema**: Consulta teléfono y nombre del paciente y el nombre del dentista para preparar el aviso.

- **Credenciales**: `Postgres account` (id `BxgCJtUlvqAcshZQ`, tipo `postgres`).

- **Entradas**: `¿Sync exitosa?` (`main`, salida 0 → entrada 0). Los campos usados se detallan en los parámetros literales.

**Fuente**: `n8n-nativo.get_workflow_details`, versión publicada `1df35715-1a30-4dc1-86bf-2c4855506673`; `updatedAt: 2026-11-09T19:32:33.724Z`; leído el 2026-11-09. Publicado = borrador.

- **Parámetros técnicos**:

- Reintento: 3 intentos, 3000 ms entre intentos.

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$('Agendar turno').item.json.cliente_id, $('Agendar turno').item.json.dentista_id] }}"
  }
}
```

**`query` literal:**

```sql
SELECT cli.numero AS telefono_paciente, cli.nombre AS nombre_paciente, cli.idioma AS idioma_paciente,
       den.nombre AS nombre_dentista
FROM clientes cli, clientes den
WHERE cli.id = $1 AND den.id = $2
```

- **Expresiones clave**:

**`options.queryReplacement`**:

```text
={{ [$('Agendar turno').item.json.cliente_id, $('Agendar turno').item.json.dentista_id] }}
```

- **Comportamiento**: Consulta teléfono y nombre del paciente y el nombre del dentista para preparar el aviso.

La consulta agrega idioma_paciente desde clientes.idioma. El aviso usa el idioma del paciente, independientemente del idioma del dentista.

- **Salidas**: `{ telefono_paciente, nombre_paciente, idioma_paciente, nombre_dentista }`; con 0 filas emite `{}` por alwaysOutputData.

- **Conexiones**:

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `¿Sync exitosa?` | `main` / 0 | `Traer datos de contacto` / 0 |
| `Traer datos de contacto` | `main` / 0 | `Preparar mensaje de agendado` / 0 |

- **Manejo de errores (configuración)**:

  - `onError`: `"continueRegularOutput"`.
  - `retryOnFail`: `true`.
  - `maxTries`: `3`.
  - `waitBetweenTries`: `3000`.
  - `alwaysOutputData`: `true`.
  - `executeOnce`: no configurado.

- **Notas / gotchas**: Si la consulta falla o devuelve vacío, la cadena continúa y puede preparar texto sin nombres/teléfono. Riesgo existente; no se modifica n8n.

- **Historial de cambios**:

- 2026-11-09: Soporte de idioma pt-BR con respaldo en español; parámetros contrastados con la versión publicada.

- 2026-09-12: nodo creado (`today's plan/notificacion-acciones-dentista.md`, Función 1).
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-06 (tanda 1): Cadena de aviso completa con `onError: continueRegularOutput` (nodos 18-23). Verificado contra la versión publicada
    `1238d9a0-c31f-4b7b-9ffe-777920fb7426` (updatedAt 2026-10-06T22:18:23.817Z).
  - 2026-10-25: documentado W2 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:01:29.582Z`.
  - 2026-10-26: documentación contrastada con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-26T23:27:52.226Z`.
