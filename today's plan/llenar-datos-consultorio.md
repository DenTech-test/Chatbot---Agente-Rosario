# Llenar datos del consultorio

## Contexto

Dos cosas quedaron pendientes, ninguna de desarrollo en n8n, ambas
bloqueantes para llevar el bot a producción real (no para seguir probando
funciones nuevas, que sí puede seguir con datos de prueba):

1. **Datos reales de la clínica.** Los prompts de "Cerebro del agente" y
   "Asesor Dentista" tienen datos placeholder (nombre de la clínica,
   dirección, teléfono, horarios, tratamientos, y 2 de los 4 dentistas con
   nombre inventado) — ya detectado como hallazgo bloqueante en
   `demo-secretaria.md` ("Datos de la clínica inventados"), retomado acá
   como plan propio en vez de quedar suelto en ese análisis.

**Nota (2026-08-17)**: `demo-secretaria.md` se dio por cubierto — de sus 5
puntos "vital antes de la demo", los 3 de desarrollo (prompt sin ejemplos
contradictorios, "Consultar agenda propia", "Cancelar turno") ya están
resueltos por trabajo posterior, y los otros 2 (datos reales + ronda de
prueba end-to-end) viven de acá en más acá y en `pruebas-restantes.md`. No
hace falta volver a abrir `demo-secretaria.md` — todo lo que quedaba
pendiente de ahí está reflejado en estos dos documentos.
2. **Alta de cada dentista como agente de Chatwoot.** Surgió al validar el
   mecanismo de asignación (`meta.assignee`) durante las pruebas de
   handoff bot-humano del 2026-08-10 (ver `asesor-dentista.md`): hoy solo
   Dueño tiene usuario de Chatwoot, así que ningún dentista puede
   asignarse una conversación a sí mismo todavía, aunque el mecanismo del
   lado del bot ya esté probado y funcionando.

## Decisiones (con el porqué)

### 1. Un solo plan para los dos temas, no dos planes separados
Datos de la clínica y alta de agentes en Chatwoot son tareas de naturaleza
distinta (contenido vs. configuración de cuenta), pero comparten la misma
característica: son prerrequisitos no técnicos para producción que no
requieren tocar n8n, y ambos dependen de que Dueño aporte información que
Claude no tiene (datos reales de la clínica, quién de los dentistas ya
tiene o no usuario de Chatwoot).

**Por qué**: agruparlos evita que uno de los dos quede olvidado en un plan
que ya se archivó por otro motivo (como pasó con el hallazgo de datos
inventados, que quedó mencionado dentro de `demo-secretaria.md` sin un
lugar propio de seguimiento).

## Datos recolectados hasta ahora

Recibido por WhatsApp el 2026-07-06 (lista preliminar, sin duración, ya
superada por la ronda de preguntas de 2026-08-13 de abajo):

- Operatoria dental (arreglos convencionales)
- Restauraciones estéticas
- Incrustaciones y coronas
- Prótesis removibles
- Extracciones dentarias, incluye cirugía del 3er molar (muela de juicio)
- Endodoncias — **aclaración del dentista: "no nosotros, sino que mi
  hermano"**. Pendiente de confirmar quién es ese hermano: ¿es uno de los
  otros 3 dentistas ya listados (Dentista A/Dentista B/`Dentista3`/`Dentista4`) o
  una quinta persona todavía no contemplada en el sistema (`clientes`,
  Chatwoot)? Afecta directamente a `futuras mejoras/derivacion-a-dentistas.md`
  (sección "elegir el dentista específico según especialidad").
- Tratamiento de bruxismo mediante placas
- Blanqueamientos
- Limpiezas con alisado y pulido dental

### 2026-08-13 — respuestas al cuestionario de datos de la clínica

Dueño respondió el cuestionario (nombre, dirección, horarios, teléfono,
tratamientos con duración). Aplicado ya en `prompt-cerebro.md` y
`prompt-asesor-dentista.md`:

