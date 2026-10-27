# Grupo: 4-Compartidas

Compartidas reúne Consultar disponibilidad, Derivar a dentista, Avisar derivación a dentista y Avisar al paciente. Este último centraliza los avisos al paciente con historial y memoria del chat. Derivar etiqueta la conversación y solicita el aviso sin esperar; Avisar deja una nota privada y contacta al dentista del paciente (o a todos si nunca tuvo turno).

## Workflows

| Workflow | ID | Tipo de doc | Qué hace (1 línea) | Documentación |
|---|---|---|---|---|
| Consultar disponibilidad | `O0HPAy2gzbT3uveh` | Por nodo | Calcula horarios libres | `nodos/4-Compartidas/Consultar disponibilidad/`, `index/4-Compartidas/Consultar disponibilidad.md` |
| Derivar a dentista | `z976901fyjbuhaBy` | Por nodo | Etiqueta la conversación y solicita el aviso sin esperar | `nodos/4-Compartidas/Derivar a dentista/`, `index/4-Compartidas/Derivar a dentista.md` |
| Avisar derivación a dentista | `pU7IB0AHZpsh0brO` | Por nodo | Nota privada, WhatsApp al dentista e historial; contención por Telegram | `nodos/4-Compartidas/Avisar derivación a dentista/`, `index/4-Compartidas/Avisar derivación a dentista.md` |
| Avisar al paciente | `JZEfWBgoX5MWKhxJ` | Por nodo | Envía por Chatwoot, guarda historial y memoria y devuelve resultado; publicado | `nodos/4-Compartidas/Avisar al paciente/`, `index/4-Compartidas/Avisar al paciente.md` |

## Cómo se llaman entre sí y con otros grupos

| Desde (workflow → nodo) | Llama a (workflow, ID) | Para qué |
|---|---|---|
| Derivar a dentista → `Call 'Avisar derivación a dentista'` | Avisar derivación a dentista (`pU7IB0AHZpsh0brO`) | Execute Workflow, `waitForSubWorkflow: false`; no demora la respuesta al paciente |
| Avisar derivación a dentista → `settings.errorWorkflow` | Notificación de error (`GauPCQRT2vpzfG9C`) | Error workflow para fallos no capturados del aviso asíncrono |
| Agendar turno (dentista) (`2LPXRyLlHfLdU4lH`, publicado) → `Call 'Avisar al paciente'` | Avisar al paciente (`JZEfWBgoX5MWKhxJ`) | Execute Workflow; espera el resultado (`waitForSubWorkflow: true`) |
| Cancelar turno (dentista) (`dOYqA4iAM1OVenKT`, publicado) → `Call 'Avisar al paciente'` | Avisar al paciente (`JZEfWBgoX5MWKhxJ`) | Execute Workflow; espera el resultado (`waitForSubWorkflow: true`) |
| Reagendar turno (dentista) (`lY33QUWMDnhzyZMX`, publicado) → `Call 'Avisar al paciente'` | Avisar al paciente (`JZEfWBgoX5MWKhxJ`) | Execute Workflow; espera el resultado (`waitForSubWorkflow: true`) |
| Avisar demora a pacientes (`Yjdh37M8CtBZx34R`, borrador sin publicar, apagado) → `Call 'Avisar al paciente'` | Avisar al paciente (`JZEfWBgoX5MWKhxJ`) | Execute Workflow; espera el resultado (`waitForSubWorkflow: true`) |
| Avisar cambio al dentista (`30sSU3xC2lEeiRWb`, publicado) → `Call 'Avisar al paciente'` | Avisar al paciente (`JZEfWBgoX5MWKhxJ`) | Execute Workflow; espera el resultado (`waitForSubWorkflow: true`) |
| Enviar recordatorios de turnos (8-Programados, borrador apagado) → `Call 'Avisar al paciente'` | Avisar al paciente (`JZEfWBgoX5MWKhxJ`) | Espera el envío y su resultado; cron apagado hasta salida |
| Avisar al paciente → `settings.errorWorkflow` | Notificación de error (`GauPCQRT2vpzfG9C`) | Errores no capturados del aviso |

Los llamadores de Consultar disponibilidad y Derivar a dentista figuran en `index/_sistema.md`.

## Historial de cambios

- 2026-09-24: creado en el L4, con los 2 workflows originales.
- 2026-10-12: tanda-renegociacion; agregado Avisar derivación a dentista y las relaciones asíncrona y de errores, verificadas contra n8n-nativo.

- 2026-10-16: recordatorios-configurables; Avisar al paciente publicado y Enviar recordatorios de turnos en borrador apagado hasta salida. Llamada y errorWorkflow de ambos contrastados con n8n-nativo.

- 2026-10-26: llamadas al aviso compartido verificadas con n8n-nativo; se distingue lo publicado de los borradores apagados.
