# Nodo 08: Armar recordatorio

- **ID en n8n**: `da47a3be-f0a8-4d9c-bc13-ef3e9b2f73e7`
- **Workflow / archivo**: Generar lista de compra (`Ih33GYNAknuIGfEu`).
- **Tipo**: `n8n-nodes-base.code` (v2).
- **Nombre visible**: Armar recordatorio
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: **Borrador sin publicar** (`active: false`, `activeVersionId: null`), versión `6fe9413b-d386-4b04-9c49-f9c7b011b4ab`. No se publica porque publicarlo prende el cron; la activación corresponde al paso 46 de `today's plan/control-de-stock.md`.

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T22:10:59.865Z`. **Borrador sin publicar** (`active: false`, `activeVersionId: null`), versión `6fe9413b-d386-4b04-9c49-f9c7b011b4ab`. No se publica porque publicarlo prende el cron; la activación corresponde al paso 46 de `today's plan/control-de-stock.md`.

- **Descripción**: Filtra ítems sin consultorio y pregunta si pudieron hacer la compra; pide compré todo y los cambios. Con cero resultados devuelve [] y evita envíos vacíos.
- **Rol en el sistema**: Filtra ítems sin consultorio y pregunta si pudieron hacer la compra; pide compré todo y los cambios. Con cero resultados devuelve [] y evita envíos vacíos.
- **Credenciales**: N/A.
- **Entradas**: `Listas para recordar` (main, output 0 → entrada 0)

## Parámetros técnicos


```json
{
  "mode": "runOnceForAllItems"
}
```

**`jsCode` literal:**

```javascript
const items = $input.all().filter(i => i.json.consultorio_id);
return items.map(i => ({ json: {
  consultorio_id: i.json.consultorio_id,
  texto: `Pudieron hacer la compra de ${i.json.proveedores}? Si ya compraron, avisame "compré todo" y lo que haya cambiado, así lo sumo al stock.`
} }));
```

## Expresiones clave

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Filtra ítems sin consultorio y pregunta si pudieron hacer la compra; pide compré todo y los cambios. Con cero resultados devuelve [] y evita envíos vacíos.

## Salidas

Por consultorio válido `{consultorio_id, texto}`; con cero consultorios válidos, `[]`.

`Call 'Avisar a dentistas del consultorio'1` (main, output 0 → entrada 0)

N/A; ver código/condiciones y destino de cada salida.

## Conexiones

- **Nodo(s) anterior(es)**: `Listas para recordar` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `Call 'Avisar a dentistas del consultorio'1` (main, output 0 → entrada 0)

## Manejo de errores (configuración)

N/A (falla y detiene el workflow con el comportamiento por defecto; sin reintentos explícitos).

- **Error del workflow**: Sin `settings.errorWorkflow`.

## Notas / gotchas

N/A; ver código/condiciones y destino de cada salida.

El cambio está **en borrador sin publicar**. No confundir estado de documentación completo con cron activado. Falta configurar `errorWorkflow` antes del paso 46. `lista_enviada_para` y `recordada_at` se marcan antes del envío: un fallo de envío no libera esas reservas automáticamente.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T22:10:59.865Z`.
