# Historias clínicas: proceso (no se lee por defecto)

Bitácora de qué se consultó para cada decisión de `historias-clinicas.md`. Solo se
abre si Dueño pregunta el porqué de una decisión. Las fuentes son de la
búsqueda del 14/11/2026; las legales son en parte secundarias y las confirma un
abogado sobre el texto oficial.

## Cómo se llegó al plan

1. Claude (Sonnet) leyó los dos documentos de referencia, el esquema de la base y
   lo legal ya anotado, y armó una lista de 7 faltantes y un orden (base, Asesor,
   panel, revisión legal).
2. Un subagente Opus (esfuerzo medio, sin leer el repo) revisó la lista y el
   orden. Sumó: firma y autoría (A), roles y contratos (B), respaldos a largo
   plazo (C), paciente equivocado (D), odontograma que se pisa (E) y validar la
   demanda (F); subió a "muy subestimado" lo de OpenAI; pasó el panel a
   obligatorio antes de datos reales y adelantó una consulta legal corta a E0.
   Dueño confirmó el orden resultante el 14/11.
3. Dueño pidió no depender de reuniones con dentistas. Se investigó en la web
   (decisiones 3, 6, 7, 12, 14 y los pendientes).

## Decisión 4 y 5 (firma, solo agregar, huella)

- Ley 26.529, art. 13: la historia puede llevarse en soporte magnético si se
  garantizan integridad, autenticidad, inalterabilidad, perdurabilidad y
  recuperabilidad; se exigen accesos restringidos con claves, almacenamiento no
  reescribible y control de modificaciones. El decreto reglamenta qué respaldos
  y quién los guarda.
- Decreto 1089/12, art. 13: la historia informatizada se adapta a la Ley 25.506
  (firma digital). Un comentario doctrinario dice que la firma da la validez
  legal. Ley 26.812: la búsqueda no la encontró; no se la cita en el plan.
- Art. 16: agregados y desgloses con breve sumario, fecha, firma y sello del
  profesional.
- CABA, Ley 5669: la historia electrónica es la que lleva firma digital del
  profesional.
- Brasil: Resolución CFO-SEC 91/2009 (nivel NGS2) exige firma ICP-Brasil para
  los sistemas informatizados de guarda de prontuarios; Lei 13.787/2018 exige
  certificado digital para digitalizar papel.
