# Nodo 04: Loop Over Items

- **ID en n8n**: `2bf1d759-556a-49b6-b2e0-72f8c12fcf1b`
- **Workflow / archivo**: Avisar a dentistas del consultorio (`otYrSWpO3WHdnBSQ`).
- **Tipo**: `n8n-nodes-base.splitInBatches` (v3).
- **Nombre visible**: Loop Over Items
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo; versión publicada `578001ee-3de3-479c-882a-54e731159b87`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T16:39:34.986Z`. Productivo; versión publicada `578001ee-3de3-479c-882a-54e731159b87`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

- **Descripción**: Procesa de a un dentista (batchSize 1). Output 0 termina en Resumen; output 1 procesa el destinatario y vuelve al loop.
- **Rol en el sistema**: Procesa de a un dentista (batchSize 1). Output 0 termina en Resumen; output 1 procesa el destinatario y vuelve al loop.
- **Credenciales**: N/A.
- **Entradas**: `¿Hay a quién avisar?` (main, output 0 → entrada 0); `Avisar sin conversación` (main, output 0 → entrada 0); `Guardar en el historial` (main, output 0 → entrada 0); `Avisar falla de envío` (main, output 0 → entrada 0)

## Parámetros técnicos


```json
{
  "batchSize": 1,
  "options": {}
}
```

## Expresiones clave

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Procesa de a un dentista (batchSize 1). Output 0 termina en Resumen; output 1 procesa el destinatario y vuelve al loop.

## Salidas

Conserva la ficha del dentista, de a una por salida 1. Al terminar pasa los resultados acumulados a Resumen por salida 0.

`Resumen` (main, output 0 → entrada 0); `¿Tiene conversación?` (main, output 1 → entrada 0)

N/A; ver código/condiciones y destino de cada salida.

## Conexiones

- **Nodo(s) anterior(es)**: `¿Hay a quién avisar?` (main, output 0 → entrada 0); `Avisar sin conversación` (main, output 0 → entrada 0); `Guardar en el historial` (main, output 0 → entrada 0); `Avisar falla de envío` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `Resumen` (main, output 0 → entrada 0); `¿Tiene conversación?` (main, output 1 → entrada 0)

## Manejo de errores (configuración)

N/A (falla y detiene el workflow con el comportamiento por defecto; sin reintentos explícitos).

- **Error del workflow**: `GauPCQRT2vpzfG9C` (Notificación de error).

## Notas / gotchas

N/A; ver código/condiciones y destino de cada salida.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T16:39:34.986Z`.
