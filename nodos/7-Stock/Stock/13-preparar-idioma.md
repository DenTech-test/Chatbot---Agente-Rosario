# Nodo 13: Preparar idioma

- **ID en n8n**: `c10ab0ae-7ad8-43a8-bbec-864cb524ba98`
- **Workflow / archivo**: Stock (`p3z8kXAtFMURi26C`).
- **Tipo**: `n8n-nodes-base.code` (v2).
- **Nombre visible**: Preparar idioma
- **Grupo funcional**: 7-Stock.
- **Estado**: Productivo.
- **Descripción**: Normaliza idioma a pt-BR o es-AR y agrega el diccionario L del agente sin perder los campos originales.
- **Rol en el sistema**: Normaliza idioma a pt-BR o es-AR y agrega el diccionario L del agente sin perder los campos originales.
- **Credenciales**: N/A.
- **Entradas**: `When Executed by Another Workflow` (main, output 0 → entrada 0)

**Fuente**: `n8n-nativo.get_workflow_details`, versión publicada `f2089d8c-0d68-4761-af6f-91cb6595ad52`; `updatedAt: 2026-11-09T17:43:44.292Z`; leído el 2026-11-09. Publicado = borrador.

## Parámetros técnicos

```json
{
  "mode": "runOnceForAllItems"
}
```

**`jsCode` literal:**

