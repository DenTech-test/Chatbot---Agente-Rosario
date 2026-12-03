> **Tamaño:** L · **Construye:** Codex (E1 en adelante; E0 lo hace Claude) · **Etapa actual:** 1 Planificar, E0 cerrada (investigación hecha el 14/11 sin depender de dentistas; **OK de Dueño a las 15 decisiones y al borrador de esquema el 15/11**). Sigue el plan de E1 en `historias-clinicas-e1.md` (migración 0005); la consulta legal corta sigue pendiente.
> - [ ] 1 Planificar (orden confirmado por Dueño 14/11 tras la revisión de Opus; E0 en curso) · [ ] 2 Construir · [ ] 3 Validar · [ ] 4 Probar · [ ] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender
> **Re-listado de workflows:** no aplica todavía (E0 y E1 no tocan n8n). Se re-lista al arrancar E2.

# Historias clínicas: base, Asesor por WhatsApp y panel

## Contexto

Con lo grueso del sistema construido, Dueño quiere dejar armado el módulo de
historias clínicas sin esperar la revisión legal completa. Antes de este plan
solo había dos documentos de referencia (`futuras mejoras/historial-clinico-dashboard-y-asesor.md`,
08/11, y `futuras mejoras/panel-central.md`, 05/10) y nada construido: la base no
tiene ninguna tabla clínica (solo `turnos` con estado `atendido` y
`clientes.documento`).

Qué se quiere:
- El Asesor Dentista **lee** el historial ("¿qué le hice a Fulano?") y **escribe**
  cuando el dentista relata una consulta, con confirmación que relee todos los
  campos.
- Un panel web para navegar los historiales, con login individual.
- Panel y n8n son clientes independientes de la misma base; las reglas de qué es
  una entrada válida viven en un solo lugar.

Una segunda opinión (Opus, 14/11) corrigió mi primera lista y cambió el orden.
El detalle y las fuentes están en `historias-clinicas-proceso.md` (no se lee
por defecto).

## Alcance

- **Entra:** esquema clínico, estados y firma de las entradas, integridad,
  trazabilidad y reglas de acceso; herramientas del Asesor (consultar y registrar,
  con datos de prueba); panel mínimo (login, ficha, firmar, cargar el papel);
  migración del papel; consulta legal corta y revisión legal completa antes de
  datos reales.
- **No entra (por ahora):** adjuntos (radiografías, fotos), cobros, conexión con
  otros programas de historias clínicas, firma digital con certificado (el
  esquema solo deja el lugar donde guardarla).

## Decisiones (con el porqué)

1. **Orden: E0 → E1 → E2 → E3 mínimo → revisión legal y contratos → datos
   reales.** Por qué: la firma de cada entrada define las tablas y la ley la
   exige de forma distinta según el país, así que no puede esperar al final;
   en cambio, construir con datos de prueba no tiene riesgo legal.
2. **Ningún paciente real hasta cerrar la revisión legal, el panel mínimo,
   los contratos y los respaldos probados.** Por qué: usar pacientes reales por
   WhatsApp antes de eso suma una transferencia de datos de salud a OpenAI y una
   firma débil.
3. **No depender de los dentistas para el esquema.** Se parte de lo que exige la
   ley y de la ficha odontológica universitaria argentina (UNCuyo); la validación
   con un dentista se hace cuando se pueda y **no traba**. Por qué: Dueño no
   consigue reuniones ahora, y lo que un dentista aportaría (abreviaturas,
   campos que usa de verdad) se corrige con datos de prueba sin cambiar la
   estructura.
4. **Cada entrada tiene estado: `borrador_ia` o `firmada`.** Lo que la IA
   registra por WhatsApp queda como borrador hasta que el dentista lo firma en
   el panel. Por qué: un "sí" desde un número de WhatsApp no identifica a una
   persona, y la ley remite la historia digital a la ley de firma digital
   (Decreto 1089/12, art. 13).