- **Nombre real**: {{NOMBRE_CLINICA}} (reemplaza "Dentech").
- **Dirección**: {{DIRECCION}}.
- **Tratamientos con duración** (reemplaza la lista preliminar de arriba y el
  placeholder `Consulta de prueba`), `tratamiento_id` asignado en orden para
  que coincida entre los dos prompts y Supabase:

  | `tratamiento_id` | Nombre | Duración |
  |---|---|---|
  | 1 | Limpiezas | 1 hora |
  | 2 | Restauraciones (arreglos) | 1 hora |
  | 3 | Blanqueamientos | 30 min |
  | 4 | Extracciones | 1 hora |
  | 5 | Extracciones muela de juicio | 2 horas |
  | 6 | Coronas e incrustaciones | 1 hora |
  | 7 | Prótesis | 30 min |
  | 8 | Tratamientos de conducto | 2 horas |
  | 9 | Placas bruxismo | 30 min |

  "Tratamientos de conducto" (id 8) lo hacen todos los dentistas salvo
  Dentista B y Dentista A. A diferencia de otros hallazgos de este plan, esto
  **ya se implementó** como regla del prompt (ver siguiente sección) en vez
  de quedar solo anotado — sigue faltando, eso sí, la versión general de
  este mecanismo (`futuras mejoras/derivacion-a-dentistas.md`, sección
  "elegir el dentista específico según especialidad") para cuando haya más
  de una excepción.

### 2026-08-13 (segunda parte) — quién respondió, y decisión de probar con los 4 dentistas a la vez

Dueño confirmó que quien respondió el cuestionario de horario/tratamientos
es **Dentista A** (`dentista_id` 9). Primera idea fue restringir el bot a
Dentista A únicamente hasta tener los otros 3 horarios; Dueño prefirió en
cambio activar los 4 dentistas ya, usando el horario de Dentista A como
horario compartido de prueba para los 4 (aunque no sea el real de cada
uno), para poder probar el enrutamiento por tratamiento con el grupo
completo en vez de agregar de a uno. Aplicado en `prompt-cerebro.md`:

- **Horarios**: los 4 dentistas usan el horario de Dentista A
  (martes/miércoles/jueves, 10 a 18) — el prompt deja explícito que es una
  aproximación temporal, no el horario real de Dentista B/Dentista3/
  Dentista4. En el nodo de código `Calcular slots libres` (n8n) esto no
  requiere ningún ajuste extra más allá del Paso C de la guía de abajo: la
  constante `HORARIO_ATENCION` ya es compartida por los 4 `dentista_id`
  (no hay tabla por dentista todavía, ver
  `futuras mejoras/horario-de-atencion-configurable.md`), así que aplicar
  el horario de Dentista A ahí automáticamente lo aplica a los 4. Cuando
  lleguen los horarios reales de los otros 3, recién ahí hace falta migrar
  a una tabla en Supabase.
- **Los 4 dentistas activos**: la tabla de dentistas de `prompt-cerebro.md`
  volvió a tener las 4 filas (Dentista A, Dentista B, Dentista3, Dentista4).
- **Exclusividad de tratamiento por dentista** (dato real, no aproximación):
  se agregó una tabla nueva "Restricciones por tratamiento" en
  `prompt-cerebro.md` — hoy con una sola fila, "Tratamientos de conducto"
  (id 8) no lo hacen Dentista A ni Dentista B, solo Dentista3/Dentista4.
- **Orden de preguntas cambiado**: antes el prompt conseguía dentista y
  tratamiento sin un orden fijo; ahora pide primero el **tratamiento** y
  recién después el **dentista** (filtrado por quién hace ese tratamiento
  según la tabla de restricciones). Pedido explícito de Dueño: evita
  preguntar "¿con qué dentista?" y descubrir después que ese dentista no
  hace el tratamiento pedido. Esto también se reflejó en el paso 3 de la
  regla 1 (chequeo cruzado): ahora solo llama a "Consultar disponibilidad"
  para los `dentista_id` que también hacen ese tratamiento, nunca para los
  que no.
- **`prompt-asesor-dentista.md`**: sin cambios — ese prompt no elige entre
  dentistas ni ofrece tratamientos nuevos, actúa siempre en nombre de quien
  escribe.

Teléfono y datos completos de dentistas (`Datos de dentistas` del
cuestionario: nombre completo, email, especialidad exclusiva de cada uno)
siguen pendientes igual que antes — sin cambios en esta parte. Mientras eso
no llegue, Dentista B/Dentista3/Dentista4 quedan activos en el bot pero con
nombre placeholder (los dos últimos) y horario ajeno (el de Dentista A) — bien
para que los 4 dentistas prueben el bot entre ellos, no listo todavía para
pacientes reales.

