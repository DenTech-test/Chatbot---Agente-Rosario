# Plan — Limpieza de `mensajes_historial` (resumir y purgar)

## 1. Instrucción original / contexto

`mensajes_historial` (Postgres/Supabase) guarda cada mensaje de usuario y de
agente desde el inicio del proyecto. Desde el 2026-07-27 **ya no es la
fuente de memoria del bot** — eso lo reemplazó `Postgres Chat Memory`
(tabla `n8n_chat_histories`, ver
`Archivo/cerebro del agente/nodes/09-ai-agent.md`). Hoy `mensajes_historial`
es puramente un log/auditoría, y crece sin límite porque nunca se borra
nada.

Decisión tomada con Dueño (2026-08-05): implementar un enfoque híbrido —
retención cruda acotada + resumen estructurado permanente — en vez de (a)
borrado simple por antigüedad sin criterio, o (b) un agente que decide
mensaje por mensaje qué borrar.

**Por qué se descartaron las otras dos opciones:**
- **Borrado simple por antigüedad**: pierde el 100% de la info útil (qué
  turno se gestionó, con quién, aclaraciones del cliente) apenas se cumple
  el plazo. Simple de construir, pero el resultado a largo plazo es peor.
- **Agente que decide qué mensaje borrar y cuál no**: mayor riesgo — una
  decisión de relevancia equivocada sobre un mensaje aislado es
  irreversible, y para un log de auditoría (ej. resolver un reclamo de un
  paciente) la fragmentación de "algunos mensajes sí, otros no" es peor que
  tener un resumen completo y consistente de toda la conversación.

## 2. Buenas prácticas / decisiones de diseño

- **Ventana de retención cruda: 90 días.** Mientras una conversación tiene
  menos de 90 días, sus mensajes quedan intactos en `mensajes_historial` —
  es la ventana donde más probable es necesitar auditar algo (reclamo
  reciente, revisar qué se dijo). No se toca nada dentro de esa ventana.
- **Resumen, no selección**: al cumplirse los 90 días, un solo llamado a IA
  resume la conversación **completa** (no decide mensaje por mensaje) en
  campos estructurados: nombre del cliente, teléfono, turnos gestionados
  (tipo de acción, fecha/hora, dentista, tratamiento, estado final) y
  aclaraciones importantes que haya dado el cliente. El resumen se guarda
  en una tabla nueva que **nunca se borra**.
- **Orden estricto resumen → borrado**: el borrado de los mensajes crudos
  de una conversación solo debe ejecutarse después de confirmar que el
  INSERT del resumen fue exitoso. En n8n esto se logra con el orden
  secuencial normal de los nodos (si el INSERT del resumen falla, el nodo
  tira error y por comportamiento default de n8n el workflow se detiene ahí
  — el DELETE no llega a correr). No hace falta lógica adicional de
  control, pero si se agrega manejo de errores custom más adelante, hay que
  preservar esta garantía de orden.
- **Frecuencia de corrida: diaria, de madrugada** (ej. 03:00 hora Argentina)
  — mismo patrón de horario baja-actividad que se pensaba usar para
  `Calendario - Recordatorios`.
- **Procesar una conversación a la vez** (loop), no todas juntas en un solo
  query de texto — evita mezclar mensajes de conversaciones distintas en un
  mismo prompt al armar el transcript, y limita el tamaño de cada llamado a
  IA.
- **Modelo de IA**: mismo modelo ya usado y validado en el proyecto para
  tareas de texto, `gpt-4.1-mini` (ver
  `Archivo/cerebro del agente/nodes/08-openai-chat-model.md`) — económico y
  ya probado con buen instruction-following, no hace falta un modelo más
  grande para una tarea de extracción/resumen estructurado.
- **Credenciales a reutilizar** (no crear nuevas): `Postgres account` (id
  `4ITzgBXmID6eug6l`) para los nodos Postgres, `OpenAI account` (id
  `zZhU9jyhIcYQ8Kpa`) para el nodo de resumen.

## 3. Servicio nuevo a dar de alta antes de construir el flujo

Tabla nueva en Supabase, `resumenes_conversaciones`. Dueño debe crearla a
mano en Supabase antes de armar el workflow en n8n:

