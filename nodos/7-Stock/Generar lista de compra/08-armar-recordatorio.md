# Nodo 08: Armar recordatorio

- **ID en n8n**: `da47a3be-f0a8-4d9c-bc13-ef3e9b2f73e7`
- **Workflow / archivo**: "Generar lista de compra" (`Ih33GYNAknuIGfEu`).
- **Tipo**: `n8n-nodes-base.code` (v2).
- **Nombre visible**: Armar recordatorio
- **Grupo funcional**: Generar lista de compra, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-10-28T16:32:54.652Z`.

- **Descripción**: Filtra ítems sin consultorio, conserva lista_ids y arma el texto del recordatorio.
- **Rol en el sistema**: Es el texto del recordatorio; conserva `lista_ids` para marcar después exactamente esas listas.
- **Credenciales**: N/A.
- **Entradas**: `Listas para recordar` (main, salida 0 → entrada 0)

## Parámetros técnicos

`jsCode` literal:

```js
const items = $input.all().filter(i => i.json.consultorio_id);
return items.map(i => ({ json: {
  consultorio_id: i.json.consultorio_id,
  lista_ids: i.json.lista_ids,
  texto: `Pudieron hacer la compra de ${i.json.proveedores}? Si ya compraron, avisame "compré todo" y lo que haya cambiado, así lo sumo al stock.`
} }));
```

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "mode": "runOnceForAllItems"
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Filtra ítems sin consultorio, conserva lista_ids y arma el texto del recordatorio.
- **Salidas**: `{consultorio_id: number, lista_ids: string, texto: string}`; descarta entradas sin consultorio.

- **Conexiones**:
  - Nodo(s) anterior(es): `Listas para recordar` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - `Call 'Avisar a dentistas del consultorio'1` (main, salida 0 → entrada 0).

- **Manejo de errores (configuración)**: N/A: comportamiento por defecto; un error detiene el workflow.
- **Notas / gotchas**: Descarta el {} que emite Listas para recordar cuando no hay filas. Conserva lista_ids como cadena separada por comas; la marca posterior la recupera por enlace de ítem.

## Historial de cambios

- 2026-10-28: `Archivo/Stock/planes/2026-11-10-lista-marca-tarde.md` (🟠 6 / 🟡 16 de la auditoría del 26/10): Conserva lista_ids en la salida para marcar después de entregar.

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T22:10:59.865Z`.
- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
