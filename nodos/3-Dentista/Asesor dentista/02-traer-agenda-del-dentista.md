# Nodo 02: Traer agenda del dentista

- **ID en n8n**: `b2c203f0-4113-43ff-8b58-0f5d79b17a3b`
- **Workflow / archivo**: Asesor dentista (`ATCmt3cnHKezcwZw`).
- **Tipo**: `n8n-nodes-base.postgres` (v2.7).
- **Nombre visible**: Traer agenda del dentista
- **Grupo funcional**: Clasificación stock/agenda.
- **Estado**: Productivo; versión publicada `9c00d238-9ab7-4147-91ba-83e427598553`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-14T22:58:07.724Z`. Productivo; versión publicada `9c00d238-9ab7-4147-91ba-83e427598553`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

- **Descripción**: Consulta horario y cierre_pendiente y agrega lista_pendiente con EXISTS de listas pendientes del consultorio y avisos_stock_activos. El dato permite clasificar respuestas a listas enviadas por cron, ausentes de la memoria del agente.
- **Rol en el sistema**: Consulta horario y cierre_pendiente y agrega lista_pendiente con EXISTS de listas pendientes del consultorio y avisos_stock_activos. El dato permite clasificar respuestas a listas enviadas por cron, ausentes de la memoria del agente.
- **Credenciales**: Postgres account (id `BxgCJtUlvqAcshZQ`, tipo `postgres`).
- **Entradas**: `When Executed by Another Workflow` (main, output 0 → entrada 0)

## Parámetros técnicos

- Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$json.dentista_id] }}"
  }
}
```

**`query` literal:**

```sql
SELECT c.dias_atencion, c.hora_atencion_inicio, c.hora_atencion_fin,
  EXISTS (
    SELECT 1 FROM turnos t
    WHERE t.dentista_id = c.id AND t.estado = 'confirmado'
      AND t.fecha >= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date - 3
      AND (t.fecha + t.hora_fin) <= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')
  ) AS cierre_pendiente,
  EXISTS (
    SELECT 1 FROM listas_compra l
    JOIN consultorios co ON co.id = l.consultorio_id
    WHERE l.consultorio_id = c.consultorio_id
      AND l.estado = 'pendiente'
      AND co.avisos_stock_activos
  ) AS lista_pendiente
FROM clientes c WHERE c.id = $1
```

## Expresiones clave

**`options.queryReplacement`**:

```text
={{ [$json.dentista_id] }}
```

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Consulta horario y cierre_pendiente y agrega lista_pendiente con EXISTS de listas pendientes del consultorio y avisos_stock_activos. El dato permite clasificar respuestas a listas enviadas por cron, ausentes de la memoria del agente.

## Salidas

Un ítem `{dias_atencion, hora_atencion_inicio, hora_atencion_fin, cierre_pendiente, lista_pendiente}`; booleanos por EXISTS. Si no existe el cliente y el SELECT no emite ítems, no corre Edit Fields ni responde el sub-workflow.

`Edit Fields` (main, output 0 → entrada 0)

Sin `alwaysOutputData`: si la operación devuelve 0 ítems, se corta esta rama y no corre el siguiente nodo. Un UPDATE sin filas puede devolver `{success: true}` en Postgres; los Code posteriores filtran o conservan ese ítem según su código literal. No confundir 0 filas afectadas con 0 ítems de salida.

## Conexiones

- **Nodo(s) anterior(es)**: `When Executed by Another Workflow` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `Edit Fields` (main, output 0 → entrada 0)

## Manejo de errores (configuración)

N/A (falla y detiene el workflow con el comportamiento por defecto; sin reintentos explícitos).

- **Error del workflow**: Sin `settings.errorWorkflow`.

## Notas / gotchas

Sin `alwaysOutputData`: si la operación devuelve 0 ítems, se corta esta rama y no corre el siguiente nodo. Un UPDATE sin filas puede devolver `{success: true}` en Postgres; los Code posteriores filtran o conservan ese ítem según su código literal. No confundir 0 filas afectadas con 0 ítems de salida.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-14T22:58:07.724Z`.