```sql
CREATE TABLE resumenes_conversaciones (
  id BIGSERIAL PRIMARY KEY,
  conversation_id TEXT NOT NULL,  -- confirmar tipo exacto contra mensajes_historial.conversation_id antes de crear (puede ser bigint en vez de text)
  telefono TEXT,
  resumen TEXT NOT NULL,
  cantidad_mensajes_originales INTEGER,
  fecha_generado TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_resumenes_conversation_id ON resumenes_conversaciones(conversation_id);
```

Permisos: mismo patrón de mínimo privilegio ya usado para
`turnos`/`tratamientos`/`n8n_chat_histories` — dar a `n8n_app` solo
`SELECT, INSERT` sobre esta tabla (no necesita `UPDATE`/`DELETE`, los
resúmenes no se editan ni se borran).

```sql
GRANT SELECT, INSERT ON resumenes_conversaciones TO n8n_app;
GRANT USAGE, SELECT ON SEQUENCE resumenes_conversaciones_id_seq TO n8n_app;
```

## 4. Nodos, parámetros y credenciales definidos

Workflow nuevo: `Limpieza - Resumir y purgar mensajes_historial`.

### Nodo: Schedule Trigger (`n8n-nodes-base.scheduleTrigger`)

Dispara la corrida diaria de limpieza.

**Parámetros:**
| Campo | Valor |
|---|---|
| Trigger Rules → Interval | Días |
| Trigger Rules → Días entre corridas | 1 |
| Trigger Rules → Hora del disparo | 03:00 (hora Argentina — confirmar timezone del proyecto n8n) |

**Credencial:** ninguna.
**Conecta a:** Conversaciones a archivar.

### Nodo: Conversaciones a archivar (`n8n-nodes-base.postgres`, v2.6)

Encuentra las conversaciones con más de 90 días de inactividad que todavía
no tienen resumen generado.

**Parámetros:**
| Campo | Valor |
|---|---|
| Operación | Execute Query |

**Query:**
```sql
SELECT conversation_id, telefono, MAX(created_at) AS ultimo_mensaje, COUNT(*) AS cantidad_mensajes
FROM mensajes_historial
WHERE conversation_id NOT IN (SELECT conversation_id FROM resumenes_conversaciones)
GROUP BY conversation_id, telefono
HAVING MAX(created_at) < NOW() - INTERVAL '90 days';
```

**Credencial:** `Postgres account` (id `4ITzgBXmID6eug6l`).
**Conecta a:** Loop conversaciones (Split in Batches).

### Nodo: Loop conversaciones (`n8n-nodes-base.splitInBatches`)

Procesa una conversación a la vez para no mezclar transcripts de
conversaciones distintas en un mismo prompt.

**Parámetros:**
| Campo | Valor |
|---|---|
| Batch Size | 1 |

**Credencial:** ninguna.
**Conecta a:** (rama "loop") Traer mensajes de la conversación. (rama
"done") nada — fin del workflow.

### Nodo: Traer mensajes de la conversación (`n8n-nodes-base.postgres`, v2.6)

**Parámetros:**
| Campo | Valor |
|---|---|
| Operación | Execute Query |

**Query:**
```sql
SELECT rol, contenido, created_at
FROM mensajes_historial
WHERE conversation_id = $1
ORDER BY created_at ASC;
```

**Query replacement:** `{{ [ $json.conversation_id ] }}` (array real — mismo
patrón que `06-guardar-mensaje-del-usuario.md`, para no truncar texto con
comas).

**Credencial:** `Postgres account`.
**Conecta a:** Armar transcript.

### Nodo: Armar transcript (`n8n-nodes-base.code`, v2)

Consolida las filas de esta conversación en un solo texto, mismo patrón que
usaba `Preparar entrada` antes de la limpieza del 2026-08-05.

**Parámetros:**
| Campo | Valor |
|---|---|
| Modo | Run Once for All Items |
| Lenguaje | JavaScript |

**Código:**
```js
const rows = $input.all().map(item => item.json);
const transcript = rows.map(r => `${r.rol}: ${r.contenido}`).join('\n');

return [{
  json: {
    conversation_id: $('Conversaciones a archivar').item.json.conversation_id,
    telefono: $('Conversaciones a archivar').item.json.telefono,
    cantidad_mensajes: rows.length,
    transcript
  }
}];
```

