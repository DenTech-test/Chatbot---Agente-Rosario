# Nodo 05: ¿Tiene conversación?

- **ID en n8n**: `233cecfd-f25b-4a32-a4ef-b02f7675b7c7`
- **Workflow / archivo**: "Enviar recuento" (`edqoK2zhxq12Gl84`).
- **Tipo**: `n8n-nodes-base.if` (v2.3).
- **Nombre visible**: ¿Tiene conversación?
- **Grupo funcional**: Enviar recuento, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-11-01T01:39:09.003Z`.

- **Descripción**: Verifica que conversation_id del dentista actual no esté vacío; true arma el mensaje y false avisa por Telegram. En el recuento recibe un solo ítem agrupado por dentista.
- **Rol en el sistema**: Sin `conversation_id` no hay adónde mandar el mensaje. La rama false avisa por Telegram en vez de fallar en silencio.
- **Credenciales**: N/A.
- **Entradas**: `¿Hay insumos?` (main, salida 0 → entrada 0)

## Parámetros técnicos

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "conditions": {
    "options": {
      "caseSensitive": true,
      "leftValue": "",
      "typeValidation": "strict",
      "version": 3
    },
    "conditions": [
      {
        "id": "42b9e58b-0f98-4135-ad0e-0cd3b641938f",
        "leftValue": "={{ $('Loop Over Items1').item.json.conversation_id }}",
        "rightValue": "",
        "operator": {
          "type": "string",
          "operation": "notEmpty",
          "singleValue": true
        }
      }
    ],
    "combinator": "and"
  },
  "options": {}
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Verifica que conversation_id del dentista actual no esté vacío; true arma el mensaje y false avisa por Telegram. En el recuento recibe un solo ítem agrupado por dentista.
- **Salidas**: El ítem entrante sin transformar: true por salida 0, false por salida 1; solo se ejecuta la rama que cumple la condición.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Hay insumos?` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - `Armar mensaje de recuento` (main, salida 0 → entrada 0).
  - `Avisar gap por telegram` (main, salida 1 → entrada 0).

- **Manejo de errores (configuración)**: N/A: comportamiento por defecto; un error detiene el workflow.
- **Notas / gotchas**: Es el punto donde se detecta el hueco "dentista sin conversación": pasa si el dentista nunca le escribió al bot (no hay fila en `mensajes_historial` con su teléfono). Ya no corre por insumo: `Agrupar insumos` le entrega un solo ítem, así que llega un solo aviso por dentista.

## Historial de cambios

- 2026-09-22 (`today's plan/control-de-stock.md`, paso 36): workflow creado; se armó copiando `Enviar cierre de día` y se corrigieron 4 bugs de la copia.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-26T19:18:33.152Z).
- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
