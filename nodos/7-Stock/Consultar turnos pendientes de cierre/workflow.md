# Workflow: Consultar turnos pendientes de cierre

- **ID del workflow**: `JJPA73cGR1wTesUs`
- **Grupo**: `7-Stock`
- **Estado**: Productivo (activo)
- **`updatedAt` documentado**: 2026-09-23T14:53:30.777Z

## Propósito
Lista los turnos confirmados del dentista que ya terminaron y siguen sin
marcar (últimos 3 días) y dice si el dentista está contestando el mensaje de
cierre de las 20:00 o la pregunta por un turno terminado. Sin él, el agente
de Stock no podría traducir "faltó Juan" a un `turno_id` (regla dura 6).

## Quién lo llama
| Workflow que lo llama (ID) | Nodo que lo llama | Tipo (Execute Workflow / toolWorkflow) |
|---|---|---|
| Stock (`p3z8kXAtFMURi26C`) | `Call 'Consultar turnos pendientes de cierre'` (nota 07) | toolWorkflow |
| Enviar cierre de día (`1nqFcnLYryrgBMPw`) | `Call 'Consultar turnos pendientes de cierre'` (nota 04) | Execute Workflow |
| Preguntar por turno terminado (`anwvewnEPNwMX41E`) | `Call 'Consultar turnos pendientes de cierre'` (nota 04) | Execute Workflow |

## Entrada (trigger)
- Trigger `When Executed by Another Workflow` (ID
  `3eb6bd0c-21a7-401c-a9f0-6cc1643fbbff`, v1.2), inputs: `dentista_id`
  (number) y `conversationId` (sin tipo).
- Ejemplo real (`pinData`): `{ "dentista_id": 9 }`.
- Lo llama un AI Agent, pero ambos inputs salen del ítem del trigger de
  "Stock", no de `$fromAI`; la `description` está literal en la nota 07 de
  `nodos/7-Stock/Stock/`.

## Nodos, en orden

### 1. When Executed by Another Workflow — `n8n-nodes-base.executeWorkflowTrigger` — ID `3eb6bd0c-21a7-401c-a9f0-6cc1643fbbff`
- **Qué hace**: recibe `dentista_id` y `conversationId`.
- **Parámetros / query / expresiones**: `workflowInputs.values`: `dentista_id`
  (number), `conversationId`.
- **Credencial**: N/A.
- **Manejo de errores**: N/A.

### 2. Turnos pendientes de cierre — `n8n-nodes-base.postgres` (v2.7) — ID `cb38e205-5422-472e-8dd4-55d3866613a5`
- **Qué hace**: trae los turnos `confirmado` del dentista ya terminados
  (fecha de hoy menos 3 días en adelante, `fecha + hora_fin` menor o igual a
  la hora actual de {{CIUDAD}}), con paciente y tratamiento, y dos banderas
  calculadas sobre `mensajes_historial`.
- **Parámetros / query / expresiones**:
- Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)

```sql
SELECT t.id::int AS turno_id,
       to_char(t.fecha, 'YYYY-MM-DD') AS fecha,
       t.hora_inicio, t.hora_fin,
       tr.nombre AS tratamiento,
       c.nombre  AS paciente,
                EXISTS (
                  SELECT 1 FROM mensajes_historial m
                  WHERE m.conversation_id::text = $2 AND m.rol = 'assistant'
                    AND m.contenido LIKE '%ya cerró el día%'
                    AND m.created_at > now() - interval '14 hours'
                ) AS esperando_cierre ,
       COALESCE((t.fecha + t.hora_fin) <= (
         SELECT max(m.created_at) AT TIME ZONE 'America/Argentina/Buenos_Aires'
           FROM mensajes_historial m
          WHERE m.conversation_id::text = $2 AND m.rol = 'assistant'
            AND m.contenido ILIKE '%todo en orden con%'
            AND m.created_at > now() - interval '14 hours'
       ), false) AS preguntado
FROM turnos t
JOIN clientes c      ON c.id  = t.cliente_id
JOIN tratamientos tr ON tr.id = t.tratamiento_id
WHERE t.dentista_id = $1
  AND t.estado = 'confirmado'
  AND t.fecha >= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date - 3
  AND (t.fecha + t.hora_fin) <= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')
ORDER BY t.fecha, t.hora_inicio
```

  `queryReplacement`: `={{ [$json.dentista_id, $json.conversationId ?? ''] }}`
