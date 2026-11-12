# Datos de la clínica — plantilla (completar en `datos-clinica.local.md`)

> Ficha de lo que cambia de una clínica a otra. En el repo solo aparecen los
> marcadores de la primera columna; los valores reales van en
> `config/datos-clinica.local.md` (misma tabla, no se sube a git). Para una
> clínica nueva: copiar este archivo a `datos-clinica.local.md` y completarlo.

## Personas

| Marcador | Valor real | Dónde se usa |
|---|---|---|
| `Dueño` | ``  | autor de las decisiones en planes y handoff |
| `Dueño` (apellido) | ``  | pinData de flujos viejos |
| `<tel-redactado>` (dueño) | ``  | pinData, pruebas por WhatsApp (cliente id 13) |
| `<tel-redactado>` (dueño, sin +) | ``  | identifier de WhatsApp en Chatwoot |
| `<email-redactado>` | ``  | contacto de Chatwoot, autor git viejo |
| `<TELEGRAM_CHAT_ID>` | ``  | Notificación de error |
| `Dentista A` (id 9) | ``  | |
| `<tel-redactado>` (Dentista A) | ``  | |
| `Dentista B` (id 10) | ``  | |
| `Dentista C` (id 11) | ``  | |
| `Dentista D` (id 12) | ``  | |
| `Paciente P1` (cliente id 7) | ``  | |
| `Paciente P1` (variante) | ``  | |
| `Paciente P2` | ``  | |
| `<tel-redactado>` (Paciente P2) | ``  | |
| `<tel-redactado>` (otro, plan no-atiendo) | ``  | |
| `<TEL_PRUEBA>` | `` | prefijo de los teléfonos falsos de los contactos de prueba (paciente …01, dentista …02) |

## Clínica

| Marcador | Valor real | Dónde se usa |
|---|---|---|
| `{{NOMBRE_CLINICA}}` | ``  | prompts |
| `{{NOMBRE_CLINICA}}` (corto) | ``  | prompts, planes |
| `{{NOMBRE_ASISTENTE}}` | ``  | prompts: nombre de persona del asistente; se lo ponen los dentistas, con los pacientes solo lo dice si le preguntan (pregunta A1b del cuestionario) |
| `{{DIRECCION}}` | ``  | prompts |
| `{{DIRECCION_PRUEBA_VIEJA}}` | ``  | flujos viejos |
| `{{HORARIO}}` | ``  | prompts |
| `{{CIUDAD}}` | ``  | prompts ("hora {{CIUDAD}}"), planes. **No** se reemplaza dentro de nombres de n8n: "Agente rosario", "Google Calendar - Clínica rosario" |
| `MODO_OBRA_SOCIAL` | `sin_configurar` | módulos del prompt; valores posibles: sin_configurar, no_trabaja, informa, pide |
| `MODO_ASIGNACION` | `preguntar` | módulos del prompt; valores posibles: preguntar, mismo_dentista, primero_libre |
| `MODO_PRECIOS` | `mostrar` | módulos del prompt; valores posibles: mostrar, no_mostrar (tiene que coincidir con `precios_ajustes.modo`; pregunta C2b del cuestionario) |

## Instalación

| Marcador | Valor real | Dónde se usa |
|---|---|---|
| `<N8N_HOST>` | ``  | n8n de producción |
| `<CHATWOOT_HOST>` | ``  | Chatwoot |
| `<EASYPANEL_HOST>` | ``  | |
| `<SUPABASE_PROJECT_REF>` | ``  | `.mcp.json` (vía `${SUPABASE_PROJECT_REF}`), conector de claude.ai |
| `<WEBHOOK_PATH>` | ``  | webhook de Recepción anterior |
| `<WEBHOOK_PATH_2>` | ``  | webhook viejo |
| `<N8N_CLOUD_VIEJO>` | ``  | instancia vieja |
| `<redactado>` (pubsub_token Chatwoot) | ``  | pinData viejo |
| `<GCAL_ID_1>` | ``  | calendario de un dentista |
| `<GCAL_ID_2>` | ``  | calendario de un dentista |
| `<GCAL_ID_3>` | ``  | calendario de un dentista |
| `<GCAL_ID_4>` | ``  | calendario compartido de Dentista A y B |
| `<SHEET_ID_STOCK>` | `` | planilla espejo de stock (Google Sheets) |

## Instancia (una por clínica; `today's plan/manual-instalacion.md`, parte 2)

| Dato | Valor real | Dónde se usa |
|---|---|---|
| Nombre corto de la clínica (sin espacios) | `` | nombre del contenedor, de la base interna y del subdominio |
| Subdominio de su n8n | `` | `N8N_HOST`, `WEBHOOK_URL`, webhook de Chatwoot, monitor |
| Proyecto Supabase (ref) | `` | credencial Postgres, MCP |
| Base de Redis (número) | `` | credencial Redis; nunca repetido entre clínicas |
| Cuenta de Chatwoot (id) | `` | bandeja, Agent Bot, tokens |
| Proyecto de OpenAI | `` | clave y tope de gasto de la clínica |
| Zona horaria | `` | `GENERIC_TIMEZONE`, `TZ` |
| Idioma | `` | prompts (interruptor ES/PT) |
| Dónde están las claves | `` | nombre de la entrada en el gestor de contraseñas (nunca la clave) |
