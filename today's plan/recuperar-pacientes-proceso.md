# Recuperar pacientes — investigación del diseño (22/10)

Detalle de lo que se miró para escribir el diseño de `recuperar-pacientes.md`.
Solo se lee si hace falta revisar el porqué de una decisión.

## Lo leído en la base (MCP de Supabase, solo lectura, 22/10)

- `turnos`: estados permitidos `confirmado`, `cancelado`, `reagendado`,
  `error`, `atendido`, `ausente`; `modificado_por` en `paciente`, `dentista`,
  `sistema`, `panel`; `created_at` con `default now()`. Triggers:
  `turnos_registrar_evento` (llena `turnos_eventos`), `auditar_claude`,
  `tope_claude_*`.
- `turnos_eventos`: `tipo` en `creado` / `reprogramado` / `cambio_estado`;
  `origen` con valores `paciente` (26), `dentista` (24), `sistema` (16),
  `NULL` (184, los viejos) y otros de pruebas. **Por eso "canceló el
  paciente" se lee de `origen = 'paciente'`** y solo desde `desde` (los
  eventos viejos no tienen origen).
- `mensajes_historial`: `rol` en `user` / `assistant`, con `telefono` y
  `conversation_id`. El teléfono tiene el mismo formato que
  `clientes.numero` (`+` y dígitos). De 12 teléfonos con mensajes, 6
  coinciden con un cliente: los otros son números que se movieron a
  `sin-numero-…` en las pruebas. Se guarda 90 días (`Limpieza - Resumir y
  purgar mensajes_historial`), así que alcanza para las 24 h del tema 20 y
  las 48 h de la decisión 10.
- `clientes`: 24 `cliente` y 5 `dentista`; no tenía columnas de permiso.
- `renegociaciones_activas`: `estado` `pendiente` / `resuelta` / `cancelada`
  / `vencida`; tiene `cliente_id` (sirve para la exclusión sin pasar por
  `turnos`).

## Lo leído en n8n y en `nodos/`

- `Cerebro del agente`: la rama de pacientes va `Traer horarios de atención`
  → `Edit Fields` → `AI Agent`. `Edit Fields` arma las notas de
  renegociación con `$('…').item`; por eso el Code nuevo va en modo "cada
  ítem" (un Code en modo "todos" sin `pairedItem` rompe el `.item`).
- `Call 'Guardar nombre completo'` es el molde de la herramienta nueva
  (`cliente_id` fijo desde `Preparar entrada`, el resto con `$fromAI`
  string). Memoria `project_fromai_json_rechaza_listas_vacias`: nada de
  `'json'`.
- `Asesor dentista`: el `Clasificador` usa `gpt-5.6-luna` con `low` y la
  credencial `nZcUK9PRsR8ZtkKf`. El clasificador de consultas (R4.5) usa lo
  mismo: es una tarea del mismo tamaño.
- `Avisar al paciente` (`JZEfWBgoX5MWKhxJ`): busca la charla por teléfono,
  manda por Chatwoot y guarda en `mensajes_historial` y en la memoria del
  chat; siempre devuelve `{ enviado, motivo, conversation_id }`. Sirve
  también para escribirle al dentista (lo usa `Avisar cambio al dentista`).
  Lee `.first()`, por eso las llamadas con varios ítems van en modo "cada
  ítem" o dentro de un loop.
- `Enviar recordatorios de turnos` (plan archivado
  `Archivo/Recordatorios/planes/2026-10-16.md`) es el molde de R5: reserva
  antes de mandar, "ahora" como parámetro, avisos por Telegram que no
  cortan el lote, sin reintentos.
- Etiqueta `necesita-dentista`: la pone `Derivar a dentista` (nodo 03) y la
  saca `Devolver charla al bot` (nodo 09).

## Alternativas descartadas

- **Marcar "volvió" desde Agendar turno** (pasarle un `caso_id`): obliga a
  tocar 4 workflows de turnos que hoy esperan a los temas 50 y 54, y no
  cubre al paciente que saca turno hablando con el dentista. Se deduce de la
  base (D4).
- **Que el Cerebro detecte las consultas sin turno en el momento**: no sabe
  que el paciente se fue; eso solo se ve con el tiempo. Se clasifica a las
  8 h con un modelo chico (R4.5).
- **Un solo workflow con todo**: ~40 nodos, imposible de probar por partes
  con hora inventada. Se separó en orquestador + 3 sub-workflows (D3).
- **Textos en una tabla**: Dueño decidió que los escribe el sistema (11) y
  con Meta van a ser plantillas fijas; una tabla no ahorra nada hoy. Quedan
  en el Code `Armar mensaje`, en un solo lugar.
- **Retomar la tanda entera después de un "ahora no"**: insistente (D6).
- **Guardar "ya le pregunté el permiso"**: hace falta una herramienta más
  para algo que se resuelve preguntando de nuevo en el próximo turno (D2).
- **Mirar el asignado de Chatwoot**: hay charlas asignadas a Dueño de forma
  fija (`chatwoot_agent_id` del 36); se mira solo la etiqueta (D10).

## Riesgos que quedan

- "Faltó" depende de los crons del cierre de día (paso 46 de stock). Hasta
  que se prendan, nadie queda `ausente`.
- El costo por mensaje es estimado (D11). Se corrige con la primera factura.
- El clasificador puede marcar mal una charla; el daño es un mensaje de
  más, uno solo, dentro de las 24 h. Si pasa seguido, se ajusta el prompt.
- Zona horaria escrita a mano en `Validar pedido` (R1) y en la nota del
  Cerebro como respaldo, igual que el resto del sistema (se resuelve con el
  plan de portugués).