### 2026-08-13 (tercera parte) — verificación cruzada n8n + Supabase (MCP reconectado)

Con el MCP de Supabase reconectado, se verificó contra la instancia real (no
solo contra los archivos de referencia):

- **n8n**: confirmado con `n8n_get_workflow` (modo `filtered` y `active`)
  que los 3 workflows tienen la versión publicada al día — "Cerebro del
  agente" y "Asesor dentista" con el `systemMessage` de la v12/v13, y
  "Consultar disponibilidad" → `Calcular slots libres` con el
  `HORARIO_ATENCION` de Dentista A aplicado a los 4. Paso B y Paso C: hechos.
- **Supabase, tabla `tratamientos`**: confirmado, los 9 tratamientos reales
  están cargados con los mismos `id`/`duracion_minutos` que los prompts.
  Paso A: hecho.
- **Supabase, tabla `clientes` (rol=dentista)**: consultado directo —
  `id=9 Dentista A` (nombre y número reales), `id=10 Dentista B` (nombre real,
  **número todavía placeholder** `dentista-2`), `id=11 Dentista3` y
  `id=12 Dentista4` (nombre **y** número placeholder, `dentista-3`/
  `dentista-4`). Coincide con lo que ya reflejan los prompts — no hay
  desincronización entre n8n y Supabase, ambos lados están igual de
  incompletos.
- **Hallazgo nuevo**: el campo `numero` de `clientes` (el WhatsApp real con
  el que el sistema reconoce a cada dentista al escribir) es placeholder
  para Dentista B/Dentista3/Dentista4 — no es el mismo dato que el "teléfono
  de contacto" de la clínica que se preguntó en el cuestionario original,
  es el número con el que cada uno inicia sesión como dentista en el bot.
  **Bloqueante para que esos 3 prueben el bot**: mientras el `numero` de
  `clientes` no sea su WhatsApp real, el sistema no los va a reconocer como
  dentistas si escriben — antes de repartir el número a los 4, hace falta
  actualizar `numero` en `clientes` para `id` 10, 11 y 12 (pedirle a Dueño
  los 3 números reales; el `UPDATE` es directo una vez que los tenga).

El dentista avisó en 2026-07-06 que puede faltar algún tratamiento de la
lista preliminar — la lista con duración de 2026-08-13 se toma como la
vigente, pero si aparece alguno nuevo hay que agregarlo con el próximo
`tratamiento_id` libre (10 en adelante) en los tres lugares (Supabase +
los dos prompts).

**Preferencia de horario para cirugía** (extracciones, incluida la del 3er
molar): siempre que sea posible, agendarla a primera hora de la mañana o,
si no, a primera hora de la tarde (abarcando medio día). Esto es una regla
de negocio nueva, no contemplada hoy en ningún prompt ni en el cálculo de
disponibilidad — falta decidir cómo implementarla (¿restricción dura o
preferencia a la hora de ofrecer horarios?) antes de tocar `prompt-cerebro.md`
o el flujo de Calendario.

### Datos de la clínica

1. ✅ Dueño confirmó nombre de la clínica, dirección y tratamientos con
   duración (2026-08-13, ver sección de arriba). Todavía sin confirmar:
   horarios completos (por dentista), teléfonos de los 4 dentistas, y datos
   de dentistas (nombre real, email, especialidad) — sección "Datos de
   dentistas" del cuestionario, sigue pendiente.
2. ✅ Actualizado por Claude (2026-08-13, `prompt-cerebro.md` en su v12):
   nombre, dirección, tabla de tratamientos completa, los 4 dentistas
   activos, horario de Dentista A usado como horario compartido de prueba,
   tabla de "Restricciones por tratamiento" (conducto solo Dentista3/
   Dentista4), y orden tratamiento→dentista al agendar. También
   `prompt-asesor-dentista.md` (nombre de la clínica, tabla de
   tratamientos). Teléfono sigue `[PENDIENTE]` en ambos.
3. ⬜ **Dueño**: pegar ambos `systemMessage` actualizados en los nodos
   `AI Agent` reales de n8n ("Cerebro del agente" y "Asesor dentista") — ver
   guía paso a paso abajo.