5. **Solo se agrega: nada se pisa ni se borra.** Corregir es una entrada nueva
   que referencia a la anterior (`reemplaza` o `anula`), y la anterior sigue
   visible. Cada entrada guarda una huella que incluye la de la entrada anterior,
   para detectar alteraciones. Por qué: la ley exige integridad, inalterabilidad
   y control de modificaciones (art. 13 de la Ley 26.529) y la huella es barata
   hoy y cara de agregar después.
6. **El odontograma no es una tabla que se pisa: se calcula de las entradas.**
   Cada hallazgo o prestación se registra por pieza y cara; el odontograma
   "actual" es lo último vigente y el "inicial" es lo primero. Por qué: la
   ficha universitaria usa justo odontograma inicial y actual, "a realizar" y
   "realizado", y así no contradice el "solo agregar".
7. **Las piezas incluyen dentición temporal (51-85).** Por qué: son 52 piezas,
   no 32; la clínica atiende niños.
8. **Se registra quién *leyó* un historial, también por WhatsApp.** Por qué:
   la historia es inviolable y el acceso tiene que ser restringido y
   controlado (arts. 13 y 18).
9. **Acceso "compartida / independiente" en las reglas desde E1**, aunque la
   clínica actual sea compartida. Por qué: sumarlo después obliga a reescribir
   todas las reglas.
10. **Paciente identificado por algo que no se repite** (documento, no solo
    nombre); la herramienta muestra quién es antes de leer o escribir; no se
    permiten duplicados; el menor lleva un tutor. Por qué: "Fulano" puede ser
    otro paciente.
11. **País, provincia y años de conservación son parámetros por clínica**
    (Argentina: mínimo 10 años desde la última actuación; Brasil: a confirmar
    con el abogado, valor provisorio 20 años desde el último registro y sin
    eliminar automáticamente lo digital, ver "Lo que se pudo confirmar").
    Por qué: cambian según la jurisdicción.
12. **El consentimiento informado y el aviso de datos son parte de la historia
    y van como entrada**, con fecha y firma, aparte del permiso de mensajes de
    seguimiento. Por qué: el art. 16 los incluye en la historia.
13. **Lo que devuelven las herramientas clínicas no se guarda en la memoria del
    chat.** Por qué: la memoria (`n8n_chat_histories`, `mensajes_historial`)
    sería una segunda copia no oficial de la historia, que además se limpia.
14. **Exportar la ficha completa de un paciente** (copia en 48 h, art. 14). Por
    qué: el paciente es el titular.
15. **Vínculo con el turno opcional.** Por qué: hay urgencias y cargas del papel
    sin turno.
16. **Las entradas de consulta, hallazgo y plan guardan opcionalmente el porqué
    de lo decidido**, en `datos.razon_decision` (la columna `datos` que ya
    existe; sin migración ni cambio de huella; no vale en anulaciones, antecedentes
    ni datos del paciente). El Asesor lo anota solo si el dentista lo dice y la
    confirmación lo relee. Agregada el 03/12, después de las 15 decisiones con
    OK. Por qué: es la materia
    prima del historial de versiones con resumen y contexto (idea de Dueño,
    03/12, detalle en `futuras mejoras/historial-clinico-dashboard-y-asesor.md`,
    `## Actualización 2026-12-03`) y lo que no se registra hoy no se puede
    reconstruir. El resumen y la pantalla de versiones van después de E3.

## Borrador del esquema (E0, a revisar con Dueño)

Es una propuesta; los nombres finales los cierra el plan de E1.

- `hc_fichas`: una por paciente. Datos del art. 15 (fecha de inicio, paciente y
  núcleo familiar, contacto de emergencia), alergias, antecedentes médicos,
  tutor si es menor.
