# Nodo 16: Sanitizar formato

- **ID en n8n**: `9857062d-fa31-4cfe-8964-989f0b5d3b37`
- **Workflow / archivo**: "Renegociación de turno" (`qaIjHARdOqVI2nIt`).
- **Tipo**: Code (`n8n-nodes-base.code`, v2, JavaScript)
- **Nombre visible**: Sanitizar formato
- **Grupo funcional**: Cola de salida propia (Fase 3, decisión 5 del plan)
- **Estado**: Productivo, probado en producción el 2026-08-11.

- **Descripción**:
  Convierte el markdown que puede devolver el modelo a formato WhatsApp (negrita, viñetas, signos de apertura) y relaja tildes seguras — clon exacto del nodo homónimo de "Cerebro del agente".

- **Rol en el sistema**:
  Este workflow tiene su propia cola de salida completa (decisión 5 del plan) porque, cuando arranca la charla llamado desde "Detectar turnos afectados", no existe ningún "Cerebro del agente" en el medio que pueda hacerse cargo del envío.

- **Credenciales**: N/A.

- **Parámetros técnicos**:
  - Lenguaje: JavaScript, idéntico al de `Archivo/cerebro del agente` (mismo código, no reescrito).
  - Resumen: reemplaza `**negrita**` → `*negrita*`, `- ` al inicio de línea → `• `, saca `¿`/`¡` de apertura, y relaja tildes solo en palabras donde nunca cambia el significado (`qué`→`que`, `cómo`→`como`, `acá`→`aca`).

- **Expresiones clave**: N/A (código JS).

- **Comportamiento**: Determinístico sobre `$input.first().json.output`.

- **Salidas**: `{ output: string }` (texto sanitizado) → `Dividir respuestas`.

- **Conexiones**:
  - Nodo(s) anterior(es): `AI Agent`.
  - Nodo(s) siguiente(s): `Dividir respuestas`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: N/A.

- **Historial de cambios**:
  - 2026-08-11: nodo creado (paso 4 del plan), clon del código de "Cerebro del agente".
