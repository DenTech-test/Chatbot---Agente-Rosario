# Reunión con los dentistas (mié 28/10) y camino a la salida

> Plan creado el 2026-10-26 con OK de Dueño. Se trabaja **parte por parte**,
> en orden; cada parte arranca con la pregunta que le toca a Dueño. Al cerrar
> una parte se marca ✅ acá y se actualiza el handoff.

## Contexto

El miércoles 28/10 a la noche hay reunión con los dentistas de la clínica
actual. Dueño quiere llegar sin prometer de más: mostrar qué hace el sistema,
pedir lo que necesitamos de ellos y dejar la instalación lo más cerca posible.

En la evaluación del 26/10 salió que el sistema está **casi todo construido,
pero no probado de punta a punta ni instalado**:

- **Funciona hoy** (instancia de prueba): turnos de pacientes y dentistas,
  horario por dentista, bloqueos con reprogramación, derivación, precios,
  stock por mensaje, audios, Calendar.
- **Construido y apagado hasta la salida**: recordatorios y crons de stock.
- **Construido, falta la prueba final**: recuperar pacientes, avisos de
  cambio de turno al dentista, firma del webhook.
- **Falta para salir**: WhatsApp oficial (no hay cuenta del integrador y Meta
  tarda días), la prueba general (necesita crédito de OpenAI), los datos de la
  clínica cargados, el servidor de producción con DEV y ensayo, y los
  pendientes de seguridad y del tope de OpenAI.

Además hay ~US$94 de crédito de sesiones en la nube de Claude Code hasta el
5/11 (después, la nube gasta el plan de Dueño), que se usan para descargar
trabajo del plan de Dueño (al ~40 % esta semana).

**Frase para la reunión:** *"El sistema está construido; nos falta la prueba
final y la instalación, y para la instalación necesitamos tres cosas de
ustedes: la línea de WhatsApp, una llamada con Meta y este cuestionario."*

## Decisiones (con el porqué)

1. **No decir "está todo hecho".** Lo construido no pasó la prueba general y
   no hay WhatsApp oficial. La frase de arriba es cierta y además pone a la
   clínica a mover lo que más tarda.
2. **WhatsApp se arranca esta semana.** Es el camino más largo y depende de
   Meta y de la clínica; todo lo demás depende de nosotros.
3. **La nube, solo para leer y documentar.** Escribir en n8n (`n8n-nativo`),
   `probar.py`, `db.py`, los respaldos y Codex necesitan archivos o logins que
   solo están en la laptop. Llevarlos a la nube obliga a subir la llave que
   escribe en n8n y la contraseña de la base: más riesgo por poca ganancia.
   Detalle de qué viaja y qué no: `auditoria-nocturna.md`,
   `### Qué es "la instancia correcta"`.

4. **(26/10) Cuatro funciones más entran en la salida** (Dueño): obra social
   guardada una vez, turnos cada 30 minutos, "estoy demorado" y derivar a otro
   dentista. Estaban como "lo que viene" (temas 8, 1, 2 y 3 de
   `ideas-de-reuniones.md`, pasados al cubo 1). Ninguna estaba construida (14/11: ya lo están, ver parte 8), así
   que **la salida se corre**: cada una es un plan propio por el ciclo y suma
   su parte a la prueba general (parte 5), que se hace una sola vez al final.

## Partes