- `hc_entradas`: solo se agrega. Tipo (consulta, hallazgo, plan, consentimiento,
  corrección, anulación), `reemplaza_id`, fecha, `dentista_id`, motivo,
  diagnóstico, tratamiento, materiales, observaciones, próxima indicación,
  `turno_id` (opcional), canal, estado (`borrador_ia` / `firmada`), `firmada_por`,
  `firmada_at`, huella propia y huella anterior.
- `hc_piezas`: una fila por pieza (FDI, con temporales) y cara afectada por
  entrada, con estado (hallazgo, a realizar, realizado, ausente, corona,
  implante, endodoncia, extracción indicada).
- `hc_lecturas`: quién consultó qué historial, cuándo y por qué canal.
- `hc_ajustes` (una fila por clínica): país, provincia, años de conservación,
  modelo de acceso (compartida / independiente).
- Vista de odontograma inicial y actual, calculada de `hc_piezas`.
- Reglas de acceso por clínica y por modelo; ninguna escritura directa sin
  pasar por la función que valida (decisión de arquitectura de Dueño, 11/08).

## Lo que se pudo confirmar sin dentistas, y lo que no

- **Confirmado:** el contenido mínimo y la integridad que pide la ley argentina
  (arts. 12-19), la conservación de 10 años, la firma como requisito de la
  historia digital, la numeración FDI temporal y las partes de una ficha
  universitaria.
- **Brasil, plazo de guarda (investigado 15/11, detalle y fuentes en
  `historias-clinicas-proceso.md`, sección "Datos, OpenAI y registro"):** papel,
  mínimo 10 años desde el último registro (Res. CFO 91/2009, art. 8); digital,
  la Res. 91 (art. 7) dice guarda permanente; la Lei 13.787/2018 (art. 6) dice
  que a los 20 años desde el último registro se **puede** eliminar (no es
  obligatorio), incluso lo electrónico. Los dos textos chocan para el digital y
  no se encontró norma que lo concilie. Sin ley estadual encontrada. Valor
  provisorio a cargar: 20 años y sin eliminación automática de lo digital.
  Sigue siendo pregunta 4 para el abogado.
- **Sin confirmar (consulta legal corta, 5 preguntas):** (1) qué firma alcanza
  para un consultorio privado en cada provincia; (2) responsable y encargado
  de los datos, y si hay que inscribir la base ante la AAIP; (3) transferencia
  de datos de salud a OpenAI (cláusulas, consentimiento); (4) plazo de
  conservación en Brasil para el dentista; (5) qué pasa con los datos cuando
  una clínica se va.
- **Pendiente de OpenAI:** Zero Data Retention no es automática y requiere
  aprobación; hay que verificarla en la página oficial (la lectura directa dio
  403) y en el DPA.
- **Sin dato:** cuántos dentistas usan papel contra software y qué piden. Hay
  productos comerciales en Argentina (competencia). Lo confirma el socio.
- **A validar con un dentista cuando se pueda (no traba):** abreviaturas reales,
  campos que usan de verdad y símbolos del odontograma.

## Consulta legal corta (5 preguntas, para hacer más tarde)

Para un abogado con experiencia en salud y datos personales. Contexto que hay que
darle: software para clínicas odontológicas que registra historias clínicas
digitales; un servidor y una base por clínica; las consultas y cargas se hacen
por un asistente de WhatsApp que usa un modelo de OpenAI (Estados Unidos) y por un
panel web; se vende primero en Argentina y después en Brasil. Cada pregunta dice
qué parte del diseño cambia con la respuesta. Anotar la respuesta debajo de cada una.

1. **Firma.** Para que la historia clínica digital de un consultorio o clínica
   privada sea válida, ¿alcanza una firma electrónica simple (usuario y clave
   individual, con registro de fecha y hora) o hace falta firma digital con
   certificado? ¿Cambia según la provincia o por ser consultorio privado frente a
   institución? Y en Brasil, ¿es obligatorio ICP-Brasil para el dentista?
   *Define:* cómo se firman las entradas en el panel y si hay que integrar un
   certificado desde el principio (decisión 4).
   **Respuesta:** _(pendiente)_
