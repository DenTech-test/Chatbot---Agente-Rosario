# Nodo 01: Schedule Trigger

- **ID en n8n**: `c9f5e2eb-fb53-4333-8ac7-b0470a853bb8`
- **Workflow / archivo**: "Limpieza - Resumir y purgar mensajes_historial" (`JdPyPr0gZHzYdD3z`)
- **Tipo**: Schedule Trigger (`n8n-nodes-base.scheduleTrigger`, v1.3)
- **Nombre visible**: Schedule Trigger
- **Grupo funcional**: forma parte de la limpieza periódica de `mensajes_historial`
- **Estado**: Productivo

- **Descripción**:
  Dispara el workflow completo de resumen + purga una vez al día, a las 03:00.

- **Rol en el sistema**:
  Punto de entrada del workflow. Sin él, `mensajes_historial` (log/auditoría
  de cada mensaje desde el inicio del proyecto) seguiría creciendo sin
  límite, como lo hacía antes de este flujo.

- **Credenciales**:
  N/A

- **Entradas**:
  N/A (nodo de inicio, disparado por tiempo)

- **Parámetros técnicos**:
  - Trigger Interval: Días
  - Días entre corridas: 1
  - Hora del disparo (`triggerAtHour`): 3 (03:00, horario de baja actividad)
  - `settings.timezone` del workflow (no del nodo): `America/Argentina/Buenos_Aires`
    — este workflow tiene su propia zona horaria seteada a nivel workflow, a
    diferencia del resto de los workflows documentados hasta el L7 (que no
    tienen `timezone` en `settings` y corren con el default de la instancia
    de n8n, Nueva York — ver `Archivo/Reagendar turno/planes/2026-09-28.md`). Las 03:00 de
    este disparo son 03:00 hora de {{CIUDAD}}, no 03:00 Nueva York.

- **Expresiones clave**:
  N/A

- **Comportamiento**:
  Corre una vez al día sin evaluar ninguna condición — la decisión de qué
  conversaciones archivar queda enteramente en el siguiente nodo
  (`Conversaciones a archivar`). A diferencia de `Limpieza - Purgar memoria
  n8n_chat_histories` (cada 10 minutos, protege sesiones que pueden estar
  activas en cualquier momento), acá alcanza con una corrida diaria porque
  solo procesa conversaciones ya inactivas hace 90+ días.

- **Salidas**:
  - Dispara la ejecución completa del workflow, sin datos relevantes en el
    item de salida.
  - Va a `Conversaciones a archivar`.

- **Conexiones**:
  - Nodo(s) anterior(es): None
  - Nodo(s) siguiente(s): `Conversaciones a archivar`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n)

- **Notas / gotchas**:
  Durante la construcción/prueba (2026-08-05) el intervalo de la query del
  siguiente nodo se bajó temporalmente para poder probar sin esperar 90
  días; confirmado el 2026-08-10 que ya quedó revertido al valor real de
  producción (`INTERVAL '90 days'`).

- **Historial de cambios**:
  - 2026-08-05: Creación del nodo, activo desde entonces.
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-08-07T15:53:11.167Z); corregido en el cierre del lote: se agrega el `timezone` propio del workflow (`America/Argentina/Buenos_Aires`), que no estaba documentado.
