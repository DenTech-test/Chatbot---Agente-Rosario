# Nodo 05: ¿Tiene pendientes?

- **ID en n8n**: `848fa31d-7fa7-43fc-a9a1-5fdb5d528e40`
- **Workflow / archivo**: "Preguntar por turno terminado" (`anwvewnEPNwMX41E`).
- **Tipo**: `n8n-nodes-base.if` (v2.3).
- **Nombre visible**: ¿Tiene pendientes?
- **Grupo funcional**: Preguntar por turno terminado, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-11-01T01:38:32.255Z`.

- **Descripción**: Requiere cantidad mayor que 0. En Preguntar por turno terminado también rechaza esperando_cierre true desde las 20:00; antes de esa hora no bloquea por el cierre de anoche.
- **Rol en el sistema**: Si no hay pendientes no hay nada que preguntar. Desde las 20:00 tampoco pregunta si el dentista ya tiene un cierre esperando respuesta, para no superponerse con él.
- **Credenciales**: N/A.
- **Entradas**: `Call 'Consultar turnos pendientes de cierre'` (main, salida 0 → entrada 0)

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
        "id": "628328a4-a52d-4494-b7ec-aa9ca6d82a37",
        "leftValue": "={{ $json.cantidad }}",
        "rightValue": 0,
        "operator": {
          "type": "number",
          "operation": "gt"
        }
      },
      {
        "id": "tanda3-sin-cierre-nocturno",
        "leftValue": "={{ $json.esperando_cierre === true && $now.hour >= 20 }}",
        "rightValue": "",
        "operator": {
          "type": "boolean",
          "operation": "false",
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
- **Comportamiento**: Requiere cantidad mayor que 0. En Preguntar por turno terminado también rechaza esperando_cierre true desde las 20:00; antes de esa hora no bloquea por el cierre de anoche.
- **Salidas**: El ítem entrante sin transformar: true por salida 0, false por salida 1; solo se ejecuta la rama que cumple la condición.

- **Conexiones**:
  - Nodo(s) anterior(es): `Call 'Consultar turnos pendientes de cierre'` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - `¿Tiene conversación?` (main, salida 0 → entrada 0).
  - `Loop Over Items` (main, salida 1 → entrada 0).

- **Manejo de errores (configuración)**: N/A: comportamiento por defecto; un error detiene el workflow.
- **Notas / gotchas**: A diferencia de `Enviar cierre de día`, que solo mira `cantidad`, este nodo suma la condición de `esperando_cierre`.

## Historial de cambios

- 2026-09-23 (`today's plan/control-de-stock.md`, paso 34c, decisión 32): workflow creado como duplicado de `Enviar cierre de día`.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-23T15:12:59.142Z).
- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
