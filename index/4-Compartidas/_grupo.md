# Grupo: 4-Compartidas

## Qué hace este grupo

Sub-workflows compartidos que invoca más de un agente. "Consultar
disponibilidad" lo usan "Cerebro del agente" (pacientes), "Asesor dentista"
y "Renegociación de turno" para calcular horarios libres. "Derivar a
dentista" lo usa "Cerebro del agente" para etiquetar una conversación que
necesita intervención humana. Ninguno de los dos se invoca directo desde
fuera de un agente conversacional — no son puntos de entrada por sí
mismos.

## Workflows

| Workflow | ID | Tipo de doc | Qué hace (1 línea) | Documentación |
|---|---|---|---|---|
| Consultar disponibilidad | `O0HPAy2gzbT3uveh` | Por nodo | Calcula horarios libres de un dentista para una fecha/tratamiento | `nodos/4-Compartidas/Consultar disponibilidad/`, `index/4-Compartidas/Consultar disponibilidad.md` |
| Derivar a dentista | `z976901fyjbuhaBy` | Por nodo | Etiqueta una conversación de Chatwoot para que la revise un dentista | `nodos/4-Compartidas/Derivar a dentista/`, `index/4-Compartidas/Derivar a dentista.md` |

## Cómo se llaman entre sí y con otros grupos

| Desde (workflow → nodo) | Llama a (workflow, ID) | Para qué |
|---|---|---|

Ninguno de los dos workflows de este grupo llama a otro workflow — ambos
son hojas del árbol de llamadas (solo hablan con Postgres o con la API de
Chatwoot). Quién los llama a ellos se documenta en el `_grupo.md` de cada
grupo llamador (ej. `index/2-Paciente/_grupo.md`) y se junta todo en
`index/_sistema.md` (L9).

## Historial de cambios

- 2026-09-24: creado en el L4, con los 2 workflows del grupo.
