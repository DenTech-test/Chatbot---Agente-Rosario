# Plan de migración: Claude Code local → Claude Code on the Web

**Objetivo:** dejar de depender de tener la notebook físicamente encima para trabajar en IAbyIA. Usar sesiones cloud de Anthropic (`claude.ai/code`) en vez de armar y mantener un VPS propio para esto.

**Por qué esta opción y no un servidor propio:** el servidor actual (Hostinger KVM 1, 1 vCPU / 4 GB RAM) está dedicado a las pruebas y demos de la clínica dental para clientes reales, y ya mostró que anda justo de recursos (se trabó al intentar meter Supabase local). No conviene mezclar ahí un entorno de desarrollo personal, y comprar otro VPS solo para esto es un gasto mensual que no está justificado todavía. Claude Code on the web resuelve el problema sin sumar infraestructura propia: el cómputo lo pone Anthropic.

---

## 1. Punto de partida (contexto actual)

- Desarrollo local: VS Code + extensión de Claude Code en la notebook de Dueño.
- MCP server de n8n (`n8n-mcp`, de czlonkowski) conectado localmente vía stdio con `N8N_API_URL` y `N8N_API_KEY` como variables de entorno.
- Archivos de contexto del proyecto en el repo: `CLAUDE.md` (con puntero `@AGENTS.md`), `AGENTS.md`, `REFERENCES.md`.
- Stack de la clínica: n8n + Evolution API + Chatwoot + Redis + Supabase/Postgres, corriendo en el VPS de Hostinger (ese VPS **no** se toca en esta migración — sigue siendo solo para producción/demos).

## 2. A dónde vamos

- Sesiones de Claude Code corriendo en infraestructura administrada por Anthropic (`claude.ai/code`), conectadas al repo de GitHub del proyecto.
- Un "Cloud environment" configurado una sola vez (variables de entorno, acceso de red, script de setup) que se reutiliza en cada sesión nueva — así no hay que reconfigurar nada cada vez que se abre una sesión.
- Acceso desde cualquier dispositivo con navegador: notebook, compu de la biblioteca, celular (app de Claude).

## 3. Checklist paso a paso

### Paso 1 — Repo en GitHub al día ✅ (2026-08-25)
- [x] Hoy no existe ni siquiera repo local (`.git/` no está creado en la carpeta del proyecto). Correr `git init` primero.
- [x] Crear `.gitignore` básico (aunque hoy no hay ningún `.env` en la raíz, sirve de red de seguridad para cuando se agregue uno).
- [x] Verificar `.gitignore`: que ningún archivo con secrets (`.env`, credenciales, tokens) esté trackeado.
- [x] Confirmar que `CLAUDE.md`, `AGENTS.md` y `REFERENCES.md` están commiteados — las sesiones cloud los leen desde el repo, no desde la máquina local.
- [x] Crear el repo en GitHub — **privado**, porque el proyecto tiene datos de un cliente real (clínica dental). Repo: `github.com/DenTech-test/Chatbot---Agente-Rosario`, confirmado privado (404 al consultar la API sin autenticación).
- [x] Push de todo lo pendiente antes de seguir. Commit inicial `570c9da`, hash idéntico en local y remoto.

### Paso 2 — Auditar secrets ✅ (2026-08-25)
- [x] Variables de entorno reales usadas hoy (confirmadas en `~/.claude.json`, scoped a este proyecto — no están en ningún archivo del repo):
  - `N8N_API_URL` y `N8N_API_KEY` (MCP `n8n-mcp`, apunta a `<N8N_HOST>`).
  - `SUPABASE_ACCESS_TOKEN` (MCP `supabase`, proyecto `<SUPABASE_PROJECT_REF>`).
- [x] Ninguna va al repo — verificado con grep de contenido (no solo nombres de archivo) antes del commit inicial, ningún valor real filtrado. Van a vivir configuradas directamente en el Cloud environment (paso 4).