- **Credencial**: "Postgres account" (id `BxgCJtUlvqAcshZQ`).
- **Manejo de errores**: `alwaysOutputData: true`; con 0 filas manda `{}` al
  Code siguiente (que lo filtra).

### 3. Armar respuesta — `n8n-nodes-base.code` (v2, JS) — ID `36236a2a-5de1-40ea-9cfb-15dfed9920b6`
- **Qué hace**: valida `dentista_id`, descarta el ítem vacío, agrega el día
  de la semana en español y arma `{ cantidad, esperando_cierre,
  turnos_preguntados, pendientes }`.
- **Parámetros / query / expresiones** (código completo):

```js
const dentistaId = $('When Executed by Another Workflow').first().json.dentista_id;
if (!dentistaId) {
  return [{ json: { error: true, mensaje: 'Falta dentista_id', cantidad: 0, pendientes: [] } }];
}
const filas = $input.all().filter(i => i.json.turno_id);
const pendientes = filas.map(i => {
  const d = new Date(i.json.fecha + 'T00:00:00Z');
  return {
    ...i.json,
    dia_semana: new Intl.DateTimeFormat('es-AR', { weekday: 'long', timeZone: 'UTC' }).format(d)
  };
});
return [{ json: { cantidad: pendientes.length, esperando_cierre: pendientes.length ? Boolean(pendientes[0].esperando_cierre) : false, turnos_preguntados: pendientes.filter(p => p.preguntado).map(p => p.turno_id), pendientes } }];
```
- **Credencial**: N/A.
- **Manejo de errores**: N/A.

## Conexiones
`When Executed by Another Workflow` (Output 0) → `Turnos pendientes de cierre` (Output 0) → `Armar respuesta`.

Total: 2 conexiones. Sin ramas.

## Salida
`{ cantidad, esperando_cierre, turnos_preguntados, pendientes: [{ turno_id, fecha, hora_inicio, hora_fin, tratamiento, paciente, esperando_cierre, preguntado, dia_semana }] }`.
Con 0 filas: `{ cantidad: 0, esperando_cierre: false, turnos_preguntados: [], pendientes: [] }`
(ítem explícito; no hay "sub-workflow sin respuesta"). Sin `dentista_id`:
`{ error: true, mensaje, cantidad: 0, pendientes: [] }`.

## Notas / gotchas
- **Zona horaria**: usa `AT TIME ZONE 'America/Argentina/Buenos_Aires'` para
  el "ya terminó" y para `preguntado`; las ventanas de 14 horas comparan
  `created_at` contra `now()` (instante absoluto, sin problema). Cumple la
  regla de la sección 5.
- **`alwaysOutputData` + Code con guarda** (`filter(i => i.json.turno_id)`):
  patrón bien resuelto.
- `esperando_cierre` se toma de la primera fila: con 0 pendientes vale
  `false` aunque el mensaje de las 20:00 sí se haya mandado.
- Dependencia frágil de texto: las banderas buscan `'%ya cerró el día%'` y
  `'%todo en orden con%'` dentro de mensajes del asistente; si cambia el
  texto de "Enviar cierre de día" o "Preguntar por turno terminado"
  (L10c), dejan de funcionar.
- No escribe en `turnos`.

## Historial de cambios
- 2026-09-20 (`today's plan/control-de-stock.md`, paso 34): workflow creado.
- 2026-09-23 (paso 34c): `conversationId`, `esperando_cierre` y
  `turnos_preguntados` (updatedAt 2026-09-23T14:53:30.777Z).
- 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
  2026-09-23T14:53:30.777Z).
- 2026-09-28 (L10c): agregados los llamadores de los crons (Enviar cierre de día y Preguntar por turno terminado) a "Quién lo llama".
