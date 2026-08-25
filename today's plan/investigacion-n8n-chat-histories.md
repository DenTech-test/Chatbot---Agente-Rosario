# Plan — Investigación previa: qué hacer con `n8n_chat_histories`

## 1. Instrucción original / contexto

Surgió al cerrar el flujo `Limpieza - Resumir y purgar mensajes_historial`
(2026-08-05, ver `today's plan/limpieza-historial.md`): `n8n_chat_histories`
(tabla que usa el nodo `Postgres Chat Memory` de `Cerebro del agente`)
tiene el mismo problema de crecimiento sin límite que tenía
`mensajes_historial` antes de esa limpieza, y todavía no se hizo nada al
respecto (ver `futuras mejoras/limpieza-n8n-chat-histories.md` para el
razonamiento inicial: probablemente alcance con borrado simple por
antigüedad, sin resumen, porque el contenido ya queda resumido vía
`mensajes_historial`/`resumenes_conversaciones` para la misma
`conversation_id`).

Dueño decidió (2026-08-05) que esto no se diseña todavía — primero hace
falta una **investigación previa** (no a fondo, solo juntar la información
necesaria para poder decidir el enfoque después): esquema real de la
tabla, cómo se guardan los datos, a qué está conectada, cuál es el
objetivo real que cumple hoy. Recién con eso resuelto se define el enfoque
de limpieza en una sesión futura.

## 2. Prerrequisito: acceso de lectura a Supabase vía MCP