### Paso 3 — Conectar GitHub a Claude Code on the web ✅ (2026-08-25)
- [x] Entrar a `claude.ai/code` y conectar la cuenta de GitHub (primera vez pide autorización OAuth). Se hizo vía `/web-setup` → instalación de la GitHub App de Claude, login con `<email-redactado>`.
- [x] Seleccionar el repo del proyecto. Acceso limitado solo a `DenTech-test/Chatbot---Agente-Rosario` (no "All repositories") — queda pendiente, a criterio de Dueño, sumar el repo viejo/archivado más adelante si hace falta (no bloquea nada de esta migración).

### Paso 4 — Crear un Cloud environment dedicado

> Corregido 2026-08-25 tras leer la doc oficial completa (`cloud-environments` y `mcp`) — el plan original tenía dos supuestos incorrectos: el diálogo de environment **no** tiene una sección para definir MCP servers, y los toggles `allow_mcp_servers`/`allow_package_managers` **no existen** en la interfaz actual. Checklist real abajo.

- [x] Crear un entorno nuevo (no usar "Default" a secas): en `claude.ai/code`, ícono de nube en la fila arriba del cuadro de mensaje → **Add cloud environment**. No hay página de settings aparte ni URL directa.
- [x] `.mcp.json` creado en la raíz del repo con los dos servers (`n8n-mcp` y `supabase`), usando `${N8N_API_URL}`, `${N8N_API_KEY}`, `${SUPABASE_ACCESS_TOKEN}` en vez de valores hardcodeados — Claude Code soporta expansión `${VAR}` en `.mcp.json` (`command`, `args`, `env`). Esto reemplaza la idea de "redefinir los MCP en el Cloud environment": no hay dónde hacer eso en el diálogo, se toman automáticamente del `.mcp.json` del repo (scope project) una vez commiteado y pusheado.
- [x] Variables de entorno cargadas en el campo **Environment variables** del diálogo: `N8N_API_URL`, `N8N_API_KEY`, `SUPABASE_ACCESS_TOKEN`, `SUPABASE_PROJECT_REF` (este último desde 2026-09-24, cuando la ref salió del `.mcp.json`; las no-secretas del `n8n-mcp` quedaron hardcodeadas directo en el `.mcp.json`, no hace falta repetirlas acá). Ojo: la doc dice explícitamente que no hay secrets store dedicado y que cualquiera que use el environment puede leer estos valores — como es un environment personal (no compartido a nivel org), el riesgo es equivalente al que ya existe hoy en tu `~/.claude.json` local.
- [x] Acceso de red: **Network access** → **Custom**, con "Also include default list of common package managers" tildado, y en "Allowed domains" — confirmado por Dueño como hecho/aprobado (2026-09-04):
  - `<N8N_HOST>`
  - `<SUPABASE_PROJECT_REF>.supabase.co` (endpoint de datos del proyecto — no es el que usa el MCP, pero no molesta dejarlo)
  - `api.supabase.com` — **el que realmente necesita el MCP de Supabase**: `@supabase/mcp-server-supabase` habla con la Management API en este dominio por default (confirmado leyendo el código fuente del paquete, `chunk-B4JQTSBD.js`), no con `<project-ref>.supabase.co`. Sin esto, `list_tables`/`execute_sql`/etc. no conectan.
  - `mcp.context7.com` — el plugin `context7@claude-plugins-official` es un MCP remoto tipo `http` que apunta directo a este host (confirmado en el `.mcp.json` del plugin instalado). No es un "connector" de los que van por la infraestructura de Anthropic, así que si no está en el allowlist, Context7 no conecta.
  - Primer intento (2026-08-25) solo tenía los primeros dos dominios: n8n conectó bien, pero Supabase y Context7 dieron "no conectado" en el chequeo del Paso 6 — corregido con los dos dominios de arriba.
- [x] ~~Habilitar `allow_mcp_servers` y `allow_package_managers`~~ — no existen esos toggles en la interfaz actual. Nada que hacer acá aparte de lo de arriba.
- [x] Setup script del environment: `npm install -g n8n-mcp` (instalación **global**, no vía `npx` — mismo fix ya aplicado en local porque `npx n8n-mcp` tardaba de más y no exponía las tools de gestión de instancia). Sin esto el comando `n8n-mcp` del `.mcp.json` no va a existir en el sandbox.
- [x] Commiteado y pusheado el `.mcp.json` (commit `e0a3fbc`) — sin esto la sesión cloud no ve los MCP servers (se clona el repo tal cual está en GitHub, no lo que hay en la notebook).

