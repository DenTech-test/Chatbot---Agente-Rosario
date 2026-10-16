# Nodo 01: Schedule Trigger

- **ID en n8n**: `7b93761e-5611-490e-b3ec-a77318b91174`
- **Workflow / archivo**: Generar lista de compra (`Ih33GYNAknuIGfEu`).
- **Tipo**: `n8n-nodes-base.scheduleTrigger` (v1.4).
- **Nombre visible**: Schedule Trigger
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: **Borrador sin publicar** (`active: false`, `activeVersionId: null`), versión `6fe9413b-d386-4b04-9c49-f9c7b011b4ab`. No se publica porque publicarlo prende el cron; la activación corresponde al paso 46 de `today's plan/control-de-stock.md`.

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T22:10:59.865Z`. **Borrador sin publicar** (`active: false`, `activeVersionId: null`), versión `6fe9413b-d386-4b04-9c49-f9c7b011b4ab`. No se publica porque publicarlo prende el cron; la activación corresponde al paso 46 de `today's plan/control-de-stock.md`.

- **Descripción**: Programa una pasada diaria a las 09:00 hora Argentina. El borrador sigue sin publicar: no corre automáticamente hasta el paso 46.
- **Rol en el sistema**: Programa una pasada diaria a las 09:00 hora Argentina. El borrador sigue sin publicar: no corre automáticamente hasta el paso 46.
- **Credenciales**: N/A.
- **Entradas**: None (entrada del workflow).

## Parámetros técnicos


```json
{
  "rule": {
    "interval": [
      {
        "triggerAtHour": 9
      }
    ]
  }
}
```

## Expresiones clave

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Programa una pasada diaria a las 09:00 hora Argentina. El borrador sigue sin publicar: no corre automáticamente hasta el paso 46.

## Salidas

Ítem temporal del trigger de agenda; no consume inputs de otro workflow.

`Avanzar fechas de compra` (main, output 0 → entrada 0); `Listas para recordar` (main, output 0 → entrada 0); `Call 'Avisar críticos'` (main, output 0 → entrada 0)

N/A; ver código/condiciones y destino de cada salida.

## Conexiones

- **Nodo(s) anterior(es)**: None (entrada del workflow).
- **Nodo(s) siguiente(s)**: `Avanzar fechas de compra` (main, output 0 → entrada 0); `Listas para recordar` (main, output 0 → entrada 0); `Call 'Avisar críticos'` (main, output 0 → entrada 0)

## Manejo de errores (configuración)

N/A (falla y detiene el workflow con el comportamiento por defecto; sin reintentos explícitos).

- **Error del workflow**: Sin `settings.errorWorkflow`.

## Notas / gotchas

N/A; ver código/condiciones y destino de cada salida.

El cambio está **en borrador sin publicar**. No confundir estado de documentación completo con cron activado. Falta configurar `errorWorkflow` antes del paso 46. `lista_enviada_para` y `recordada_at` se marcan antes del envío: un fallo de envío no libera esas reservas automáticamente.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T22:10:59.865Z`.