2. **Responsable, encargado e inscripción.** Si la clínica es la responsable de los
   datos y nuestra empresa los procesa por ella (encargado), ¿qué contrato hace
   falta y qué tiene que decir? ¿Hay que inscribir la base de cada clínica ante la
   AAIP (Argentina) o hay otra obligación equivalente en Brasil (LGPD)? ¿Quién
   tendría que hacerlo?
   *Define:* el contrato con cada clínica y el alta (manual de instalación).
   **Respuesta:** _(pendiente)_
3. **Transferencia a OpenAI.** Cuando el asistente lee o registra datos de salud, el
   texto pasa por un modelo de OpenAI en Estados Unidos. ¿Qué hace falta para que
   sea lícito: consentimiento expreso del paciente, cláusulas contractuales,
   acuerdo de procesamiento de datos con OpenAI (DPA), retención cero? ¿Alcanza
   con eso o conviene que los datos clínicos no pasen por el modelo?
   *Define:* si el asistente puede leer historiales o solo cargarlos, y qué se
   le muestra al modelo (decisiones 2 y 13).
   **Respuesta:** _(pendiente)_
4. **Plazos de conservación.** ¿Cuántos años hay que conservar la historia clínica
   odontológica y desde cuándo se cuentan en Argentina (hoy entendemos 10 años
   desde la última actuación) y en Brasil? ¿Varía por provincia o estado? ¿Qué
   se puede hacer con la historia al vencer el plazo? Para Brasil ya tenemos el
   cuadro (ver "Lo que se pudo confirmar"): lo que hay que preguntar es si, para
   un consultorio odontológico con prontuário digital, alcanza la Lei
   13.787/2018 (20 años y después se puede eliminar) o manda la guarda
   permanente de la Res. CFO 91/2009; y si los 18 años del menor también
   aplican a los 20 de la ley.
   *Define:* el parámetro de años de conservación por clínica (decisión 11).
   **Respuesta:** _(pendiente)_
5. **Cuando una clínica se va.** Si una clínica deja de ser cliente, ¿quién es el
   depositario de las historias, durante cuánto tiempo hay que conservarlas y
   cómo se las devolvemos o transferimos? ¿Podemos borrar nuestra copia o tenemos
   que guardarla? ¿Y si nuestro producto deja de existir?
   *Define:* el contrato, los respaldos y el procedimiento de baja de una clínica.
   **Respuesta:** _(pendiente)_

## Revisión adversarial del 03/12 (decidir uno por uno)

Un subagente Opus cuestionó las decisiones 1-16 y la idea de versiones/resumen
buscando fallas de lógica y "puertas abiertas" (decisiones que parecen cerradas
pero reabren el problema que querían resolver). Antes hubo una revisión de
integración con el esquema construido, cuyos puntos están en
`futuras mejoras/historial-clinico-dashboard-y-asesor.md`,
`## Actualización 2026-12-03`. Los hallazgos 1 y 2 se verificaron contra
`migraciones/0005-historias-clinicas.sql` (líneas 187-192 y 479); el resto sale
del texto de los planes. **Ninguno está decidido ni aplicado.** Cada uno lleva
su salida propuesta; la decisión es de Dueño, uno por uno. Los marcados
**[riesgo]** son juicio del revisor, no se demuestran con el texto.

**Antes de E2** (cambian tablas o reglas ya aplicadas, o lo que el Asesor guarda):

1. **Una corrección sin firmar deja sin efecto una entrada firmada** (decisiones
   4 y 5). `hc_vigente` solo mira que no esté anulada ni corregida, no mira la
   firma. *Escenario:* el lunes se firma la consulta de la pieza 36; el martes
   el Asesor carga por WhatsApp "era la 46" como reemplazo en borrador, y desde
   ahí lo vigente es el borrador. *Salida propuesta:* la vigencia cuenta solo
   correcciones firmadas; mientras tanto se muestran las dos (la firmada como
   vigente y el borrador como "corrección pendiente"). Toca `hc_vigente`, y con
   ella leer, firmar, corregir y el odontograma. **Decisión:** _(pendiente)_
