# Nodo 13: Limpiar mensajes

- **ID en n8n**: `4d1ea38f-b852-41ae-b50b-efad1c82357e`
- **Workflow / archivo**: "Renegociación de turno" (`qaIjHARdOqVI2nIt`).
- **Tipo**: Code (`n8n-nodes-base.code`, v2, JavaScript)
- **Nombre visible**: Limpiar mensajes
- **Grupo funcional**: Cola de salida propia (Fase 3, decisión 5 del plan)
- **Estado**: Productivo, probado en producción el 2026-08-11.

- **Descripción**:
  Recorta espacios en blanco de cada mensaje dividido y descarta los que queden vacíos — clon del nodo homónimo de "Cerebro del agente".

- **Rol en el sistema**:
  Evita mandar mensajes vacíos o con espacios de más a WhatsApp cuando el split por `\n\n` deja restos.

- **Credenciales**: N/A.

- **Parámetros técnicos**:
  - Lenguaje: JavaScript.
  - Resumen: `$input.all().map(item => ({ json: { ...item.json, mensaje: item.json.mensaje.trim() } })).filter(item => item.json.mensaje !== '')`.

- **Expresiones clave**: N/A.

- **Comportamiento**: Determinístico, puede reducir la cantidad de ítems si alguno queda vacío tras el `trim()`.

- **Salidas**: mismos campos de entrada, con `mensaje` recortado → `Loop Over Items`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Dividir respuestas`.
  - Nodo(s) siguiente(s): `Loop Over Items`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: N/A.

- **Historial de cambios**:
  - 2026-08-11: nodo creado (paso 4 del plan).
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-17T01:14:49.727Z); renumerada de 18 a 13, sin cambios de contenido.