- Fuentes:
  [texto de la Ley 26.529](https://www.argentina.gob.ar/normativa/nacional/160432/texto),
  [Decreto 1089/12](https://www.argentina.gob.ar/normativa/nacional/199296/texto),
  [Ley CABA 5669](https://boletinoficial.buenosaires.gob.ar/normativaba/norma/340001),
  [Resolución CFO 91/2009](https://www.normasbrasil.com.br/norma/resolucao-91-2009_109448.html),
  [Lei 13.787/2018](https://planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13787.htm).

## Contenido de la historia (decisiones 10, 12, 14, 15)

Ley 26.529, resumen de los artículos leídos del texto oficial:
- Art. 12: documento obligatorio, cronológico, numerado y completo.
- Art. 14: el paciente es titular; copia autenticada en 48 horas, salvo
  emergencia.
- Art. 15: fecha de inicio; identificación del paciente y su núcleo familiar;
  identificación del profesional y su especialidad; registros claros de los
  actos; antecedentes genéticos, fisiológicos y patológicos; todo acto
  realizado o indicado, diagnóstico, pronóstico y evolución. Los asientos usan
  nomenclaturas y modelos universales de la OMS.
- Art. 16: forman parte los consentimientos informados y los estudios
  realizados, rechazados o abandonados.
- Art. 17: historia única por establecimiento, con clave uniforme.
- Art. 18: inviolable; los profesionales y establecimientos son depositarios;
  guarda mínima de 10 años desde la última actuación registrada.
- Art. 19: quiénes pueden pedirla (paciente, representante, cónyuge y
  herederos con autorización, profesionales con autorización del paciente).

## Odontograma (decisiones 6 y 7)

- Numeración FDI: permanentes 11-18, 21-28, 31-38, 41-48; temporales 51-55,
  61-65, 71-75, 81-85 (cinco por cuadrante). Convención de colores y símbolos
  (caries en rojo, obturación en azul o negro, X para ausente, círculo para
  extracción indicada, línea en la raíz para conducto) varía según la
  institución; no hay norma única. Corona e implante tienen símbolos propios
  según la fuente.
- Sistema de historia clínica digital de la Facultad de Odontología de la
  UNCuyo: tiene odontograma **inicial** y **actual**; herramientas por cara del
  diente con "a realizar" y "realizado"; piezas extraídas o por extraer; corona
  hecha o por hacer; perno muñón e implante; pieza erupcionando; ausencia
  sin signos de extracción; carillas; tramos de puente; comentarios por pieza
  (ej.: SR, SC, mancha blanca, Rx); "labor diaria" cargada por pieza; obra social
  y prestaciones nomencladas; guardar requiere autorización docente (el
  equivalente a la firma).
- Una ficha odontológica sigue un formato predeterminado; un estudio de la
  misma facultad sostiene que las fichas mal diseñadas no registran toda la
  información que exige una historia clínica.
- Fuentes:
  [AgendaPro, odontograma FDI](https://agendapro.com/blog/odontograma-fdi/),
  [UNCuyo, historia clínica vs ficha](https://www.fodonto.uncuyo.edu.ar/upload/historia-clinica-vs-ficha-odontologica.pdf),
  [UNCuyo, instructivo de historia clínica digital](https://www.fodonto.uncuyo.edu.ar/catedras/hcd-instructivo.pdf),
  [Revista de la Facultad de Odontología de la UBA, modelo unificado](https://revista.odontologia.uba.ar/index.php/rfouba/article/download/221/351/2515).

## Datos, OpenAI y registro (decisiones 2, 11, 13 y consulta legal)

- Ley 25.326, art. 21: inscripción de bases "destinadas a proporcionar
  informes"; una guía lo lee más amplio. **No se confirmó** si un consultorio
  debe inscribirse; el régimen de datos de salud (art. 8) y el del encargado
  (art. 25) tampoco se pudieron verificar. Trámite: Registro Nacional de Bases
  de Datos de la AAIP, por Trámites a Distancia.
- OpenAI, retención cero (fuentes secundarias): no es automática; sin ella la
  API puede retener entradas y salidas hasta 30 días para monitoreo de abuso;
  requiere aprobación; las funciones que guardan estado (Assistants,
  Conversations, vector stores, archivos) conservan lo suyo igual. Residencia
  regional solo encontrada para Europa. La página oficial dio 403 al leerla:
  **verificarla directamente**.
- Brasil, plazo de guarda del prontuário odontológico (investigado 15/11,
  reemplaza la búsqueda anterior que no encontró nada). El "20 años" **sí
  existe**, pero viene de la ley federal, no del CFO, y es el plazo desde el
  cual se **puede eliminar**, no un mínimo obligatorio:
  - [FAQ oficial del CFO (2026)](https://website.cfo.org.br/wp-content/uploads/2026/03/FAQ-PERGUNTAS-FREQUENTES-1.pdf),
    pregunta 17: Parecer CFO 125/92, guarda obligación del profesional, mínimo
    10 años desde la última visita; si el paciente tenía menos de 18 años, los
    10 años cuentan desde que cumple 18. Y agrega que la Lei 13.787/18 fija
    mínimo de 20 años desde el último registro, con posibles plazos diferenciados.
  - [Resolução CFO-SEC 91/2009](https://sistemas.cfo.org.br/visualizar/atos/RESOLU%C3%87%C3%83O/SEC/2009/91)
    (texto oficial leído): art. 8, papel no archivado electrónicamente, mínimo
    10 años desde el último registro; art. 7, prontuários archivados en medio
    óptico, microfilmado o digitalizado, **guarda permanente** "considerando a
    evolução tecnológica"; arts. 3-5, sistema sin papel solo con nivel NGS2, que
    exige firma digital (se autoriza ICP-Brasil); art. 4, con NGS1 no se puede
    eliminar el papel.
  - [Lei 13.787/2018](https://legis.senado.leg.br/norma/30763714/publicacao/30763749)
    (leída en el Senado, resumen con citas cortas; el Planalto redirigió), art. 6:
    pasados 20 años desde el último registro, los prontuários en papel y
    digitalizados **pueden** eliminarse; §1 plazos diferenciados por reglamento
    (investigación, fines legales y probatorios); §2 alternativa: devolver al
    paciente; §3 la eliminación protege intimidad y sigilo; §4 destino final y
    eliminación se registran; §5 aplica a todo prontuário, incluido el creado
    en formato electrónico. Arts. 2-5: digitalización con integridad,
    autenticidad y confidencialidad, ICP-Brasil u otro estándar legal, mismo
    valor probatorio que el original.
  - **Tensión sin resolver (interpretación nuestra):** la Res. 91 dice permanente
    para el digital; la ley, posterior y de mayor jerarquía, dice que a los 20
    años se puede eliminar, incluso lo electrónico (§5). No se encontró una
    resolución del CFO 2024-2026 que lo concilie ni que cambie los plazos.
  - Por estado: no se encontró ninguna ley estadual sobre el plazo; las normas
    son federales y del CFO. Un artículo secundario ([Jus](https://jus.com.br/artigos/77934/direito-odontologico-5-principais-duvidas))
    dice que muchos Conselhos Regionais recomiendan guardar indefinidamente;
    **no verificado en un CRO**.
  - LGPD art. 16: al terminar el tratamiento se elimina, salvo conservar por
    obligación legal o regulatoria (solo fuente secundaria, [Confidata](https://confidata.com.br/blog/odontologia-lgpd-consultorios-clinicas)).
  - **No confirmado:** reglamento que fije "plazos diferenciados" (no se
    encontró); vigencia consolidada de la Res. 91; prescripción civil (Código
    Civil, Código de Defensa del Consumidor), que no se buscó y queda para el
    abogado; si los 18 años del menor aplican también a los 20 de la ley.
- Ley 27.706 (2023): sistema federal de historias clínicas electrónicas,
  auditable y conectable; es otro motivo para usar códigos estándar (FDI).
  Algunas provincias tienen reglas propias (Santa Fe cuenta el plazo desde la
  última actualización).

## Demanda

La búsqueda no encontró datos de adopción de software frente a papel entre
dentistas argentinos ni foros útiles. Hay productos comerciales (por ejemplo
AgendaPro, Dendoo, Historia Clínica Digital), así que la clínica que quiera
dejar el papel tiene alternativas. Lo confirma el socio.

## Por qué no se esperó a un dentista

Lo que un dentista aportaría (abreviaturas propias, qué campos usa de verdad,
cómo anota) cambia valores y ayudas de carga, no las tablas; las tablas salen de
la ley y de la ficha universitaria. Se corrige con datos de prueba cuando se
pueda.
