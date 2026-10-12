# Índice del flujo: Derivar a dentista

## Visión global

Marca la conversación con necesita-dentista conservando etiquetas y solicita el aviso a un dentista sin esperar. Responde con un objeto fijo; un fallo de etiquetas o de aviso no bloquea esa respuesta.

ID `z976901fyjbuhaBy` · `updatedAt` `2026-10-11T22:30:39.120Z` · versión publicada = borrador, verificado con n8n-nativo.

## Nodos principales

- [01-trigger-derivar-a-dentista.md](<../../nodos/4-Compartidas/Derivar a dentista/01-trigger-derivar-a-dentista.md>) → When Executed by Another Workflow.
- [02-traer-etiquetas-actuales.md](<../../nodos/4-Compartidas/Derivar a dentista/02-traer-etiquetas-actuales.md>) → Traer etiquetas actuales.
- [03-agregar-etiqueta-nueva.md](<../../nodos/4-Compartidas/Derivar a dentista/03-agregar-etiqueta-nueva.md>) → Agregar etiqueta nueva.
- [04-guardar-etiquetas.md](<../../nodos/4-Compartidas/Derivar a dentista/04-guardar-etiquetas.md>) → Guardar etiquetas.
- [05-call-avisar-derivacion-a-dentista.md](<../../nodos/4-Compartidas/Derivar a dentista/05-call-avisar-derivacion-a-dentista.md>) → Call 'Avisar derivación a dentista'.
- [06-responder.md](<../../nodos/4-Compartidas/Derivar a dentista/06-responder.md>) → Responder.

## Conexiones y lógica

### When Executed by Another Workflow

- **`When Executed by Another Workflow` → `Traer etiquetas actuales`** (`main`, output 0 → input 0).
  - **Razón**: Lee las etiquetas antes de combinarlas. Si falla, saltea la escritura de etiquetas y solicita el aviso al dentista.
  - **Lógica**: Recibe account_id, conversation_id, motivo y el nuevo cliente_id para marcar la conversación y seleccionar al dentista.

### Traer etiquetas actuales

- **`Traer etiquetas actuales` → `Agregar etiqueta nueva`** (`main`, output 0 → input 0).
  - **Razón**: Entrega el resultado al siguiente paso del recorrido; su nota detalla el contrato y las expresiones.
  - **Lógica**: Lee las etiquetas antes de combinarlas. Si falla, saltea la escritura de etiquetas y solicita el aviso al dentista.
- **`Traer etiquetas actuales` → `Call 'Avisar derivación a dentista'`** (`main`, output 1 → input 0).
  - **Razón**: Captura el error en el destino indicado para continuar sin perder la contención.
  - **Lógica**: Lee las etiquetas antes de combinarlas. Si falla, saltea la escritura de etiquetas y solicita el aviso al dentista.

### Agregar etiqueta nueva

- **`Agregar etiqueta nueva` → `Guardar etiquetas`** (`main`, output 0 → input 0).
  - **Razón**: Guarda la lista completa de etiquetas sin borrar las previas y después solicita el aviso; una falla no impide continuar.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### Guardar etiquetas

- **`Guardar etiquetas` → `Call 'Avisar derivación a dentista'`** (`main`, output 0 → input 0).
  - **Razón**: Inicia el workflow de aviso sin esperar su resultado y continúa a la respuesta fija, también ante un error al iniciar la llamada.
  - **Lógica**: Guarda la lista completa de etiquetas sin borrar las previas y después solicita el aviso; una falla no impide continuar.

### Call 'Avisar derivación a dentista'

- **`Call 'Avisar derivación a dentista'` → `Responder`** (`main`, output 0 → input 0).
  - **Razón**: waitForSubWorkflow: false; la respuesta fija no depende del resultado del aviso.
  - **Lógica**: Inicia el workflow de aviso sin esperar su resultado y continúa a la respuesta fija, también ante un error al iniciar la llamada.

## Estado actual del flujo

- **Implementados**: 6 nodos publicados.
- **En desarrollo**: N/A para esta tanda.
- **Pendientes / límites**: el resultado fijo no confirma entrega del aviso ni escritura exitosa de etiquetas.

## Historial de cambios

- 2026-08-10: workflow creado, probado y verificado; documentación inicial
  (como parte de `index/index-Asesor dentista.md`).
- 2026-09-24: índice propio escrito en `index/4-Compartidas/` (estructura
  nueva del L4), separado del índice compartido de "Asesor dentista". Las 4
  notas de nodo (movidas por el L0 desde `nodos-Asesor dentista/32...35`)
  verificadas contra n8n (updatedAt 2026-09-06T20:01:03.695Z) — coinciden
  sin cambios.
- 2026-10-12: tanda-renegociacion; conexiones contrastadas una por una contra la versión publicada. Decisión 3: el aviso corre aparte para que el paciente reciba una respuesta sin esperar su envío. Si falla la lectura de etiquetas, se evita sobrescribir las existentes; el aviso se solicita igualmente.
