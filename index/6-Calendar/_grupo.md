# Grupo: 6-Calendar

## Qué hace este grupo

Un único workflow: "Sincronizar turno con Calendar", el sub-workflow
compartido que centraliza toda la integración con Google Calendar (crear,
actualizar, borrar eventos de turnos). Ningún workflow de este grupo habla
directo con Postgres para lógica de negocio de turnos — solo con la API de
Google Calendar y con `turnos`/`clientes`/`tratamientos` para leer los
datos que necesita el evento.

## Workflows

| Workflow | ID | Tipo de doc | Qué hace (1 línea) | Documentación |
|---|---|---|---|---|
| Sincronizar turno con Calendar | `EiYAShjmkhLNSSpj` | Por nodo | Crea, actualiza o borra el evento de Google Calendar de un turno | `nodos/6-Calendar/Sincronizar turno con Calendar/`, `index/6-Calendar/Sincronizar turno con Calendar.md` |

## Cómo se llaman entre sí y con otros grupos

| Desde (workflow → nodo) | Llama a (workflow, ID) | Para qué |
|---|---|---|

El único workflow de este grupo no llama a ningún otro workflow — es una
hoja del árbol de llamadas. Quién lo llama se documenta en el `_grupo.md`
de cada grupo llamador (ej. `index/2-Paciente/_grupo.md`) y se junta todo
en `index/_sistema.md` (L9).

## Historial de cambios

- 2026-09-24: creado en el L4, con el único workflow del grupo.