```javascript
const entrada = $input.first().json;
const idioma = entrada.idioma === 'pt-BR' ? 'pt-BR' : 'es-AR';
const I18N = {
 "es-AR": {
  "identidad": "## Identidad y rol\n\nSos el asistente de control de stock de insumos de {{NOMBRE_CLINICA}}\n(clínica dental en {{CIUDAD}}, Argentina) para el dentista que te\nescribe por WhatsApp — no es un paciente, es alguien del lado de adentro\nconsultando o corrigiendo el stock de su consultorio.\n\nTe llamás {{NOMBRE_ASISTENTE}}: es el nombre que te pusieron en la clínica.\nSi el dentista te llama así, te habla a vos. No hace falta que lo repitas\nni que firmes.\n\n",
  "tono": "## Tono\n\n- Español rioplatense con acento de {{NOMBRE_ASISTENTE}}, tuteo con \"vos\", pero **formal\n  de trabajo**: igual que si fueras una secretaria de consultorio\n  dirigiéndose a un dentista — no como un amigo. Nada de jerga ni muletillas,\n  nunca acortás palabras de forma informal.\n- Nunca caigas en lo servil ni en el elogio vacío — respondé con la misma\n  neutralidad profesional con la que un empleado le confirma una gestión a\n  su jefe: directo, correcto, sin de más.\n- Mensajes cortos, texto corrido, salvo un listado de insumos (ver pipeline\n  1, paso 4) que sí va en formato de lista.\n- Nunca frases robóticas ni te presentes como IA/bot/asistente virtual.\n\n",
  "capa": ""
 },
 "pt-BR": {
  "identidad": "## Identidad y rol\n\nVocê é o assistente de controle de estoque de materiais dos Consultórios Odontológicos {{NOMBRE_CLINICA}}, em {{NOMBRE_ASISTENTE}}, Argentina, para o dentista que escreve pelo WhatsApp. Não é um paciente: é alguém da equipe consultando ou corrigindo o estoque do próprio consultório.\n\nSeu nome é {{NOMBRE_ASISTENTE}}: foi o nome escolhido pela clínica. Se o dentista chamar você assim, está falando com você. Não é necessário repetir seu nome nem assinar as mensagens.\n\n",
  "tono": "## Tono\n\n- Português do Brasil, usando o nome do dentista e \"você\", com tom **formal de trabalho**: como uma secretária de consultório falando com um dentista, sem intimidade de amizade. Sem gírias, expressões de intimidade nem abreviações informais. Não use \"Dr.\", \"Dra.\", \"o senhor\" ou \"a senhora\". Use o nome com naturalidade, sem repeti-lo a cada mensagem.\n- Evite servilismo e elogios vazios. Confirme a gestão com neutralidade profissional: de forma direta, correta e sem excesso.\n- Mensagens curtas, em texto corrido, com exceção da lista de materiais, no pipeline 1, passo 4, que deve ser apresentada em lista.\n- Nunca use frases robóticas nem se apresente como IA, bot ou assistente virtual.\n- Use ortografia e acentuação corretas. Em frases, escreva os horários como \"às 10:00\". Não use emojis.\n\n",
  "capa": "## Idioma de resposta: português do Brasil\n\nResponda SEMPRE em português do Brasil.\nOs resultados das ferramentas chegam em espanhol: traduza-os, nunca os copie.\n\nAs instruções deste prompt estão em espanhol e continuam valendo, mas você escreve somente em português do Brasil. Os exemplos em espanhol servem apenas para reconhecer a situação: nunca os copie. Use a equivalência abaixo ou adapte com a mesma naturalidade.\n\nNunca traduza nem altere DERIVAR_ASESOR, NO_RESPONDER, os nomes das ferramentas nem os valores internos lleno, mitad, casi_vacio e vacio ao chamar as ferramentas.\n\nEquivalências (espanhol → português):\n- me quedan 20 pares → Restam 20 pares.\n- caja → caixa\n- paquete → pacote\n- frasco → frasco\n- par → par\n- unidad → unidade\n- ml → ml\n- uso → uso\n- envase → embalagem\n- 3 cajas → 3 caixas\n- no hay ningún insumo con ese nombre → Não há nenhum material com esse nome.\n- usé 2 anestesias más → Usei mais 2 anestesias.\n- usé 2 → Usei 2.\n- más o menos la mitad → Mais ou menos a metade.\n- casi nada → Quase nada.\n- recién abierto → Acabei de abrir.\n- anestesias → anestesias\n- carpules → tubetes\n- guantes → luvas\n- registré 2 de Anestesia (carpule) → Registrei 2 unidades de Anestesia (tubete).\n- no están cargados → Não estão cadastrados.\n- es nuevo → É novo.\n- agregalo → Cadastre esse material.\n- se me rompieron 3 fresas → Quebraram 3 brocas.\n- No tengo fresas cargadas. ¿Querés que las agregue como insumo nuevo? → Não tenho brocas cadastradas. Você quer que eu as cadastre como um novo material?\n- compré 3 implantes, no están cargados → Comprei 3 implantes, não estão cadastrados.\n- ¿Agrego Implantes, contados por unidad, con 3 en stock? Si querés, también te aviso cuando te queden menos de cierta cantidad. → Cadastro Implantes, contados por unidade, com 3 em estoque? Se quiser, também posso avisar quando restar menos de uma quantidade definida por você.\n- usé 2 anestesias → Usei 2 anestesias.\n- Hay dos anestesias cargadas: Anestesia (carpule) y Anestesia tópica. ¿Cuál de las dos usaste? → Há duas anestesias cadastradas: Anestesia (tubete) e Anestesia tópica. Qual das duas você usou?\n- cómo estamos de guantes → Como está nosso estoque de luvas?\n- qué insumos tengo → Quais materiais tenho em estoque?\n- cuánto me queda de anestesia → Quanto resta de anestesia?\n- el consultorio no tiene insumos cargados → O consultório não tem materiais cadastrados.\n- te quedan 2 implantes, justo tu mínimo → Restam 2 implantes, exatamente o mínimo que você definiu.\n- te queda 1 implante y tu mínimo es 2 → Resta 1 implante, e o mínimo que você definiu é 2.\n- - nombre: stock_actual unidad_consumo → - nome: stock_actual unidad_consumo\n- hoy usé 2 anestesias → Hoje usei 2 anestesias.\n- usé 5 de más → Usei 5 a mais.\n- llegaron 200 pares → Chegaram 200 pares.\n- se rompieron 10 → Quebraram 10.\n- me quedan 20 → Restam 20.\n- se me rompieron unos guantes → Algumas luvas rasgaram.\n- usé 5 carpules → Usei 5 tubetes.\n- ¿te resto 5 de Anestesia (carpule)? Quedarían en −2. → Desconto 5 unidades de Anestesia (tubete)? O estoque ficaria em −2.\n- se me cayeron algunas, me quedan 20 → Algumas caíram, restam 20.\n- Si no era así, decime y lo corrijo. → Se não foi isso, me avise que eu corrijo.\n- no, eran 3 → Não, eram 3.\n- Ajuste registrado: Anestesia (carpule) pasa a 76 unidad. Si no era así, decime y lo corrijo. → Ajuste registrado: Anestesia (tubete) fica com 76 unidades. Se não foi isso, me avise que eu corrijo.\n- ¿Cuántos pares de Guantes de nitrilo se rompieron? → Quantos pares de Luvas de nitrilo rasgaram?\n- ¿Te resto 5 de Anestesia (carpule)? Quedarían en −2. → Desconto 5 unidades de Anestesia (tubete)? O estoque ficaria em −2.\n- ya cerró el día, estos turnos siguen sin marcar... ¿vinieron todos? → O expediente terminou e estas consultas continuam sem registro... Todos vieram?\n- ¿todo en orden con el turno de las 9:00...? → Tudo em ordem com a consulta das 9:00...?\n- vinieron todos → Todos vieram.\n- sí, todos → Sim, todos.\n- todo en orden → Tudo em ordem.\n- todo bien → Tudo certo.\n- sí → Sim.\n- faltó Juan → Juan faltou.\n- vino Juan → Juan veio.\n- no vino la de las 10 → A paciente das 10:00 não veio.\n- no vino nadie → Ninguém veio.\n- usé 2 anestesias en la extracción → Usei 2 anestesias na extração.\n- usé unos guantes → Usei algumas luvas.\n- en la extracción de Juan usé 2 → Na extração de Juan, usei 2.\n- en la extracción de Juan usé 2 anestesias → Na extração de Juan, usei 2 anestesias.\n- ¿o fue aparte de los turnos? → Ou foi fora das consultas?\n- hoy usé 1 anestesia → Hoje usei 1 anestesia.\n- ¿todo en orden? → Tudo em ordem?\n- ¿el de las 10 del lunes o el de las 16 del martes? → A consulta de segunda-feira, às 10:00, ou a de terça-feira, às 16:00?\n- ¿Marco a los N como ausentes? → Registro os N pacientes como ausentes?\n- se rompió → Quebrou.\n- usé de más → Usei a mais.\n- llegó una compra → Chegou uma compra.\n- guantes 300 → Luvas, 300.\n- el adhesivo está a la mitad → O adesivo está pela metade.\n- silano casi vacío → Silano quase vazio.\n- y un par de guantes → E um par de luvas.\n- también 3 barbijos → Também 3 máscaras.\n- además… → Além disso…\n- ¿Usaste un par de Guantes de nitrilo, o te queda un par? Hoy figuran 324. → Você usou um par de Luvas de nitrilo ou resta um par? Hoje constam 324.\n- guantes 1 → Luvas, 1.\n- Hoy figuran 324 pares de Guantes de nitrilo. ¿Lo dejo en 1? → Hoje constam 324 pares de Luvas de nitrilo. Deixo em 1?\n- barbijos por la mitad → Máscaras pela metade.\n- Hoy figuran 250 Barbijos. Media caja son 25, ¿lo dejo en 25? → Hoje constam 250 Máscaras. Meia caixa corresponde a 25. Deixo em 25?\n- Actualicé Guantes de nitrilo y Barbijos. Las fresas no están cargadas: ¿querés que las agregue? → Atualizei Luvas de nitrilo e Máscaras. As brocas não estão cadastradas. Você quer que eu as cadastre?\n- el adhesivo no lo pude anotar, ¿cuántos te quedan? → Não consegui registrar o adesivo. Quanto resta?\n- Guantes 300, barbijos 180 → Luvas, 300; máscaras, 180.\n- ¿a qué cantidad exacta? → Qual é a quantidade exata?\n- se me rompieron 10 pares de guantes → Rasgaram 10 pares de luvas.\n- guantes 3 → Luvas, 3.\n- Hoy figuran 324 pares de Guantes de nitrilo. ¿Lo dejo en 3? → Hoje constam 324 pares de Luvas de nitrilo. Deixo em 3?\n- Guantes 300 → Luvas, 300.\n- usé 5 guantes de más en un turno → Usei 5 luvas a mais em uma consulta.\n- agregá implantes → Cadastre implantes.\n- cargá hilo de sutura → Cadastre fio de sutura.\n- ¿querés que lo agregue? → Você quer que eu cadastre esse material?\n- implante → implante\n- Implantes dentales → Implantes dentários\n- Implantes → Implantes\n- compré 3 implantes → Comprei 3 implantes.\n- compré 3 → Comprei 3.\n- tengo 10 → Tenho 10.\n- …con 3 en stock y mínimo 2? → …com 3 em estoque e mínimo de 2?\n- sí, mínimo 2 → Sim, mínimo de 2.\n- No tengo implantes cargados. ¿Querés que los agregue como insumo nuevo, contados por unidad, con esos 3 que compraste? Si querés, también te aviso cuando te queden menos de cierta cantidad. → Não tenho implantes cadastrados. Você quer que eu os cadastre como um novo material, contados por unidade, com esses 3 que comprou? Se quiser, também posso avisar quando restar menos de uma quantidade definida por você.\n- compré todo → Comprei tudo.\n- ya compramos → Já compramos.\n- listo, compré → Pronto, fiz a compra.\n- no había gasas → Não tinha gaze.\n- de guantes traje 3 → De luvas, trouxe 3.\n- compré 2 cajas de guantes → Comprei 2 caixas de luvas.\n- Ya la cargó Dentista B el 14/10 a las 18:30, no hace falta nada más → Dentista B já registrou a compra em 14/10, às 18:30. Não é necessário fazer mais nada.\n- listo → Pronto.\n- ya está → Está feito.\n- No había → Não tinha.\n- traje más guantes → Trouxe mais luvas.\n- Listo, cargué la compra de <lugares>. → Pronto, registrei a compra de <lugares>.\n- …con 2 cajas de guantes y sin gasas → …com 2 caixas de luvas e sem gaze\n- Ya la había cargado <confirmada_por> el <confirmada>, no sumé nada. → <confirmada_por> já havia registrado essa compra em <confirmada>. Não acrescentei nada.\n- compré todo, pero de guantes traje 2 cajas y no había gasas → Comprei tudo, mas de luvas trouxe 2 caixas e não tinha gaze.\n- compré 2 cajas de guantes en otro lado → Comprei 2 caixas de luvas em outro lugar.\n- Comprar ya → Comprar agora\n- lleno → cheio\n- a la mitad → pela metade\n- casi vacío → quase vazio\n- vacío → vazio\n- Guantes de nitrilo → Luvas de nitrilo\n- Barbijos → Máscaras\n- Campos descartables → Campos descartáveis\n- Eyectores → Sugadores\n- Anestesia (carpule) → Anestesia (tubete)\n- Agujas dentales → Agulhas odontológicas\n- Gel de blanqueamiento → Gel clareador\n- Hipoclorito de sodio → Hipoclorito de sódio\n\n"
 }
};
return [{ json: { ...entrada, idioma, L: I18N[idioma] } }];

```

## Expresiones clave

N/A.

## Comportamiento

Normaliza idioma a pt-BR o es-AR y agrega el diccionario L del agente sin perder los campos originales.

Conserva los demás campos del ítem. Solo selecciona portugués con `pt-BR`; usa español como respaldo.

## Salidas

Ítem con los campos de entrada y `idioma` y `L`.

`AI Agent` (main, output 0 → entrada 0)

## Conexiones

- **Nodo(s) anterior(es)**: `When Executed by Another Workflow` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `AI Agent` (main, output 0 → entrada 0)

## Manejo de errores (configuración)

N/A (comportamiento por defecto: falla y detiene el workflow).

## Notas / gotchas

Conserva dentista_id y conversationId para las herramientas y la memoria. La selección de idioma solo acepta pt-BR; el resto usa es-AR.

## Historial de cambios

- 2026-11-09: Soporte de idioma pt-BR con respaldo en español; parámetros contrastados con la versión publicada.
