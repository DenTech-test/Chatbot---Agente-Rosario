# Nodo 12: ¿Le llegó la lista a alguien?

- **ID en n8n**: `241db09b-6e5a-485a-81f3-c9a4852bf781`
- **Workflow / archivo**: "Generar lista de compra" (`Ih33GYNAknuIGfEu`).
- **Tipo**: `n8n-nodes-base.if` (v2.3).
- **Nombre visible**: ¿Le llegó la lista a alguien?
- **Grupo funcional**: Generar lista de compra, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-10-28T16:32:54.652Z`.

- **Descripción**: Si enviados es mayor que 0, marca lista_enviada_para; si nadie recibió, avisa y mantiene disponible el reintento.
- **Rol en el sistema**: Es la condición que separa "entregada" de "reintentar" (🟠 6 de la auditoría del 26/10).
- **Credenciales**: N/A.
- **Entradas**: `Call 'Avisar a dentistas del consultorio'` (main, salida 0 → entrada 0)

## Parámetros técnicos

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "looseTypeValidation": true,
  "conditions": {
    "options": {
      "caseSensitive": true,
      "leftValue": "",
      "typeValidation": "loose",
      "version": 3
    },
    "conditions": [
      {
        "id": "condition-0",
        "leftValue": "={{ $json.enviados }}",
        "rightValue": 0,
        "operator": {
          "type": "number",
          "operation": "gt"
        }
      }
    ],
    "combinator": "and"
  },
  "options": {}
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Si enviados es mayor que 0, marca lista_enviada_para; si nadie recibió, avisa y mantiene disponible el reintento.
- **Salidas**: El ítem entrante sin transformar: true por salida 0, false por salida 1; solo se ejecuta la rama que cumple la condición.

- **Conexiones**:
  - Nodo(s) anterior(es): `Call 'Avisar a dentistas del consultorio'` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - `Marcar lista enviada` (main, salida 0 → entrada 0).
  - `Avisar lista sin entregar por telegram` (main, salida 1 → entrada 0).

- **Manejo de errores (configuración)**: N/A: comportamiento por defecto; un error detiene el workflow.
- **Notas / gotchas**: Con validación loose, enviados ausente o igual a 0 va a false. Basta una entrega para marcar, aunque otros dentistas no hayan recibido. Si el sub-workflow anterior devuelve cero ítems, el If no corre (sin alwaysOutputData).

## Historial de cambios

- 2026-10-28: `Archivo/Stock/planes/2026-11-10-lista-marca-tarde.md` (🟠 6 / 🟡 16 de la auditoría del 26/10): Agrega enviados > 0 como condición previa a la marca de lista enviada.

- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