Dueño va a conectar un servidor MCP de Supabase para que Claude pueda leer
tablas/esquemas directamente (sin necesidad de que Dueño copie/pegue
resultados de queries a mano). Alcance acordado: **solo lectura** — mismo
criterio que ya se usa con el MCP de n8n (ver `REFERENCES.md` → "Uso del
MCP de n8n"). Dueño sigue siendo el único que escribe/edita datos o
esquema en Supabase directamente.

Esta conexión la configura Dueño (no es algo que Claude pueda activar
desde acá). Este plan queda bloqueado hasta que el MCP esté disponible.

## 3. Checklist de investigación (una vez conectado el MCP de Supabase)

- [x] Esquema completo de `n8n_chat_histories`: columnas exactas, tipos,
      si existe alguna columna de fecha/timestamp (`created_at` o
      similar) — esto es lo que decide si se puede purgar por antigüedad
      directamente o si hay que cruzar por otra tabla.
- [x] Confirmar cómo se relaciona `session_id` de esa tabla con
      `conversation_id` de `mensajes_historial`/`resumenes_conversaciones`
      (¿mismo valor exacto? ¿mismo tipo de dato?).
- [x] Confirmar el rol real de la tabla en el flujo `Cerebro del agente`:
      qué lee/escribe el nodo `Postgres Chat Memory` exactamente, qué pasa
      si se borran filas de una sesión vieja (¿algún riesgo de romper una
      conversación activa si se borra por error una sesión que todavía
      está en curso?).
- [x] Volumen actual de filas / crecimiento aproximado, para dimensionar
      qué tan urgente es esto en la práctica (dato que hoy no tenemos,
      ver la duda de Dueño sobre carga mensual de mensajes).
- [ ] Con todo lo anterior confirmado, recién ahí definir el enfoque de
      limpieza (probablemente borrado simple por antigüedad, sin paso de
      IA — a confirmar una vez visto el esquema real) y armar el plan de
      construcción correspondiente, siguiendo el flujo de trabajo normal
      de `AGENTS.md` ("Construcción nueva").

## 4. Hallazgos (2026-08-10, MCP de Supabase + n8n en modo lectura)

**Esquema real de `n8n_chat_histories`** (RLS deshabilitado, ver aparte):
| Columna | Tipo |
|---|---|
| `id` | `integer`, PK, autoincremental |
| `session_id` | `character varying` |
| `message` | `jsonb` (formato LangChain: `{type, content, tool_calls, ...}`) |

**No existe ninguna columna de fecha/timestamp.** A diferencia de
`mensajes_historial` (que sí tiene `created_at`), acá no hay forma directa
de saber "hace cuánto" fue un mensaje — cualquier purga por antigüedad
tiene que inferirse cruzando por otra tabla, no por un `WHERE` directo
sobre esta.

**Relación `session_id` ↔ `conversation_id`**: confirmada 1:1 para
sesiones reales del "Cerebro del agente" — el nodo `Postgres Chat Memory`
tiene `sessionKey: {{ $json.conversationId.toString() }}`. Verificado con
datos reales: `session_id = '7'` tiene 111 filas en `mensajes_historial`
con `conversation_id = '7'`. **Ojo**: no todos los `session_id` de la
tabla son `conversation_id` reales — hoy conviven con 5 sesiones de prueba
sueltas (`test-asesor-1` a `test-asesor-5`, de pruebas manuales del
workflow "Asesor dentista" corrido suelto el 2026-08-10) que nunca van a
matchear contra `mensajes_historial`. Cualquier lógica de purga que cruce
por `conversation_id` tiene que contemplar que puede no encontrar match, y
no debe interpretar eso como "hay que borrar" sin más.

**Rol real de la tabla**: es la memoria real que usa el `AI Agent` de
"Cerebro del agente" vía `Postgres Chat Memory` (`contextWindowLength:
25`). Ya existe un flujo activo, `Limpieza - Purgar memoria
n8n_chat_histories` (`nodos/nodos-Limpieza de memoria/`, archivado en
`Archivo/Limpieza de memoria/`), que mantiene cada sesión por debajo de 25
mensajes corriendo cada 10 minutos — ese problema (una sesión individual
creciendo sin límite) **ya está resuelto**, no es lo que falta acá.
**Riesgo real de borrar una sesión**: si se borra *parcialmente* (algunos
mensajes viejos sueltos) puede cortar en medio de un par
`assistant(tool_calls)` → `tool` y reproducir el error 400 de OpenAI ya
documentado — por eso el flujo existente usa lógica de "corte seguro". Si
en cambio se borrara la sesión **completa** (todas sus filas), ese riesgo
no existe (no queda ningún mensaje huérfano) — el único efecto es que la
próxima vez que esa persona escriba, el bot arranca sin memoria de
conversaciones anteriores.

**Volumen actual**: 74 filas totales, **7 sesiones distintas** — solo 2
corresponden a pacientes reales (`session_id '7'`: 15 mensajes actuales,
`'5'`: 2 mensajes), las otras 5 son las sesiones de prueba mencionadas
arriba. El máximo de mensajes en cualquier sesión es 22 (por debajo del
umbral de 25 gracias al flujo de limpieza ya activo). Volumen mínimo,
consistente con una clínica recién arrancando — no hay urgencia práctica
todavía.

**Lo que queda sin resolver, para cuando se diseñe el enfoque**: el
problema real no es que una sesión crezca sin límite (ya resuelto por el
flujo de 10 minutos), sino que el **número de sesiones** crece sin límite
— cada paciente que alguna vez escribió deja hasta 25 mensajes guardados
para siempre, aunque nunca vuelva. Sin columna de fecha en esta tabla, la
señal más confiable de "esta sesión ya no hace falta" es indirecta: cruzar
`session_id` contra `mensajes_historial`/`resumenes_conversaciones` — si
esa conversación ya fue resumida y purgada allá (90+ días inactiva,
confirmado por el flujo "Limpieza de historial"), es señal segura de que
también se puede borrar la sesión completa acá, sin el riesgo del corte
parcial. Esto es solo una observación de la investigación, no una decisión
tomada — el enfoque se define en la próxima sesión.

## 5. Estado

**Investigación completa** (2026-08-10). Falta el último ítem del
checklist: definir el enfoque de limpieza con Dueño y armar el plan de
construcción — queda para una sesión futura, tal como se acordó
originalmente (no se diseña en la misma sesión que se investiga).

**Purga manual puntual (2026-08-10)**: se detectó que la tabla
`n8n_chat_histories` tiene `tableowner = n8n_app` — el SQL Editor de
Supabase no tiene permisos para tocarla directamente (mismo rol que usa la
credencial `Postgres account` en n8n). Dueño borró las 5 sesiones de
prueba sueltas del "Asesor dentista" (`session_id LIKE 'test-asesor-%'`,
57 filas) ejecutando el workflow `My workflow` (id n8n `8dHSBzC4XaFsocvg`,
proyecto "DenTech UY") con la query actualizada, en vez de vía SQL Editor.
Las 2 sesiones reales (`session_id '5'` y `'7'`, esta última conversación
activa de hoy con un paciente real) se dejaron intactas a propósito. Nota
para cuando se diseñe el enfoque de limpieza definitivo: cualquier
operación de escritura sobre esta tabla (incluida una futura
`ALTER TABLE` si se agrega columna de fecha) tiene el mismo problema de
ownership y debe hacerse vía un nodo Postgres en n8n con la credencial
`Postgres account`, no desde el SQL Editor de Supabase.
