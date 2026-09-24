# Nodo 38: Edit Fields (Cerebro del agente)

- **ID en n8n**: `fa627d2d-4ea9-47d3-b8c6-f19f67ee0be8`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Edit Fields
- **Grupo funcional**: Enrutamiento cliente/dentista (rama paciente)
- **Estado**: Productivo.

- **Descripción**:
  Reasigna `conversationId`/`accountId` como tipo `number` (tomados de
  `Preparar entrada`) antes de entrar al `AI Agent` de pacientes,
  descartando el resto de los campos del ítem.

- **Rol en el sistema**:
  No formaba parte del diseño original de `asesor-dentista.md` — es un
  hallazgo encontrado durante la verificación del 2026-08-10 (no
  documentado hasta esta nota, ver `pickup/handoff/latest.md`, sesión
  2026-08-10 "sesión Asesor Dentista — paso 7 verificado"). Existe para
  blindar `Call 'Derivar a dentista'` (tool que lee `$json.accountId`/
  `$json.conversationId` en vez de referenciar `'Llamada de recepción'`
  directo) de un bug conocido: las referencias `$('Nombre del nodo')`
  dentro de sub-nodos del `AI Agent` (memoria, tools) no son confiables una
  vez que hay llamadas a herramientas de por medio, en especial
  sub-workflows (ver `Archivo/cerebro del agente/nodes/09-ai-agent.md`,
  bug de `sessionKey` vacío). Este `Set` resuelve esos dos campos en el
  flujo principal (contexto seguro) para que las tools que los necesiten
  los lean de `$json`, no de una referencia cruzada frágil.

- **Credenciales**: N/A.

- **Entradas**: ítem completo con todos los campos de `Preparar entrada`. Viene de: `If: ¿es dentista?` (rama false).

- **Parámetros técnicos**:
  - Assignments (modo no "keep all fields" — solo declara estos 2 campos, el resto del ítem se descarta):
    - `conversationId` (number) = `={{ $('Preparar entrada').item.json.conversationId }}`.
    - `accountId` (number) = `={{ $('Preparar entrada').item.json.accountId }}`.

- **Expresiones clave**:
  - `{{ $('Preparar entrada').item.json.conversationId }}` / `.accountId` →
    referencia cruzada al nodo `Preparar entrada`, segura acá porque ocurre
    en el flujo principal, antes de cualquier tool call.

- **Comportamiento**: El ítem que sale de este nodo **solo** tiene
  `conversationId`/`accountId` — cualquier expresión del `AI Agent` que
  necesite otro campo (`nombre`, `chatInput`, `contextoTemporal`) tiene que
  referenciar `$('Preparar entrada')` explícitamente, no `$json` a secas
  (ver `Archivo/cerebro del agente/nodes/09-ai-agent.md`, "Entradas").

- **Salidas**: `{ conversationId: number, accountId: number }`. Va a: `AI Agent`.

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿es dentista?` (rama false).
  - Nodo(s) siguiente(s): `AI Agent`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Solo está en la rama `false` (paciente) — la rama `true` (dentista) va
    directo de `If: ¿es dentista?` a `Call 'Asesor dentista'`, sin pasar por
    este nodo (ese sub-workflow arma su `conversationId`/`sessionKey` de
    otra forma, dentro de su propio trigger).
  - **Riesgo residual conocido, sin corregir**: `Call 'Derivar a dentista'`
    mapea `account_id`/`conversation_id` con `$json.accountId`/
    `$json.conversationId` (gracias a este nodo) — correcto. Pero otras
    tools de "Cerebro del agente" siguen usando referencias cruzadas por
    nombre de nodo en otros campos; si se encadenan dos tools que ejecutan
    sub-workflow en el mismo turno, ese patrón podría reproducir el mismo
    tipo de bug. No es un riesgo introducido por este nodo, es preexistente
    (ver `Archivo/cerebro del agente/nodes/09-ai-agent.md`).

- **Historial de cambios**:
  - 2026-08-10: nodo creado como parte de la integración de "Asesor
    dentista" a "Cerebro del agente"; confirmado en la verificación
    posterior de la misma fecha.