2. **"Solo se agrega" no corrige un error de paciente ni de identidad**
   (decisiones 5, 10 y 14). *Escenario A:* la consulta de Ana Pérez se carga en
   la ficha de Ana Paredes y se anula; el texto queda, y `hc_exportar_ficha`
   devuelve todas las entradas (también las anuladas), así que la copia de Ana
   Paredes incluye datos de salud de otra persona. *Escenario B:* un DNI con un
   dígito cambiado no se puede corregir (las fichas no se modifican), no aparece
   al buscar el correcto y se crea una ficha duplicada, lo que la decisión 10
   prohíbe. *Salida propuesta:* una forma de corregir la identidad (entrada de
   identidad que la búsqueda tenga en cuenta, o anular la ficha y enlazarla a la
   correcta) y un motivo de anulación `paciente_equivocado` que la exportación
   oculte. **Pregunta para el abogado:** cómo se concilia la historia
   inalterable con el derecho del paciente a corregir o suprimir sus datos.
   **Decisión:** _(pendiente)_
3. **La decisión 13 protege la parte chica.** Solo cubre lo que devuelven las
   herramientas; el relato del dentista ("a Fulano, DNI…, endodoncia en la 36,
   alérgico a la penicilina") y la confirmación que relee todos los campos son
   mensajes del chat y quedan en la memoria. **[riesgo]** n8n suele guardar el
   detalle de cada ejecución, con lo que devuelve cada paso: habría que
   comprobar cómo está configurado. *Salida propuesta:* sacar de la memoria el
   turno entero de una conversación clínica (pregunta, confirmación y
   respuesta), y apagar o acortar el guardado de ejecuciones en los flujos
   clínicos. **Decisión:** _(pendiente)_
4. **Las listas cerradas del odontograma ya son estructura** (decisiones 3 y 6).
   Faltan el estado "obturado/restaurado" (el documento del 08/11 lo tenía) y la
   cara "incisal". Pieza entera y cada cara son renglones distintos: si la 16 se
   marca `ausente`, su cara oclusal puede seguir `a_realizar`; si se carga
   "realicé la 36" sin cara cuando el plan era "36 oclusal", el plan queda
   pendiente para siempre. Cambiar las listas hoy es barato; con datos reales no
   se pueden recodificar (las filas no se modifican). *Salida propuesta:*
   revisar las listas contra la ficha de la UNCuyo y definir que un estado de
   pieza entera terminal (ausente, extracción) tapa los de sus caras.
   **Decisión:** _(pendiente)_

**Antes de diseñar el resumen y las versiones:**

5. **El resumen con IA mete al modelo en el panel** (idea del 03/12, decisión 1).
   Una clínica que solo usa el panel igual manda su ficha a OpenAI al firmar.
   Si la pregunta legal 3 se contesta "los datos clínicos no deben pasar por el
   modelo", desaparecen el resumen, la frase y el resumen por WhatsApp.
   *Salida propuesta:* que sea un módulo que la clínica activa, que se genere
   cuando alguien lo pide y no al firmar, y no diseñarlo antes de la pregunta 3.
   **Decisión:** _(pendiente)_
6. **El resumen cubre la integridad, no la seguridad del paciente.** **[riesgo]**
   Si omite "anticoagulado" o "alérgico a la penicilina" y el dentista de guardia
   lee solo el resumen, no hay control. Además, un resumen que el dentista
   corrige ya no lo escribió la IA: la etiqueta "generado por IA" pasa a ser
   falsa. *Salida propuesta:* las alertas (alergias, medicación, antecedentes
   de riesgo) se muestran siempre desde los datos cargados, nunca a través del
   resumen; un resumen corregido se rotula "redactado por el dentista" o no se
   deja corregir y se regenera. **Decisión:** _(pendiente)_
7. **"Si no coinciden, manda la lista" no lo controla nadie** (idea del 03/12,
   decisión 2): la frase va arriba y es lo que se lee. *Salida propuesta:*
   armar la frase con una plantilla desde la lista ("2 cambios en piezas, 1 en
   antecedentes"), sin IA; se pierde poco y se ahorra una llamada a OpenAI por
   versión. **Decisión:** _(pendiente)_
8. **"El Asesor devuelve el mismo resumen" no está garantizado** **[riesgo]**: es
   un modelo de lenguaje y lo reescribe o lo mezcla con lo que traen otras
   herramientas, incluidos los borradores. Además el resumen por WhatsApp suma
   copias en el chat y en el teléfono. *Salida propuesta:* entregarlo tal cual
   está guardado, con "generado el día X, hasta la entrada N", y decidir si el
   resumen por WhatsApp entra en la primera versión. **Decisión:** _(pendiente)_

**Antes de datos reales** (no traban E2):

9. **El dentista firma, y a tiempo** (decisión 4) **[riesgo]**. Nada define
   plazo, recordatorio ni qué pasa con lo que nunca se firma. A los tres meses
   puede ser mayoría de borradores; la lectura y el odontograma los muestran
   como historia, el resumen los excluye, y "¿qué le hice a Fulano?" y
   "resumime a Fulano" dan respuestas distintas. *Salida propuesta:* definir qué
   valor tiene un borrador viejo, cómo lo marca la exportación y un aviso de
   pendientes (por ejemplo, un resumen diario por WhatsApp de lo que falta
   firmar). **Decisión:** _(pendiente)_
10. **Modelo independiente: si un dentista se va, sus fichas quedan sin acceso
    para nadie** (decisiones 9, 10 y 14; E1, decisión 11). La ficha no se
    modifica, así que el titular no cambia, y un paciente suyo que pide su copia
    no la puede recibir. Lo mismo con los borradores de quien se fue ("firma
    quien atendió"). *Salida propuesta:* un rol de custodio de la clínica para
    exportar y hacerse cargo de las fichas, quizá una entrada de "traspaso de
    titular", y definir qué pasa con los borradores huérfanos. **Pregunta para
    el abogado:** quién responde por la historia en una clínica de dentistas
    independientes (se suma a la pregunta 5). **Decisión:** _(pendiente)_
11. **El consentimiento no guarda la firma del paciente** (decisión 12). Queda
    `datos.aceptado` y lo firma el profesional, sin copia de lo que firmó el
    paciente. *Salida propuesta:* hasta que haya adjuntos, la entrada dice
    "consentimiento firmado en papel, archivado en…" y el papel es el original;
    la forma de firma del paciente va al abogado, en la pregunta 1.
    **Decisión:** _(pendiente)_
12. **Carga del papel: quién carga y qué significa "firmada"** (E1, Cambio 3 y
    decisión 6). El 08/11 decía que carga personal administrativo, pero la regla
    exige `rol = 'dentista'`; hay dos definiciones de "firmada" (nacer firmada o
    tener fila en `hc_firmas`); y quien firma la transcripción no es el autor
    del papel. *Salida propuesta:* la carga del papel no se marca "firmada", se
    marca "transcripción de papel", con quién la transcribió, apuntando al
    original físico. **Decisión:** _(pendiente)_
13. **El registro de lecturas por WhatsApp registra un número, no una persona**
    (decisión 8) **[riesgo]**: si la secretaria contesta el WhatsApp del
    dentista, la lectura y los borradores quedan a nombre del dentista. Además
    el `p_motivo` de cada lectura lo escribiría el modelo, un "porqué"
    inventado dentro de la auditoría. *Salida propuesta:* dejar por escrito que
    registra el número; el motivo se guarda como lo escribió el usuario o queda
    vacío. **Decisión:** _(pendiente)_
14. **Conservación sin forma legítima de eliminar** (decisión 11 y E1, decisión
    18). El parámetro de años no lo usa ningún proceso, y el día que haya que
    eliminar fichas vencidas o por pedido del paciente habrá que abrir la
    puerta que la decisión 18 cerró; el anclaje externo de huellas marcaría como
    faltante una ficha eliminada legítimamente. *Salida propuesta:* dejar escrito
    cómo será una eliminación legítima (a mano, con OK de la clínica y con un
    registro que el anclaje reconozca); se construye después de las preguntas 4
    y 5. **Decisión:** _(pendiente)_
15. **Familias con un solo número de WhatsApp** (decisiones 10 y 15). El índice
    único de E1 asocia un número a una sola ficha: una madre que saca turno
    para tres hijos con su número queda asociada a una. Existe `tutor.cliente_id`
    pero ninguna decisión dice cómo usarlo para esto. **Decisión:** _(pendiente)_
16. **Decisión 16 (`datos.razon_decision`): el motivo escrito no es el real.**
    "Lo que no se registra hoy no se puede reconstruir" no vale mientras la
    decisión 2 prohíba pacientes reales y los datos de prueba se vacíen. El campo
    sigue siendo barato y sirve para probar la costumbre en el prompt, pero
    hay que corregir el "por qué". Además, un reemplazo es una entrada completa
    nueva: si el dentista corrige y no repite el porqué, desaparece de lo
    vigente. **[riesgo]** Se superpone con `motivo`, `diagnostico` y
    `observaciones`, y "solo si el dentista lo dice" no impide la paráfrasis
    ("le dolía" escrito como "pulpitis irreversible"). *Salida propuesta:* en
    un reemplazo el Asesor copia el porqué anterior y lo relee, se guarda
    textual y entre comillas, y se escribe qué va en cada campo.
    **Decisión:** _(pendiente)_

**Veredicto por decisión:** resisten 1, 2, 7 y 15, y la idea de versiones
calculadas en vez de copiadas. Débiles: 3, 6, 8, 10, 11 y 14. A replantear: 4, 5,
9 y 12, y la del resumen con IA al firmar (hallazgos 5 y 6).

## Próximos pasos

0. **Dueño:** decidir uno por uno los hallazgos de `## Revisión adversarial del
   03/12`, empezando por 1-4 (antes de E2). Con las decisiones, se actualizan las
   decisiones 4, 5, 6, 9, 13 y 16, y se mide si E1 (ya aplicada) necesita una
   migración 0007.
1. ✅ **Dueño:** OK al borrador de esquema y a las 15 decisiones (15/11).
2. **Dueño o quien corresponda:** hacer la consulta legal corta
   (`## Consulta legal corta`, anotar las respuestas ahí) y verificar la demanda con
   el socio.
3. **E1, plan de la base (L):** tablas, reglas de acceso, huellas, trazabilidad
   y la función que valida; Codex revisa el plan y construye; instalar
   también en `config/esquema-base.sql` y en la instalación de `claude_pruebas`.
4. **E2, Asesor:** herramientas de consultar y registrar (con confirmación que
   relee todos los campos), solo con datos de prueba.
5. **E3 mínimo, panel:** depende del login del panel central
   (`futuras mejoras/panel-central.md`, eslabón 7).
6. **Antes de datos reales:** revisión legal completa, contratos con cada clínica,
   retención cero y DPA con OpenAI, respaldos cifrados fuera del VPS con
   restauración probada.

## Verificación

- E1: un intento de modificar o borrar una entrada falla; una alteración rompe
  la cadena de huellas; en modo independiente, un dentista no ve la ficha de otro
  (la clínica no es una columna: hay una base por clínica, decisión de E1).
- E2: el Asesor registra una consulta de prueba como borrador, relee todos los
  campos, y la lectura de un paciente homónimo pide aclarar quién es.
- Nada de lo clínico queda en la memoria del chat.
