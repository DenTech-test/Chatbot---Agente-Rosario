# Índice del flujo: Derivar a dentista

## Visión global

Sub-workflow compartido, invocado como tool por "Cerebro del agente" cuando
ninguna otra tool resuelve el pedido del paciente. Implementa la versión
mínima de derivación a un humano: etiqueta la conversación de Chatwoot con
`necesita-dentista` para que un dentista la revise en el panel, en vez de
decirle al paciente "llamá a la clínica". No manda ningún aviso por un
canal externo (Telegram, WhatsApp a un dentista, etc.) — eso queda diferido.

## Nodos principales

- `01-trigger-derivar-a-dentista.md` → recibe `account_id`,
  `conversation_id` y `motivo` desde "Cerebro del agente".
- `02-traer-etiquetas-actuales.md` → trae la lista de etiquetas actuales de
  la conversación.
- `03-agregar-etiqueta-nueva.md` → combina las etiquetas actuales con
  `necesita-dentista`, deduplicando.
- `04-guardar-etiquetas.md` → guarda la lista combinada en Chatwoot.

## Conexiones y lógica

### Derivación mínima real

- **`When Executed by Another Workflow` → `Traer etiquetas actuales` → `Agregar etiqueta nueva` → `Guardar etiquetas`**
  - **Razón**: la API de labels de Chatwoot reemplaza la lista completa de
    etiquetas de una conversación, nunca la agrega — hay que traer las
    actuales antes de escribir, para no borrar etiquetas que la
    conversación ya tuviera.
  - **Lógica**: GET de las etiquetas actuales → combinar con
    `necesita-dentista` (deduplicado con `Set` de JS) → POST con la lista
    combinada.

## Estado actual del flujo

- **Implementados**: los 4 nodos, activo y en producción en n8n (id
  `z976901fyjbuhaBy`), probado con datos reales el 2026-08-10 (ejecución
  `2766`, disparada desde "Cerebro del agente").
- **En desarrollo**: ninguno.
- **Pendientes**: aviso por canal externo cuando se deriva una
  conversación ("derivación activa") — construcción diferida, sin canal
  definido todavía.

## Historial de cambios

- 2026-08-10: workflow creado, probado y verificado; documentación inicial
  (como parte de `index/index-Asesor dentista.md`).
- 2026-09-24: índice propio escrito en `index/4-Compartidas/` (estructura
  nueva del L4), separado del índice compartido de "Asesor dentista". Las 4
  notas de nodo (movidas por el L0 desde `nodos-Asesor dentista/32...35`)
  verificadas contra n8n (updatedAt 2026-09-06T20:01:03.695Z) — coinciden
  sin cambios.
