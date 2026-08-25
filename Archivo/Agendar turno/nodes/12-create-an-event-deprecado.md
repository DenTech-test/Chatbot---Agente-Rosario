# Nodo 12: Create an event

- **ID en n8n**: `138cbad8-63af-4154-a6c4-e055d1dc47a7`
- **Workflow / archivo**: `Agendar turno.json`
- **Tipo**: Google Calendar (`n8n-nodes-base.googleCalendar`, v1.3)
- **Nombre visible**: Create an event
- **Grupo funcional**: forma parte del flujo Calendario — integración con Google Calendar (fuera de uso)
- **Estado**: Deprecado

- **Descripción**:
  Nodo nativo de Google Calendar para crear eventos, configurado de forma
  equivalente a `Crear turno en Google Calendar` pero usando el nodo nativo
  en vez de HTTP Request.

- **Rol en el sistema**:
  Ninguno actualmente — quedó desconectado del flujo, sin conexiones
  entrantes ni salientes. Ver nota abajo.

- **Credenciales**:
  - `Google Calendar - Clínica rosario` (`googleCalendarOAuth2Api`, id `PlZ11gRe5Yc83HUJ`)

- **Entradas**:
  N/A — no tiene ningún nodo conectado como entrada.

- **Parámetros técnicos**:
  - Calendar: `{{$('Buscar calendario del dentista').item.json.google_calendar_id}}` (modo `id`)
  - Start: `{{$('Insertar turno').item.json.fecha.slice(0,10)}}T{{$('Insertar turno').item.json.hora_inicio}}-03:00`
  - End: `{{$('Insertar turno').item.json.fecha.slice(0,10)}}T{{$('Insertar turno').item.json.hora_fin}}-03:00`
  - Additional Fields → Summary: `{{$('Buscar nombre del paciente').item.json.nombre}} - {{$('Duración del tratamiento').item.json.nombre}}`

- **Expresiones clave**:
  Mismas referencias que `Crear turno en Google Calendar`, apuntando a los
  mismos nodos previos — quedaron intactas aunque el nodo no reciba datos.

- **Comportamiento**:
  N/A — no se ejecuta en ninguna corrida real del workflow.

- **Salidas**:
  N/A

- **Conexiones**:
  - Nodo(s) anterior(es): None (desconectado)
  - Nodo(s) siguiente(s): None (desconectado)

- **Manejo de errores (configuración)**:
  N/A

- **Notas / gotchas**:
  Este es el nodo nativo original que tenía el bug de error 400 documentado
  en memoria del proyecto (`project_debug_google_calendar_400`:
  "nodo nativo Google Calendar v1.3 tiene bug real, reemplazado por HTTP
  Request en Agendar turno"). Se dejó en el canvas sin borrar, probablemente
  como referencia, pero está completamente desconectado del flujo real —
  el nodo activo es `Crear turno en Google Calendar` (HTTP Request, nodo 10).
  No tocar/borrar sin que Dueño lo haga desde n8n.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial — nodo ya deprecado/desconectado al
    momento de documentar.