4. ⬜ **Dueño**: en Supabase, reemplazar la tabla `tratamientos` por la lista
   real (hoy solo existe `id=1, "Consulta de prueba", 30 min`) — ver guía
   paso a paso abajo. Actualizar el `nombre` real de los `clientes` con `id`
   11 y 12 sigue bloqueado hasta tener los nombres reales de los 4
   dentistas.
5. ⬜ Ronda de prueba por chat: confirmar que el bot responde con los datos
   reales (ver Verificación) — recién después de los pasos 3, 4 y 6.
6. ✅ **Dueño** (2026-08-13): ajustó `HORARIO_ATENCION` en el nodo
   `Calcular slots libres` (workflow "Consultar disponibilidad") al horario
   de Dentista A (Paso C de la guía abajo).
7. ✅ Confirmado en Supabase (2026-08-17, `execute_sql` sobre `clientes`):
   Paso D corrido — `id=11` y `id=12` ya tienen `nombre` real (`María
   Emilia`, `Dentista D`) en vez de `Dentista3`/`Dentista4`. Nota menor: ambos
   nombres quedaron con un espacio final en la columna (`"Dentista C "`,
   `"Dentista D "`) — no afecta al bot (el prompt usa su propia tabla, no lee
   `clientes.nombre` para eso), pero conviene un `TRIM` si en algún momento
   se muestra ese campo tal cual desde Supabase.
8. ⬜ **Dueño**: en Supabase, actualizar el `numero` real (WhatsApp) de
   Dentista B/Dentista C/Dentista D — sigue placeholder (`dentista-2`,
   `dentista-3`, `dentista-4`, confirmado 2026-08-17). **Bloqueante**:
   mientras no sea su WhatsApp real, el sistema no los reconoce como
   dentistas si escriben — ver Paso E abajo.
9. ⬜ Teléfono de la clínica: sigue `[PENDIENTE]` en el prompt publicado en
   n8n (confirmado contra la instancia real 2026-08-17, `n8n_get_workflow`
   sobre "Cerebro del agente") — nunca llegó ese dato del cuestionario.
   Cuando Dueño lo pase, reemplazar el placeholder en `prompt-cerebro.md` y
   `prompt-asesor-dentista.md` y repetir el Paso B.
10. ⬜ Horarios reales por dentista (Dentista B, Dentista C, Dentista D):
    siguen usando el horario de Dentista A como aproximación de prueba, no el
    real de cada uno — pendiente de que Dueño los pase.

### Guía paso a paso para Dueño — aplicar lo ya cargado

Dos cosas para hacer vos mismo, ninguna urgente pero bloqueantes para que el
bot deje de usar los datos de Dentech en producción. El resto (horarios,
teléfono, dentistas) sigue pendiente de que respondas la parte que falta del
cuestionario — no hace falta esperar a eso para hacer estos dos pasos.

**Paso A — Supabase, tabla `tratamientos`:**

Intentaste borrar la fila placeholder (`id=1, "Consulta de prueba"`) desde
el table editor y Supabase lo bloqueó: hay un turno de prueba en `turnos`
que la referencia por FK (`turnos_tratamiento_id_fkey`). En vez de borrar,
corré esto en el **SQL Editor** de Supabase (no el table editor), que
reescribe esa misma fila en vez de borrarla y agrega el resto:

```sql
-- 1. Reescribe id=1 con el primer tratamiento real (el turno de prueba que
--    la referencia queda igual, ahora apuntando a un tratamiento real).
UPDATE tratamientos
SET nombre = 'Limpiezas', duracion_minutos = 60
WHERE id = 1;

-- 2. Inserta los 8 tratamientos reales restantes con id explícito, para
--    que coincidan con el tratamiento_id ya cargado en los dos prompts.
INSERT INTO tratamientos (id, nombre, duracion_minutos) VALUES
  (2, 'Restauraciones (arreglos)', 60),
  (3, 'Blanqueamientos', 30),
  (4, 'Extracciones', 60),
  (5, 'Extracciones muela de juicio', 120),
  (6, 'Coronas e incrustaciones', 60),
  (7, 'Prótesis', 30),
  (8, 'Tratamientos de conducto', 120),
  (9, 'Placas bruxismo', 30);

-- 3. Como se insertaron ids a mano, hay que avisarle a Postgres cuál es el
--    próximo id libre para que no choque con un futuro insert automático.
SELECT setval(pg_get_serial_sequence('tratamientos', 'id'), (SELECT MAX(id) FROM tratamientos));
```

