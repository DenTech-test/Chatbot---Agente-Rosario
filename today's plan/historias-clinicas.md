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

## Próximos pasos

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