| # | Parte | Antes del miércoles | Quién | Dónde está el detalle | Estado |
|---|---|---|---|---|---|
| 0 | Registrar este plan y apuntarlo desde el handoff | Sí | Claude | Este archivo | ✅ 26/10 |
| 1 | **Push a GitHub** (master estaba 57 commits adelante). Requisito de la nube | Sí | Claude, con OK | `auditoria-nocturna.md`, `## Etapa 2: correr en la nube`, escalón 1 (cuenta `DenTech-test` en la URL) | ✅ 26/10 (hasta `13e1c1d`) |
| 2 | **Material para la reunión**: (a) Dueño revisa el recuadro de `Mapa de proyecto/acciones-para-vender.md`; (b) Dueño aprueba `cuestionario-clinica.md` y se elige cómo se manda; (c) de `guia-instalacion-cliente.md` se saca lo que se pide ya (C1 línea, C2 llamada de 15 min con nosotros, C3 datos); (d) documento o página con link para los dentistas: "qué hace" + "qué necesitamos de ustedes" + la frase de arriba | Sí | Dueño revisa, Claude arma | esos tres archivos; `pase-a-produccion.md`, pieza 0.7 | 🟡 26/10: (d) borrador en un documento de Claude (https://claude.ai/artifact/BnesaQ7ub7GJgP8t1ZW78P), formato y alcance elegidos por Dueño (documento; la lista entera, con "lo que viene" marcado como sin fecha). Falta que Dueño lo revise; el cuestionario completo se manda aparte. (c) ✅ 26/10: ya cubierto, la sección "Qué necesitamos de ustedes" del documento trae C1-C3 de la guía (línea, llamada de 15 min, cuestionario) y "Próximos pasos" el orden. (26/10) Sumada la sección "Preguntas para la reunión" (turnos cada 15 o 30, umbral de la demora, obra social, derivar) y corregidos los textos de "turnos cada 30" y "estoy demorado". (03/12, Opus) Puesta al día como sugerencias en el documento: las 15 del 19/11 revisadas (siguen valiendo), 6 nuevas (precio "desde… hasta", "a evaluar" y "sin precios" pasan a "En la prueba final" por decisión de Dueño; horario que ya pasó; pregunta 4 sin "hoy"; sección "Lo que nos falta decidir con ustedes"; fecha) y un comentario: **pendiente garantizar que los precios nuevos funcionen** antes de mandarlo (corrida final; P22/P23 y C4 para una clínica sin precios). Falta: Dueño acepta las sugerencias y lo pasa a limpio; el cuestionario se mandó a la clínica actual y no volvió; se va a mandar a otras clínicas y esa versión (con su copia del documento) no está hecha: cambios anotados en `cuestionario-clinica.md`, `### Pendiente: versión para otras clínicas` |
| 3 | **WhatsApp oficial**: arrancar la cuenta del integrador esta semana. Antes, confirmar si Evolution se reconectó y repetir el mensaje real del 25/10 (sacar y cancelar un turno) | Arrancar, sí | Dueño, guiado paso a paso | `pase-a-produccion.md`, `### 2. WhatsApp oficial a través de un integrador que pagamos nosotros; Evolution se retira`; `integrador-whatsapp.md` | 🟡 26/10: Evolution reconectada y verificada (mensaje de Dueño, ejec. 18914/18915, ficha 13); sacar y cancelar un turno real pasó a la prueba general. Sigue: la cuenta del integrador. (26/10) Textos para pedirle por escrito a Twilio y a 360dialog las confirmaciones, listos para mandar: `integrador-whatsapp.md`, `## Mensajes para pedir las confirmaciones` |
| 4 | **Preparar la nube** para trabajo de lectura y docs: reusar el entorno `auditoria` (ya tiene la llave de n8n y `DATOS_CLINICA_B64`), sumarle un script de arranque que instale `n8n-mcp` y corra `git config core.hooksPath scripts/hooks`; sesión de prueba corta midiendo cuánto crédito gasta | Opcional | Dueño en el panel, Claude guía | `auditoria-nocturna.md`, `### Qué es "la instancia correcta"` | 🟡 27/10: prueba del entorno 4 de 5 ✅ (`n8n-mcp`, `hooksPath` y n8n andan; el chequeo del hook con un dato real lo frenó el clasificador de permisos). En la nube el pre-commit no corre (el archivo no queda ejecutable en el clon): pasar `check_datos.py` a mano. Corrió como rutina y gastó el plan, no el crédito: lo próximo, como sesión común (`auditoria-nocturna.md`, escalón 6) |
| 5 | **Prueba general** en la laptop: publicar Cerebro v42 / Asesor v30 y los 4 sub-workflows de stock (OK de Dueño), `casos.md` entero con los críticos 2-3 veces y la limpieza. Preguntar el saldo de OpenAI antes | Después | Claude + Codex | `pruebas/casos.md`, `## Prueba general pendiente`; orden y costo en `pruebas/orden-prueba-general.md` | ⬜ 27/10: orden armado en la nube y leído (9 bloques, ~250 mensajes). A la lista de publicar le faltaban el Asesor v31, `Avisar demora a pacientes` y `Guardar preferencia de mensajes` (R1), que van **antes** que los agentes. Costo: el orden calculó todo con Terra (US$5-12,5 con caché); con el Cerebro en Luna, la mitad de los mensajes pasa a costar casi nada y queda ~US$3-7 con caché (US$6-14 sin caché), así que con el saldo de US$5,6 no hay margen: recargar ~US$5-10 antes. **Antes de la sentada, arreglar los 🟠 1, 3, 4 y 7 de la auditoría** (27/10: 1 y 7 no hacían falta; 3 y 4 ✅ probados y publicados el 09/11, monitoreados el 10/11: `Archivo/Agendar turno/planes/2026-11-11-arreglos-auditoria-26-10.md`) (`auditoria nocturna/reportes/2026-10-26.md`): el 1 rompe todo "estoy demorado" (`''::time`), el 7 el recuento con 2 o más insumos, el 3 y el 4 tocan turnos reales. El 2 (fotos/PDF sin respuesta) y el 6 (lista de compra marcada antes de mandarse) también van antes de la salida; el 5 con la 2ª clínica y el 8 con el tema 51. **(14/11)** La lista de qué publicar cambió: el Cerebro v45+v46 se publica al arrancar (decidido el 12/11); el resto del orden está en `pruebas/orden-prueba-general.md`, `## 0. Pasada única` |
| 6 | **Seguridad y gasto**: cambiar la contraseña de `claude_pruebas`, export de Bitwarden, logs de `chatwoot-sidekiq`, 4b/4c, tope y recarga automática de OpenAI | Después | Dueño, guiado | `defensa-de-seguridad.md`, "Próximos pasos de la etapa A"; `reduccion-tokens-openai.md`, escalón 0 | ⬜ |
| 7 | **DEV + ensayo + servidor de producción**: fijar la fecha de salida y, con eso, cuándo se compra el KVM 4 | Decidir la fecha | Dueño decide, Claude arma | `armar-dev-y-ensayo.md`, `## Próximos pasos` paso 3 | ⬜ |

| 8 | **Cuatro funciones nuevas para la salida** (decisión 4), cada una en su conversación y su plan, por el ciclo: (a) obra social guardada una vez (tema 8: falta definir qué hace la clínica con ella; preguntas A7-A8 del cuestionario); (b) turnos cada 30 min como parámetro por clínica (tema 1); (c) "estoy demorado", alcance ya decidido el 20/10 (tema 2); (d) derivar a otro dentista, parámetro familiar/comercial (tema 3, `futuras mejoras/derivacion-a-dentistas.md`). Orden sugerido: b → c → a → d (de más chica a más grande). Las 4 tocan el Cerebro o el Asesor: **antes, publicar v42/v30 de recuperar pacientes** o construir encima de esos borradores | Planificar, sí; construir, después | Claude planifica, Codex construye M/L | `ideas-de-reuniones.md`, `### Cubo 2` (tema 8) y `### Cubo 3` (temas 1, 2 y 3) | 🟡 26/10: (b) **pospuesta** con OK de Dueño (hoy ya son cada 15; con 30, los de 45 min dejan huecos): se pregunta en la reunión (D12 del cuestionario). (c) construida, validada y probada sin OpenAI (26/10, todo ✅); en borrador hasta la prueba general: `today's plan/estoy-demorado.md`. Siguen (a) y (d), que esperan respuestas de la reunión (A7-A8; familiar o comercial). (26/10, Opus) **(a) y (d) diseñadas con opciones**: `today's plan/obra-social.md` (L; preguntas O1-O6 = A7-A8) y `today's plan/asignar-dentista.md` (M; preguntas M1-M3 = D14 nueva). Las dos arrancan en "lo de hoy" si la clínica no contesta, así que se pueden construir sin las respuestas; conviene construirlas juntas en una sola versión del Cerebro, encima de v42 (una sola tanda de prueba con OpenAI). Falta: cargar los valores después de la reunión, revisión de Codex y OK de Dueño. **(14/11)** Ya no esperan la reunión: (a) obra social, respuestas de la clínica confirmadas el 04/11 (`obra-social.md`), parte B en la prueba general; (c) "estoy demorado" figura publicado en n8n; (d) elegir dentista publicado el 03/11 y "reagendar con otro dentista" con la parte A publicada el 12/11 y la B en borrador (`asignar-dentista.md`, `reagendar-con-otro-dentista.md`) |

## Para la reunión y lo que se promete para la salida (27/10, Dueño)

- **Plazo** (en el documento): dos a tres semanas desde que tenemos la línea,
  la llamada y el cuestionario contestado.
- **Integrador:** sin elegir todavía (Twilio o 360dialog). La llamada de
  Meta se hace desde su cuenta: se promete sin fecha. (14/11, Dueño: la
  llamada de 15 minutos es **con nosotros**, no con Meta; en ella se crea la
  cuenta de WhatsApp oficial de la clínica, como dice la guía.)
- **Cuestionario:** el formato lo arma Dueño en otra conversación, a partir
  de `cuestionario-clinica.md` (mismo contenido).
- **Precio:** definido por Dueño y el socio; no se prepara acá.
- **Antes de la salida, lo armamos nosotros:** arreglos 🟠 2, 3, 4 y 6 de la
  auditoría (el 1 y el 7 no hacían falta, 27/10; el 2, con plan desde el
  28/10: el bot entiende las fotos, `fotos-en-recepcion.md`; los 🟡 y los
  demás 🟠 están repartidos en `triage-pendientes-2026-10-29.md`); obra social y derivar (con las respuestas); turnos cada 30 y
  umbral de demora si los eligen; prueba general (Cerebro con Luna; recargar
  ~US$5-10 por el Asesor y Stock en Terra) y publicar; seguridad y gasto
  (parte 6).
- **En la salida, la logística:** KVM 4 + DEV + ensayo, dominio, integrador
  + Meta + plantilla de recordatorios, Google por cuenta de servicio, cargar
  el cuestionario, contrato de datos, prender recordatorios y crons de stock.

**Reparto del crédito:** nube = parte 2(d), parte 4 y tareas de documentación
o revisión; laptop = partes 1, 3, 5, 6 y 7.

## Preguntas abiertas (se hacen al llegar a cada parte)

- Parte 1: OK para el push.
- Parte 2: formato del material (página con link o documento de Claude) y si
  los dentistas reciben la lista entera o solo "funciona hoy".
- Parte 3: ¿Evolution reconectada? ¿Qué integrador? (YCloud descartado.)
- Parte 5: saldo de OpenAI.
- Parte 7: fecha objetivo de la salida (ahora con la parte 8 adentro).
- Parte 8: por cuál de las cuatro arrancar; para (a), qué hace la clínica con
  la obra social; para (d), si la clínica es familiar o comercial.

## Verificación

- Parte 0: el plan está en el repo, el handoff lo nombra y el commit pasa el hook.
- Parte 1: `git status -sb` sin "ahead".
- Parte 2: Dueño aprueba el texto final antes de mandarlo; nada real en el repo.
- Parte 4: una sesión en la nube clona master al día, ve `n8n-mcp` (lectura) y
  el hook frena un dato real puesto a propósito.
- Parte 5: corrida nueva en `casos.md`, `## Corridas`, con 0 ejecuciones en error.
