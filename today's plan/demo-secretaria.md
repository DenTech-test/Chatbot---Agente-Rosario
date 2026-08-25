# Alcance demo secretaria — qué falta antes de la prueba con los dentistas

## Contexto

Dueño tiene que entregar una demo al equipo de dentistas dentro de 2 días y
medio (pedido hecho 2026-08-09) para que la prueben. Para esta primera etapa
el agente tiene que cumplir un rol de **secretaria de consultorio** — ya
están construidas las funciones núcleo de agenda (agendar/reagendar/
cancelar/consultar disponibilidad/consultar mis turnos). El pedido de esta
sesión fue: mapear el abanico completo de tareas que hace una secretaria de
consultorio real, compararlo contra el estado real del bot (no solo contra
lo documentado, sino contra el flujo `Cerebro del agente` tal cual está hoy
en n8n) y separar qué es estructural/bloqueante de la demo de lo que son
simples detalles de funcionamiento (tono, redacción, etc. — explícitamente
fuera de este análisis por pedido de Dueño).

## Alcance

**Incluido en este análisis:**
- Mapeo del abanico de tareas de una secretaria de consultorio dental.
- Comparación función por función contra el estado real del bot.
- Hallazgos que pueden romper la demo delante de los dentistas (no simples
  gustos de tono).
- Una priorización propuesta de qué atacar en los 2.5 días restantes.

**Explícitamente fuera de esta etapa** (quedan como funciones futuras, no
bloquean la demo si faltan):
- Bloqueo de franjas horarias (vacaciones/ausencias del dentista).
- Reprogramación masiva.
- Derivación activa a un dentista (que se entere de que el bot no pudo
  resolver algo) — hoy el único fallback es "llamá al teléfono de la
  clínica".
- Recordatorios automáticos 24h/2h antes del turno.
- Rol "dueño" (Dueño) para ver la agenda de cualquier dentista.
- Triage de urgencias.

## Decisiones (con el porqué)

### 1. Mapeo de funciones de secretaria vs. estado real del bot

Abanico completo de tareas de una secretaria de consultorio, agrupado, y
estado de cada una contra el bot real:

**Agenda (núcleo)**
| Función | Estado |
|---|---|
| Agendar turno (con negociación de horario/dentista alternativo) | ✅ Funciona |
| Reagendar turno (misma negociación) | ✅ Funciona |
| Cancelar turno | ✅ Funciona |
| Consultar disponibilidad antes de prometer horario | ✅ Funciona, nunca inventa |
| Paciente consulta sus turnos vigentes | ✅ Funciona |
| Bloquear franja horaria (vacaciones del dentista) | 🟡 Recién arrancado — 1 solo nodo armado en n8n, no funcional |
| Reprogramación masiva | ⬜ No empezado |

**Atención al dentista (administración interna)**
| Función | Estado |
|---|---|
| Dentista consulta su propia agenda | 🟡 Construido, bug de "0 turnos" corregido, sin reprobar por chat ni terminar de documentar |
| Distinguir paciente vs. dentista y responder distinto | ✅ Funciona |
| Rol dueño (vos) para ver cualquier agenda | ⬜ No existe |

**Información al paciente**
| Función | Estado |
|---|---|
| Horario/dirección/teléfono de la clínica | 🟡 El bot responde, pero con datos de placeholder (inventados) |
| Tratamientos y precios reales | 🔴 Solo hay un tratamiento de prueba cargado |
| Qué traer / preparación previa | ⬜ No contemplado en el prompt |

**Triage / derivación**
| Función | Estado |
|---|---|
| Reconocer una urgencia y priorizarla | ⬜ No contemplado en las reglas actuales |
| Derivación activa a un dentista (que se entere) | ⬜ No existe |
| Handoff pasivo (si un humano responde manual, el bot se calla 15 min) | ✅ Funciona |

**Comunicación**
| Función | Estado |
|---|---|
| Tono cálido, mensajes cortos tipo WhatsApp | ✅ Implementado (frases reales de Dentista B/Dentista A siguen como placeholder — detalle de tono, no bloqueante) |
| Entender texto y audio | ✅ Funciona |
| Agrupar mensajes seguidos antes de responder | ✅ Funciona |

**Seguimiento**
| Función | Estado |
|---|---|
| Recordatorios automáticos 24h/2h antes | ⬜ No está activo |
| Seguimiento post-tratamiento | ⬜ No contemplado |

**Por qué**: separar lo estructural (rompe o no la demo) de los detalles de
tono era la condición explícita que puso Dueño para este repaso — sin esta
tabla no se puede distinguir "falta" de "no me gusta cómo suena".

### 2. Hallazgos bloqueantes encontrados

Dos problemas concretos que sí pueden romper la demo, más allá de cualquier
función faltante:

