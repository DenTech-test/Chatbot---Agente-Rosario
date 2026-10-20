# Horario por dentista — proceso (no se lee por defecto)

Qué se consultó para cada decisión de `horario-por-dentista.md`.

## Relevamiento (18/10)

- `clientes` en Supabase (MCP, lectura): los 4 dentistas reales con
  "martes, miércoles, jueves" 08:30-19:30 y el 36 con lunes a viernes.
  Columnas: no hay ninguna de "activo" o "visible" (de ahí la decisión 7).
- Postgres 17.6: `security_invoker` en vistas existe desde la 15.
  `n8n_app` con `rolbypassrls = true`; `claude_pruebas` sin.
- `Consultar disponibilidad` real (`n8n-mcp`, `filtered`): 5 nodos, el Code
  con `HORARIO_ATENCION` y `getDay()`. La consulta de ocupados ya acepta
  `otros_dentistas_ids` con el mismo `string_to_array` que usa el nodo
  nuevo.
- Asesor: `Traer agenda del dentista` y `Edit Fields` reales; `Preparar
  Asesor` copia `Edit Fields` con `...base` (nota 26).
- Renegociación: `Contexto temporal` es un Code que hace `...trigger` con
  `$input`; por eso el Cambio D3 cambia `$input` por el trigger con nombre.
- Cerebro: el `AI Agent` lee con `$('Preparar entrada').item` y
  `$('Edit Fields').item`; ya hay Postgres en el medio de esa cadena
  (`Buscar renegociación activa`) y el emparejamiento funciona, así que meter
  otro Postgres entre `Edit Fields` y `AI Agent` no lo rompe.
- Plantilla de migración: Cambio 0 de `Archivo/cerebro del agente/planes/2026-10-18-precios.md`
  (permisos de `n8n_app` y `claude_pruebas`, triggers de auditoría y tope).

## Búsqueda en todos los workflows

Script de una vez (scratchpad, no va al repo): reusa `credenciales()` de
`scripts/n8n_foto.py`, baja todos los workflows por la API (solo GET) y busca
textos en los parámetros de cada nodo. Resultado del 18/10 con
`dias_atencion`, `hora_atencion`, `HORARIO_ATENCION`, `19:30`, `08:30`,
`8:30` (activos):

- Cerebro `AI Agent` (19:30, 8:30: `{{HORARIO}}` armado y el texto de fechas
  ambiguas);
- Asesor `AI Agent`, `Traer agenda del dentista`, `Edit Fields`;
- `Consultar disponibilidad` `Calcular slots libres`;
- Renegociación `AI Agent` (`{{HORARIO}}` armado);
- Stock `AI Agent` (8:30): es un ejemplo de hora ("18:30"), no un horario.

Para el Cambio G se vuelve a armar igual: listar `/api/v1/workflows`
paginando con `cursor`, y buscar `dias_atencion` y `hora_atencion` en
`json.dumps(nodo['parameters'])`, salteando los archivados.

## Por qué no otras opciones

- **Herramienta "consultar horario"** para los agentes: descartada por
  costo y latencia (una vuelta más del modelo por pregunta), decisión 5.
- **Constraint de exclusión** contra franjas superpuestas: necesita la
  extensión `btree_gist`; el Code ya tolera la superposición (decisión 2).
- **Filtrar el 36 por id** en el Cerebro: deja un número fijo en n8n, no
  sirve multi-clínica (decisión 7).
