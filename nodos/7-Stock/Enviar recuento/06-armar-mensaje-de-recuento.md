# Nodo 06: Armar mensaje de recuento

- **ID en n8n**: `fe42cfa9-db46-4529-a650-eab94f1a2509`
- **Workflow / archivo**: "Enviar recuento" (`edqoK2zhxq12Gl84`).
- **Tipo**: `n8n-nodes-base.code` (v2).
- **Nombre visible**: Armar mensaje de recuento
- **Grupo funcional**: Enviar recuento, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-11-01T01:39:09.003Z`.

- **Descripción**: Forma el mensaje a partir de numeros y estados ya agrupados. Lee el nombre de Loop Over Items1 con first(); produce mensajeRecuento.
- **Rol en el sistema**: Es el texto que ve el dentista. La lista completa va en un solo mensaje, sin tandas (decisión 21). Las respuestas las procesa el agente Stock con `Registrar recuento`.
- **Credenciales**: N/A.
- **Entradas**: `¿Tiene conversación?` (main, salida 0 → entrada 0)

## Parámetros técnicos

`jsCode` literal:

```js
const nombreDentista = $('Loop Over Items1').first().json.dentista_nombre;
const { numeros, estados } = $json;
let msg = `Hola ${nombreDentista}, toca recuento de stock.`;
if (numeros.length) msg += ` Contame cuánto tenés de cada uno:\n\n${numeros.join('\n')}`;
if (estados.length) msg += `\n\n${numeros.length ? 'Y para estos' : 'Para estos'}, decime si están lleno, a la mitad, casi vacío o vacío:\n\n${estados.join('\n')}`;
return [{ json: { mensajeRecuento: msg } }];
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Forma el mensaje a partir de numeros y estados ya agrupados. Lee el nombre de Loop Over Items1 con first(); produce mensajeRecuento.
- **Salidas**: `{mensajeRecuento: string}`.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Tiene conversación?` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - `Enviar recuento al dentista1` (main, salida 0 → entrada 0).

- **Manejo de errores (configuración)**: N/A: comportamiento por defecto; un error detiene el workflow.
- **Notas / gotchas**: Solo corre con `total` mayor que 0: la guarda de insumos vacíos está antes, en `¿Hay insumos?`. El bug del tema 21 (leía `$('Loop Over Items')` sin el "1") quedó resuelto.

## Historial de cambios

- 2026-09-22 (`today's plan/control-de-stock.md`, paso 36): workflow creado; se armó copiando `Enviar cierre de día` y se corrigieron 4 bugs de la copia.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-26T19:18:33.152Z).
  - 2026-09-28: corrección post-auditoría (L11b): el código real usa `$('Loop Over Items')` sin el "1" (la nota lo transcribía con el "1"); corregidos "Entradas", "Parámetros técnicos", "Expresiones clave" y "Notas / gotchas" (bug real, tema 21).
- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