> Nota: esta parte de la interfaz (`Cloud environments`) está en research preview y puede cambiar de nombre o ubicación en el menú. Si algo no coincide exactamente con esta guía, revisar la doc oficial actualizada: `https://code.claude.com/docs/en/cloud-environments`.

### Paso 5 — Habilitar plugins/skills de cuenta ✅ (2026-08-25)
- [x] Las sesiones cloud cargan los plugins/skills habilitados a nivel de cuenta de claude.ai, no los que están instalados solo en la notebook local.
- [x] Este proyecto usa dos plugins concretos, ya habilitados a nivel cuenta: `n8n-mcp-skills` (catálogo de skills de n8n usado en `AGENTS.md` — es solo contenido de referencia, no cambia los permisos del MCP) y `context7@claude-plugins-official` (expone el MCP de Context7 vía HTTP a `mcp.context7.com` — no necesita secrets propios, pero si el plugin no está habilitado la herramienta no existe).

### Paso 6 — Sesión de prueba
- [x] Abrir una sesión desde `claude.ai/code` apuntando al environment creado — hecho (2026-09-04).
- [ ] Verificar que lee `CLAUDE.md`/`AGENTS.md` correctamente (pedirle que resuma el contexto del proyecto es una buena prueba) — **todavía sin confirmar explícitamente**, Dueño no lo probó puntualmente.
- [x] Correr el chequeo que ya define `AGENTS.md` ("Chequeo de MCPs al empezar sesión") — confirmado 2026-09-04, los 3 MCPs responden:
  - `n8n-mcp`: conectado, y probado más a fondo de lo mínimo — `n8n_validate_workflow` corrió bien contra un workflow real.
  - `supabase`: conectado y respondió. Al pedirle editar algo, avisó que podía hacerlo pero no lo hizo por las reglas del proyecto (comportamiento esperado, no bug).
  - `context7`: conectado (sin un chequeo puntual más allá de la conexión).
- [ ] Confirmar que puede instalar paquetes/dependencias sin bloqueos de red — **todavía sin confirmar**.

### Paso 7 — Flujo de trabajo del día a día
- Desde el navegador (cualquier compu, incluida una ajena): `claude.ai/code` → elegir el environment → arrancar tarea.
- Desde el celular: app de Claude, mismo tipo de sesión cloud.
- Desde la terminal (cuando estés en tu propia compu): `claude --cloud "descripción de la tarea"` inicia una sesión cloud sin salir de la terminal.
- Si en algún momento querés traer una sesión cloud a tu compu para seguirla local: `--teleport`.
- Al terminar una tarea, la sesión deja la rama pusheada y lista para armar el PR.

### Paso 8 — Transición, no reemplazo inmediato
- [ ] No desarmar el setup local todavía. Correr ambos en paralelo un tiempo hasta confiar en que el flujo cloud cubre todos los casos de uso reales (sobre todo el acceso al MCP de n8n, que es la parte más particular de tu setup).

### Paso 9 (a futuro, opcional) — Routines
- Cuando el flujo esté estable, evaluar "Routines" para automatizar tareas recurrentes (por ejemplo, revisiones periódicas de código o tareas programadas) usando el mismo Cloud environment.

## 4. Limitaciones a tener presentes

- Cada sesión cloud es un sandbox nuevo, no es literalmente la misma máquina persistente — el estado que importa (código, contexto, config) vive en el repo y en el environment, no en la sesión en sí.
- El acceso de red es limitado por defecto; cualquier servicio externo nuevo que sumes más adelante (otra API, otra base de datos) va a necesitar agregarse explícitamente a los hosts permitidos.
- El historial de sesiones es independiente por superficie (web, CLI, desktop, mobile) — no se ve todo junto en un único lugar.
- Es una feature en research preview: los nombres de menú y algunos detalles de configuración pueden moverse. Si algo de esta guía no coincide con lo que ves en pantalla, la doc oficial manda.

## 5. Referencias

- Claude Code on the web: `https://code.claude.com/docs/en/claude-code-on-the-web`
- Cloud environments: `https://code.claude.com/docs/en/cloud-environments`