(Columnas confirmadas contra la query real del nodo "Duración del
tratamiento": `id`, `nombre`, `duracion_minutos` — ver
`Archivo/Consultar disponibilidad/nodes/03-duracion-tratamiento.md`.)

**Paso B — n8n, pegar los prompts actualizados:**
1. Abrí el workflow "Cerebro del agente" (`5ap95dap1xBGUVTw`) → nodo
   `AI Agent` → campo "System Message" (adentro de "Options") → borrá todo
   y pegá el texto completo entre las líneas `---` de
   `prompt de agentes/cerebro/prompt-cerebro.md` (no el encabezado de
   metadata de arriba, ese es solo para vos).
2. Abrí el workflow "Asesor dentista" (`ATCmt3cnHKezcwZw`) → mismo campo →
   pegá el texto entre `---` de
   `prompt de agentes/asesor de dentista/prompt-asesor-dentista.md`.
3. Guardá (activar el workflow si estaba inactivo por la edición).

**Paso C — n8n, ajustar el horario en el nodo `Calcular slots libres`:**

Este nodo vive en el workflow "Consultar disponibilidad" (`O0HPAy2gzbT3uveh`,
lo llaman tanto "Cerebro del agente" como "Asesor dentista"). Es un nodo de
código (Code), no un `AI Agent` — no se pega un prompt, se edita JavaScript.

1. Abrí el workflow "Consultar disponibilidad" → nodo `Calcular slots libres`.
2. Cerca del principio del código vas a encontrar un bloque así (puede tener
   alguna línea más si ya se agregó la lógica de `hora_deseada`, no te
   preocupes por el resto del código, se toca solo este bloque):
   ```js
   const HORARIO_ATENCION = {
     // 0 = Domingo ... 6 = Sábado
     1: { inicio: '09:00', fin: '18:00' }, // Lunes
     2: { inicio: '09:00', fin: '18:00' }, // Martes
     3: { inicio: '09:00', fin: '18:00' }, // Miércoles
     4: { inicio: '09:00', fin: '18:00' }, // Jueves
     5: { inicio: '09:00', fin: '18:00' }, // Viernes
   };
   ```
3. Reemplazalo por este, con el horario real de Dentista A (los días que no
   están en la lista quedan cerrados automáticamente, es el mismo
   comportamiento que ya usa para sábado/domingo):
   ```js
   const HORARIO_ATENCION = {
     // 0 = Domingo ... 6 = Sábado
     2: { inicio: '10:00', fin: '18:00' }, // Martes
     3: { inicio: '10:00', fin: '18:00' }, // Miércoles
     4: { inicio: '10:00', fin: '18:00' }, // Jueves
   };
   ```
4. No toques nada más del código — el resto (cálculo de slots, de
   `hora_deseada_disponible`, etc.) sigue igual.
5. Guardá y activá el workflow si estaba inactivo por la edición.

**Recordatorio**: este cambio afecta a los 4 `dentista_id` por igual (es una
sola constante compartida, todavía no hay tabla por dentista) — es
justamente lo que buscás para esta ronda de prueba con los 4 juntos. Antes
de pasarle el bot a pacientes reales, migrar esto a una tabla en Supabase
con el horario real de cada uno.

**Paso D — Supabase, nombres reales de dentistas:**

Dueño pasó 4 nombres nuevos (de 5 que mandó, quedó "Camila" afuera sin
aplicar — ver sección de arriba). Ya apliqué Dentista C y Dentista D en
`prompt-cerebro.md` (v13, `dentista_id` 11 y 12). El MCP de Supabase está
en modo solo lectura, así que este `UPDATE` lo tenés que correr vos en el
**SQL Editor**:

```sql
UPDATE clientes SET nombre = 'Dentista C' WHERE id = 11 AND rol = 'dentista';
UPDATE clientes SET nombre = 'Dentista D' WHERE id = 12 AND rol = 'dentista';
```

Después de correrlo, hay que volver a pegar `prompt-cerebro.md` (Paso B) en
el nodo `AI Agent` de "Cerebro del agente" si todavía no lo hiciste con la
v13 — la versión que está publicada ahora en n8n tiene los nombres viejos
`Dentista3`/`Dentista4`.

**Ya corrido** (confirmado 2026-08-17): los nombres reales ya están en
Supabase.