1. **Contradicción real en el prompt que ya está en producción.** El bloque
   de ejemplos del `systemMessage` del nodo `AI Agent` (confirmado
   idéntico entre `prompt de agentes/cerebro/prompt-cerebro.md` y lo
   desplegado en n8n) le muestra al bot que ante "quería sacar un turno"
   debe derivar por teléfono, y ante "cuánto sale el blanqueamiento" debe
   ofrecer pasar el teléfono. Son ejemplos de antes de que "Agendar turno"
   estuviera conectado, y hoy contradicen la Regla 1 del mismo prompt (que
   sí sabe agendar). Riesgo concreto: que el bot derive por teléfono en vez
   de agendar delante de un dentista probando el flujo básico.
2. **Datos de la clínica inventados.** Dirección, teléfono y 2 de los 4
   dentistas (`Dentista3`, `Dentista4`) son placeholders, y solo hay un
   tratamiento de prueba cargado (sin precios). Si un dentista pregunta por
   su propia dirección, su propio nombre o sus propios tratamientos, el bot
   va a decir algo obviamente falso delante de quien mejor lo puede notar.
   **Movido a plan propio**: `today's plan/llenar-datos-consultorio.md`
   (2026-08-10) — ahí vive el checklist concreto de qué reemplazar y dónde,
   además del alta de cada dentista como agente de Chatwoot (tema
   relacionado, surgido después de este análisis).

**Por qué**: son los dos únicos hallazgos que pueden hacer que el bot se
vea "roto" (no solo "incompleto") frente a los dentistas — el resto de lo
que falta son funciones ausentes, que se pueden presentar como roadmap sin
que la demo se caiga.

### 3. Priorización propuesta para los 2.5 días restantes (pendiente de confirmar con Dueño)

**Lo vital antes de la demo:**
1. Sacar/corregir los ejemplos contradictorios del prompt.
2. Cargar los datos reales de la clínica (dirección, teléfono, horarios,
   los 4 dentistas, tratamientos con precio/duración).
3. Cerrar "Consultar agenda propia" (reprobar por chat) — es la función que
   más van a probar los propios dentistas.
4. Confirmar "Cancelar turno" por chat con datos reales.
5. Una ronda de prueba end-to-end (agendar → reagendar → cancelar →
   consultar) con los datos ya cargados.

**Se puede dejar afuera de esta etapa y comunicarlo como roadmap:**
Bloqueo de horario, reprogramación masiva, derivación activa a humano,
recordatorios automáticos, rol dueño, triage de urgencias.

**Por qué**: con 2.5 días, conviene gastar el tiempo en lo que puede
romper la demo (bugs/datos falsos) antes que en construir funciones nuevas
que los dentistas pueden no llegar a probar en una primera ronda.

**Nota**: esta priorización es una propuesta de Claude, todavía no
confirmada por Dueño — es el primer punto a resolver al retomar este plan.

## Próximos pasos

1. Dueño confirma o ajusta la priorización del punto 3 de "Decisiones".
2. Una vez confirmada: arrancar por lo más rápido de resolver primero
   (sacar el bloque de ejemplos contradictorio del prompt y cargar los
   datos reales de la clínica).
3. Cerrar "Consultar agenda propia" (reprobar por chat, terminar
   documentación en `nodos/`, `project status/node-list-`, `index/`).
4. Confirmar "Cancelar turno" con datos reales por chat.
5. Ronda de prueba end-to-end completa antes de la demo.
6. ~~Ajustar tono/ortografía del prompt para escritura informal de
   WhatsApp: sin signo de apertura ¿/¡, tildes inconsistentes salvo
   ambigüedad de significado, mayúscula inicial siempre — sin sonar
   informal en el vocabulario (nada de "bro"/"amigo"). Hecho en
   `prompt de agentes/cerebro/prompt-cerebro.md` (secciones `TONO` y
   `EJEMPLOS`), 2026-08-09. Pendiente: pegar el cambio en el
   `systemMessage` del nodo `AI Agent` en n8n y probar por chat (queda
   para después, según lo pedido).~~

## Verificación

- Mandar "quiero sacar un turno" por chat y confirmar que el bot agenda
  directo, sin derivar por teléfono.
- Preguntar la dirección/teléfono/horarios reales y confirmar que
  coinciden con los datos reales de Dentech (no con los placeholder
  actuales).
- Preguntar por un tratamiento real (no "Consulta de prueba") y confirmar
  que el bot lo reconoce.
- Como dentista, preguntar "qué tengo hoy" y confirmar que devuelve la
  agenda real agrupada por día.
- Cancelar un turno real de punta a punta por chat y confirmar que se
  borra de Supabase y del Google Calendar correspondiente.