**Credencial:** N/A.
**Conecta a:** Generar resumen.

### Nodo: Generar resumen (`@n8n/n8n-nodes-langchain.openAi` o `lmChatOpenAi` + prompt simple — confirmar disponibilidad exacta del nodo con `search_nodes` al momento de construir)

Genera el resumen estructurado de la conversación completa.

**Parámetros:**
| Campo | Valor |
|---|---|
| Modelo | `gpt-4.1-mini` |
| Prompt / mensaje | Ver abajo |

**Prompt (system o mensaje único, a definir contra la interfaz real del nodo elegido):**
```
Resumí esta conversación entre un paciente y el bot de WhatsApp de una clínica dental. Devolvé SOLO estos datos, en texto breve y claro (no JSON, no markdown):

- Nombre del paciente (si se mencionó).
- Teléfono (si difiere del que ya tenemos: {{ $json.telefono }}).
- Turnos gestionados: tipo de acción (agendado/cancelado/reagendado), fecha y hora, dentista, tratamiento, estado final.
- Aclaraciones importantes que haya dado el paciente (alergias, pedidos especiales, quejas, etc.).

Si algo no aparece en la conversación, omitilo — no inventes datos.

Conversación:
{{ $json.transcript }}
```

**Credencial:** `OpenAI account` (id `zZhU9jyhIcYQ8Kpa`).
**Conecta a:** Guardar resumen.

### Nodo: Guardar resumen (`n8n-nodes-base.postgres`, v2.6)

**Parámetros:**
| Campo | Valor |
|---|---|
| Operación | Execute Query |

**Query:**
```sql
INSERT INTO resumenes_conversaciones (conversation_id, telefono, resumen, cantidad_mensajes_originales)
VALUES ($1, $2, $3, $4);
```

**Query replacement:** `{{ [ $('Armar transcript').item.json.conversation_id, $('Armar transcript').item.json.telefono, $json.output ?? $json.text, $('Armar transcript').item.json.cantidad_mensajes ] }}`
(ajustar el nombre exacto del campo de salida del nodo de IA — `$json.output`/`$json.text` según cuál se termine usando — al momento de construir, con `get_node` para confirmar).

**Credencial:** `Postgres account`.
**Conecta a:** Purgar mensajes crudos.

### Nodo: Purgar mensajes crudos (`n8n-nodes-base.postgres`, v2.6)

Solo corre si el nodo anterior (Guardar resumen) tuvo éxito — comportamiento
default de n8n (detener el workflow ante error), no requiere lógica extra.

**Parámetros:**
| Campo | Valor |
|---|---|
| Operación | Execute Query |

**Query:**
```sql
DELETE FROM mensajes_historial WHERE conversation_id = $1;
```

**Query replacement:** `{{ [ $('Armar transcript').item.json.conversation_id ] }}`

**Credencial:** `Postgres account`.
**Conecta a:** Loop conversaciones (vuelve al loop, para procesar la
siguiente conversación).

## 5. Checklist de ejecución (para la próxima sesión)

- [ ] Confirmar en Supabase el tipo exacto de `mensajes_historial.conversation_id`
      (para que `resumenes_conversaciones.conversation_id` matchee).
- [ ] Crear tabla `resumenes_conversaciones` (SQL sección 3).
- [ ] Otorgar permisos mínimos a `n8n_app` sobre la tabla nueva (SQL sección 3).
- [ ] Construir el workflow `Limpieza - Resumir y purgar mensajes_historial`
      en n8n siguiendo la sección 4, nodo por nodo (modo profesor).
- [ ] Confirmar con `search_nodes`/`get_node` (MCP, solo lectura) el nombre
      exacto del nodo de IA a usar y el campo real de su salida, antes de
      armar la query de "Guardar resumen".
- [ ] Probar con 1-2 conversaciones de prueba (bajar temporalmente el
      intervalo de 90 días a algo chico, ej. 1 minuto, para poder probar sin
      esperar) antes de dejarlo corriendo en producción con el intervalo real.
- [ ] Una vez confirmado que funciona: escribir las notas de nodo
      (`nodos/nodos-Limpieza de historial/`), `index/index-Limpieza de
      historial.md` y `project status/node-list-Limpieza de historial.md`
      siguiendo el flujo de trabajo normal del proyecto (ver `AGENTS.md`).
