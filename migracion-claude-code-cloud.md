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

### Paso 1 — Repo en GitHub al día
- [ ] Hoy no existe ni siquiera repo local (`.git/` no está creado en la carpeta del proyecto). Correr `git init` primero.
- [ ] Crear `.gitignore` básico (aunque hoy no hay ningún `.env` en la raíz, sirve de red de seguridad para cuando se agregue uno).
- [ ] Verificar `.gitignore`: que ningún archivo con secrets (`.env`, credenciales, tokens) esté trackeado.
- [ ] Confirmar que `CLAUDE.md`, `AGENTS.md` y `REFERENCES.md` están commiteados — las sesiones cloud los leen desde el repo, no desde la máquina local.
- [ ] Crear el repo en GitHub — **privado**, porque el proyecto tiene datos de un cliente real (clínica dental).
- [ ] Push de todo lo pendiente antes de seguir.

### Paso 2 — Auditar secrets
- [ ] Variables de entorno reales usadas hoy (confirmadas en `~/.claude.json`, scoped a este proyecto — no están en ningún archivo del repo):
  - `N8N_API_URL` y `N8N_API_KEY` (MCP `n8n-mcp`, apunta a `<N8N_HOST>`).
  - `SUPABASE_ACCESS_TOKEN` (MCP `supabase`, proyecto `<SUPABASE_PROJECT_REF>`).
- [ ] Ninguna va al repo. Van a vivir configuradas directamente en el Cloud environment (paso 4).

### Paso 3 — Conectar GitHub a Claude Code on the web
- [ ] Entrar a `claude.ai/code` y conectar la cuenta de GitHub (primera vez pide autorización OAuth).
- [ ] Seleccionar el repo del proyecto.

### Paso 4 — Crear un Cloud environment dedicado
- [ ] Crear un entorno nuevo (no usar el "Default" a secas) para tener control fino de red y variables.
- [ ] Los MCP server de este proyecto hoy solo existen en `~/.claude.json` local (scoped a esta carpeta) — no hay `.mcp.json` en el repo. Eso no viaja solo a la nube: hay que **volver a definir ambos MCP servers** en el Cloud environment:
  - `n8n-mcp`: stdio, comando `n8n-mcp`, con env `N8N_API_URL`, `N8N_API_KEY` (más `MCP_MODE`, `LOG_LEVEL`, `DISABLE_CONSOLE_OUTPUT`, `DISABLED_TOOLS`, `DISABLED_TOOL_OPERATIONS` — copiar los mismos valores del config local, es de solo lectura para escritura de workflow a propósito).
  - `supabase`: stdio, `npx -y @supabase/mcp-server-supabase@latest --read-only --project-ref=<SUPABASE_PROJECT_REF>`, con env `SUPABASE_ACCESS_TOKEN`.
- [ ] Acceso de red: por defecto es limitado a dominios permitidos. Sumar a la lista:
  - `<N8N_HOST>` (instancia de n8n).
  - El endpoint de Supabase del proyecto `<SUPABASE_PROJECT_REF>`.
  - `registry.npmjs.org` (el MCP de supabase se instala vía `npx` en cada arranque de sesión).
- [ ] Habilitar explícitamente `allow_mcp_servers` y `allow_package_managers` (necesario para que los MCP y `npx` funcionen dentro del sandbox).
- [ ] Cargar ahí las variables de entorno del paso 2 (`N8N_API_URL`, `N8N_API_KEY`, `SUPABASE_ACCESS_TOKEN`) — quedan asociadas al environment, no al repo.
- [ ] Setup script del environment: correr `npm install -g n8n-mcp` (instalación **global**, no vía `npx` — es el mismo fix ya aplicado en local porque `npx n8n-mcp` tardaba de más y no exponía las tools de gestión de instancia). Sin esto el comando `n8n-mcp` configurado arriba no va a existir en el sandbox.

> Nota: esta parte de la interfaz (`Cloud environments`) está en research preview y puede cambiar de nombre o ubicación en el menú. Si algo no coincide exactamente con esta guía, revisar la doc oficial actualizada: `https://code.claude.com/docs/en/cloud-environments`.

### Paso 5 — Habilitar plugins/skills de cuenta
- [ ] Las sesiones cloud cargan los plugins/skills habilitados a nivel de cuenta de claude.ai, no los que están instalados solo en la notebook local.
- [ ] Este proyecto usa dos plugins concretos que hay que re-habilitar ahí: `n8n-mcp-skills` (catálogo de skills de n8n usado en `AGENTS.md`) y `context7@claude-plugins-official` (expone el MCP de Context7 vía HTTP a `mcp.context7.com` — no necesita secrets propios, pero si el plugin no está habilitado la herramienta no existe).

### Paso 6 — Sesión de prueba
- [ ] Abrir una sesión desde `claude.ai/code` apuntando al environment creado.
- [ ] Verificar que lee `CLAUDE.md`/`AGENTS.md` correctamente (pedirle que resuma el contexto del proyecto es una buena prueba).
- [ ] Correr el chequeo que ya define `AGENTS.md` ("Chequeo de MCPs al empezar sesión"): `n8n-mcp` (health check o `n8n_list_workflows` con límite bajo), `supabase` (`list_tables` o `get_project_url`), `context7` (`resolve-library-id` con una librería conocida) — los 3 tienen que responder.
- [ ] Confirmar que puede instalar paquetes/dependencias sin bloqueos de red.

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
