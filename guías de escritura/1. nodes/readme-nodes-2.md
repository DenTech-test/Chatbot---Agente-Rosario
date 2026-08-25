# Template para notas de nodo (v2)

## Qué es esto
Plantilla con los parámetros de un nodo de n8n para comprender su funcionamiento a la perfección y tener el contexto adecuado del proyecto en todo momento. Pensada para que Claude pueda leer un solo archivo por nodo y entender cómo se comporta sin tener que abrir el JSON del workflow.

## Cómo usarla
- Copiar el **bloque base** para todo nodo.
- Agregar el **bloque condicional** que corresponda según el tipo de nodo (ver tabla más abajo). Un nodo puede no necesitar ningún bloque condicional, o necesitar más de uno si combina roles.
- Si un campo no aplica al nodo, escribir `N/A` en vez de borrar el campo — así queda claro que se evaluó y no que se olvidó completar.

| Tipo de nodo | Bloque condicional a agregar |
|---|---|
| AI Agent / Chat Model (LangChain, OpenAI, etc.) | Configuración de IA |
| toolWorkflow (invoca otro workflow como sub-agente) | Sub-workflow invocado |
| Redis / almacenamiento de estado / buffer / debounce | Estado y buffer |

---

## BLOQUE BASE (obligatorio para todo nodo)

# Nodo XX: [Nombre del nodo]

- **ID en n8n**: identificador interno del nodo (nombre técnico o slug usado en el canvas).
- **Workflow / archivo**: nombre del archivo `.json` del workflow al que pertenece este nodo (ej. `Agente recepción (audio y texto).json`). Necesario porque van a existir varios flujos conectados entre sí, y un mismo ID puede repetirse entre archivos distintos.
- **Tipo**: tipo real de n8n (Webhook, HTTP Request, Switch, If, Set/Edit Fields, Code, Redis, AI Agent, Google Calendar Tool, Tool Workflow, Wait, etc.).
- **Nombre visible**: nombre tal cual aparece en el canvas de n8n.
- **Grupo funcional**: rol funcional dentro del sistema, no el nombre del flujo principal (ej. "forma parte del buffer de Redis", "forma parte de los filtros iniciales", "forma parte del enrutamiento cliente/dentista"). Sirve para entender relaciones entre nodos sin depender de a qué flujo pertenecen.
- **Estado**: Productivo / En pruebas / Pendiente de implementar / Deprecado.

- **Descripción**:
  Qué hace este nodo en el sistema, en 1-3 frases.

- **Rol en el sistema**:
  Por qué está aquí, qué problema resuelve, qué pasaría si no estuviera.

- **Credenciales**:
  - Credencial usada (nombre en n8n) y servicio al que pertenece (ej. `Google Calendar OAuth2 - Clínica Rosaio`, `OpenAI API Key`, `Redis - Buffer mensajes`, `Header Auth - Supabase`).
  - `N/A` si el nodo no requiere credenciales.

- **Entradas**:
  - Qué datos recibe (schema o ejemplo JSON real, no genérico).
  - De qué nodo(s) viene (ID/nombre).

- **Parámetros técnicos**:
  Valores reales configurados en el nodo — no la lógica de negocio, sino los settings tal cual están puestos. Ejemplos según tipo:
  - HTTP Request: método, URL, headers, query params, body/contentType.
  - Switch / If: cada condición evaluada (campo, operador, valor de comparación).
  - Set / Edit Fields: qué campos asigna y con qué valor/expresión.
  - Code: lenguaje (JS/Python) y resumen de qué hace el script (no pegar el código completo salvo que sea corto y crítico).
  - Wait: tiempo/condición de espera.

- **Expresiones clave**:
  Expresiones n8n literales usadas en este nodo (formato `{{...}}`) y qué resuelven. Ejemplo:
  - `{{$json.body.sender}}` → número de WhatsApp del remitente.
  - `{{$node["Webhook"].json.body.message.text}}` → texto del mensaje entrante.
  - `N/A` si el nodo no usa expresiones (ej. un Webhook de entrada).

- **Comportamiento**:
  - Qué lógica de negocio aplica (en lenguaje natural, apoyándose en los parámetros técnicos de arriba).
  - Qué decisiones toma y bajo qué condiciones.

- **Salidas**:
  - Qué datos genera (schema o ejemplo JSON real).
  - A qué nodo(s) va.

- **Conexiones**:
  - Nodo(s) anterior(es): ID/nombre. `None` si es nodo de inicio.
  - Nodo(s) siguiente(s): si el nodo tiene una sola salida, ID/nombre directo. Si tiene múltiples ramas (Switch/If/Merge), usar tabla:

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 | ejemplo: `rol == "cliente"` | `nodo-x` |
    | Output 1 | ejemplo: `rol == "dentista"` | `nodo-y` |

- **Manejo de errores (configuración)**:
  - ¿Tiene "Continue On Fail" activado? ¿Reintenta (Retry On Fail)? ¿Tiene una rama de error conectada a otro nodo?
  - `N/A` si usa el comportamiento por defecto de n8n (falla y detiene el workflow).

- **Notas / gotchas**:
  - Problemas conocidos, configuraciones críticas, cosas no obvias que rompieron antes o podrían romper.

- **Historial de cambios**:
  - Fecha y descripción de modificaciones.

---

## BLOQUE CONDICIONAL: Configuración de IA
*(agregar solo si el nodo es un AI Agent, Chat Model, o similar)*

- **Modelo**: nombre exacto del modelo usado (ej. `gpt-4o-mini`).
- **Temperature / parámetros de generación**: valores configurados.
- **System prompt**: texto completo del prompt de sistema (o referencia al archivo/nodo donde vive si es muy largo).
- **Tools adjuntas**: lista de tools conectadas a este Agent (nombre de cada tool + qué hace en 1 línea).
- **Memoria / contexto**: cómo maneja el historial de conversación (buffer window, ventana de N mensajes, sin memoria, etc.).

## BLOQUE CONDICIONAL: Sub-workflow invocado
*(agregar solo si el nodo es tipo Tool Workflow / Execute Workflow)*

- **Workflow invocado**: nombre del sub-workflow que este nodo dispara.
- **Tools que expone**: si el sub-workflow actúa como un agente con múltiples tools (ej. AGENDAR TURNO, BUSCAR TURNO, CAMBIAR TURNO, CANCELAR TURNO, VER_DISPONIBILIDAD), listarlas con 1 línea de qué hace cada una.
- **Input que espera**: schema/ejemplo de qué datos necesita recibir el sub-workflow para funcionar.
- **Output que devuelve**: schema/ejemplo de qué devuelve al workflow que lo invocó.

## BLOQUE CONDICIONAL: Estado y buffer
*(agregar solo si el nodo es Redis u otro mecanismo de estado/buffer/debounce)*

- **Key pattern**: formato de la clave usada (ej. `buffer:{{$json.body.sender}}`).
- **Operación**: get / set / incr / expire / del, etc.
- **TTL**: tiempo de vida de la clave, si aplica.
- **Propósito del buffer/debounce**: qué problema resuelve (ej. "espera 8 segundos por si el cliente manda varios mensajes seguidos antes de procesar como uno solo").