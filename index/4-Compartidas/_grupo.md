# Grupo: 4-Compartidas

Compartidas reúne Consultar disponibilidad, Derivar a dentista y su nuevo workflow de aviso. Derivar etiqueta la conversación y solicita el aviso sin esperar; Avisar deja una nota privada y contacta al dentista del paciente (o a todos si nunca tuvo turno).

## Workflows

| Workflow | ID | Tipo de doc | Qué hace (1 línea) | Documentación |
|---|---|---|---|---|
| Consultar disponibilidad | `O0HPAy2gzbT3uveh` | Por nodo | Calcula horarios libres | `nodos/4-Compartidas/Consultar disponibilidad/`, `index/4-Compartidas/Consultar disponibilidad.md` |
| Derivar a dentista | `z976901fyjbuhaBy` | Por nodo | Etiqueta la conversación y solicita el aviso sin esperar | `nodos/4-Compartidas/Derivar a dentista/`, `index/4-Compartidas/Derivar a dentista.md` |
| Avisar derivación a dentista | `pU7IB0AHZpsh0brO` | Por nodo | Nota privada, WhatsApp al dentista e historial; contención por Telegram | `nodos/4-Compartidas/Avisar derivación a dentista/`, `index/4-Compartidas/Avisar derivación a dentista.md` |

## Cómo se llaman entre sí y con otros grupos

| Desde (workflow → nodo) | Llama a (workflow, ID) | Para qué |
|---|---|---|
| Derivar a dentista → `Call 'Avisar derivación a dentista'` | Avisar derivación a dentista (`pU7IB0AHZpsh0brO`) | Execute Workflow, `waitForSubWorkflow: false`; no demora la respuesta al paciente |
| Avisar derivación a dentista → `settings.errorWorkflow` | Notificación de error (`GauPCQRT2vpzfG9C`) | Error workflow para fallos no capturados del aviso asíncrono |

Los llamadores de Consultar disponibilidad y Derivar a dentista figuran en `index/_sistema.md`.

## Historial de cambios

- 2026-09-24: creado en el L4, con los 2 workflows originales.
- 2026-10-12: tanda-renegociacion; agregado Avisar derivación a dentista y las relaciones asíncrona y de errores, verificadas contra n8n-nativo.