**Paso E — Supabase, números de WhatsApp reales de los dentistas:**

Pedile a Dueño los 3 números de WhatsApp reales (formato igual al de Dentista A,
`+549...`) con los que Dentista B, Dentista C y Dentista D van a escribirle al
bot como dentistas — no es el "teléfono de contacto" de la clínica, es el
número que el sistema usa para reconocerlos como dentista al escribir. Con
esos 3 números, correr en el **SQL Editor**:

```sql
UPDATE clientes SET numero = '+549XXXXXXXXXX' WHERE id = 10 AND rol = 'dentista'; -- Dentista B
UPDATE clientes SET numero = '+549XXXXXXXXXX' WHERE id = 11 AND rol = 'dentista'; -- Dentista C
UPDATE clientes SET numero = '+549XXXXXXXXXX' WHERE id = 12 AND rol = 'dentista'; -- Dentista D
```

Sin este paso, esos 3 dentistas no pueden probar el bot como dentistas
(el sistema los trata como pacientes nuevos si escriben).

**Después de A, B, C, D y E**, hacé la ronda de prueba de la sección
Verificación de abajo.

### Alta de dentistas como agentes de Chatwoot

6. Revisar `Settings → Agents` en Chatwoot para confirmar qué usuarios
   existen hoy (probablemente solo el de Dueño).
7. Crear un usuario "agente" en Chatwoot para cada dentista que todavía no
   tenga (Dentista A, Dentista B, y los que correspondan a `Dentista3`/
   `Dentista4` una vez que tengan nombre real), y agregarlos al inbox
   correspondiente (`PruebasDenTech` o el que se use en producción) para
   que aparezcan en el dropdown de asignación.
8. Acordar con Dueño el criterio de uso: cuándo conviene que un dentista se
   asigne una conversación (va a tardar/gestionar algo largo, silencia al
   bot indefinidamente) vs. cuándo alcanza con responder sin asignarse (el
   bot se calla solo por 15 minutos y se reactiva). Definir también quién
   es responsable de desasignar una conversación ya resuelta, para no
   dejar al bot mudo ahí por olvido.

## Verificación

- Preguntarle al bot por WhatsApp el nombre de la clínica y la dirección, y
  confirmar que dice "{{NOMBRE_CLINICA}}" / "{{DIRECCION}}"
  y no los datos viejos de Dentech (`{{DIRECCION_PRUEBA_VIEJA}}`, etc.). Teléfono
  todavía no se prueba — sigue `[PENDIENTE]` en el prompt.
- Pedir un turno un lunes o un viernes (día que no está en el horario
  compartido) y confirmar que el bot dice que no hay disponibilidad esos
  días, para ninguno de los 4 dentistas — confirma que el Paso C (código)
  quedó bien aplicado a los 4.
- Pedir un turno un martes/miércoles/jueves a las 19hs (fuera de 10-18) y
  confirmar que lo rechaza, sea cual sea el dentista pedido.
- Pedir "tratamiento de conducto" con Dentista A o con Dentista B puntualmente, y
  confirmar que el bot avisa que ellos no lo hacen y ofrece a Dentista3/
  Dentista4 en cambio, sin llegar a llamar "Consultar disponibilidad" para
  Dentista A/Dentista B con ese tratamiento.
- Pedir "tratamiento de conducto" sin nombrar dentista, y confirmar que el
  bot pregunta con cuál de los dos que sí lo hacen, no ofrece los 4.
- Pedir un tratamiento común (ej. "limpieza") sin nombrar dentista, y
  confirmar que el bot pregunta el tratamiento antes que el dentista (no al
  revés), y que después ofrece los 4 nombres.
- Preguntar por uno de los tratamientos reales (ej. "blanqueamiento") y
  confirmar que el bot lo reconoce y calcula bien la disponibilidad con su
  duración real (30/60/120 min según el tratamiento) — requiere haber hecho
  el Paso A de la guía de arriba (Supabase) antes, si no la herramienta no
  encuentra el `tratamiento_id`.
- Como dentista, confirmar que su propio nombre real aparece bien tanto en
  "Consultar agenda propia" como en las respuestas del `Asesor Dentista`.
- Cada dentista se loguea en Chatwoot con su propio usuario y se asigna una
  conversación de prueba a sí mismo — confirmar que el bot deja de
  responder ahí hasta que se desasigne.
