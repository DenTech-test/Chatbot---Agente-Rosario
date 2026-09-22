# Flujos afectados — checkpoints antes de editar

Carpeta creada 2026-09-06 a pedido de Dueño. Antes de que Claude toque
cualquier workflow en n8n, se guarda acá una copia del JSON completo de ese
workflow **tal como estaba antes del cambio**, en una subcarpeta
`checkpoint-AAAA-MM-DD/`. Es una red de seguridad para poder volver atrás.

> Nombre de la carpeta: entendí "flujos afectados" (por voz llegó como
> "nuevos afectados"). Si querías otro nombre, se renombra.

## Estado

- `checkpoint-2026-09-06/` — **manifiesto de referencia** (IDs, versión
  actual de cada workflow y nodos que cada plan tocaría). Todavía **no** hay
  export JSON completo: ver `manifiesto.md`. Los exports se toman recién en
  la sesión donde se vayan a aplicar los cambios, que es el momento correcto
  para un checkpoint pre-edición (el JSON de ahora podría quedar viejo si
  algo cambia en el medio).

## Rollback

n8n guarda historial de versiones server-side por cada workflow. Con el
`versionId` anotado en el manifiesto, se puede volver a esa versión desde la
UI de n8n (Workflow → History) aunque no exista el export en esta carpeta.
