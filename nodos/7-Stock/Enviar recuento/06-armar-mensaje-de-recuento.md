# Nodo 06: Armar mensaje de recuento

- **ID en n8n**: `fe42cfa9-db46-4529-a650-eab94f1a2509`
- **Workflow / archivo**: "Enviar recuento" (`edqoK2zhxq12Gl84`).
- **Tipo**: Code (`n8n-nodes-base.code`, v2, JavaScript)
- **Nombre visible**: Armar mensaje de recuento
- **Grupo funcional**: Cron del recuento de stock (07:00): pide al dentista que cuente los insumos cuando el recuento está vencido
- **Estado**: Productivo (workflow apagado a propósito hasta el paso 46 de `today's plan/control-de-stock.md`)

- **Descripción**:
  Arma el mensaje de recuento con la lista completa de insumos, en dos partes: los que se cuentan con número y los que se contestan con un estado.

- **Rol en el sistema**:
  Es el texto que ve el dentista. La lista completa va en un solo mensaje, sin tandas (decisión 21). Las respuestas las procesa el agente Stock con `Registrar recuento`.

- **Credenciales**: N/A.

- **Entradas**: Todos los ítems de insumos que dejó pasar `¿Tiene conversación?` (`$input.all()`); el nombre del dentista lo intenta leer de `Loop Over Items` (sin el "1"; en este workflow el único Loop se llama `Loop Over Items1`, ver "Notas / gotchas").

- **Parámetros técnicos**:
  - Código completo (menos de 30 líneas):

```js
const nombreDentista = $('Loop Over Items').item.json.dentista_nombre;
const numeros = $input.all().filter(i => i.json.tipo === 'numero').map(i => `- ${i.json.nombre} (${i.json.unidad_consumo})`);
const estados = $input.all().filter(i => i.json.tipo === 'estado').map(i => `- ${i.json.nombre}`);

let msg = `Hola ${nombreDentista}, toca recuento de stock. Contame cuánto tenés de cada uno:\n\n`;
msg += numeros.join('\n');
msg += `\n\nY para estos, decime si están lleno, a la mitad, casi vacío o vacío:\n\n`;
msg += estados.join('\n');

return [{ json: { mensajeRecuento: msg } }];
```

- **Expresiones clave**: `$('Loop Over Items').item.json.dentista_nombre` (⚠️ nombre de nodo inexistente, ver "Notas / gotchas"), `$input.all()`.

- **Comportamiento**: Junta todos los insumos del consultorio en un solo ítem de salida: una línea `- nombre (unidad)` por cada insumo `numero` y una línea `- nombre` por cada insumo `estado`. No tiene guarda para 0 insumos: con la lista vacía el mensaje sale igual con los dos títulos y sin líneas.

- **Salidas**: `{ mensajeRecuento: string }` a `Enviar recuento al dentista1`.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Tiene conversación?` (Output 0).
  - Nodo(s) siguiente(s): `Enviar recuento al dentista1` (Output 0).

- **Manejo de errores (configuración)**: Sin `onError`, sin `retryOnFail`, sin `alwaysOutputData`.

- **Notas / gotchas**:
  - **Diferencia con los otros dos crons**: este Code no lee un `cantidad` y no tiene guarda para 0 ítems; con 0 insumos activos el `{}` de `Insumos a recortar` produce un mensaje vacío (ver "A confirmar").
  - **Bug real: referencia a un nodo que no existe**: el código lee `$('Loop Over Items')` (sin el "1") y el único Loop de este workflow se llama `Loop Over Items1`. Al correr, el Code falla ("referenced node doesn't exist") y ningún dentista recibe el recuento. Fix sugerido: cambiar el código a `$('Loop Over Items1')` o renombrar el Loop a `Loop Over Items`. Confirmado contra n8n el 2026-09-28. Ver `today's plan/hallazgos-documentacion.md`, tema 21.
  - **Prueba anterior al cambio**: el paso 36 lo dio por validado end-to-end el 2026-09-22, pero el `updatedAt` actual del workflow es del 2026-09-26, posterior a esa prueba; el bug pudo entrar después. El workflow sigue apagado.

- **Historial de cambios**:
  - 2026-09-22 (`today's plan/control-de-stock.md`, paso 36): workflow creado; se armó copiando `Enviar cierre de día` y se corrigieron 4 bugs de la copia.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-26T19:18:33.152Z).
  - 2026-09-28: corrección post-auditoría (L11b): el código real usa `$('Loop Over Items')` sin el "1" (la nota lo transcribía con el "1"); corregidos "Entradas", "Parámetros técnicos", "Expresiones clave" y "Notas / gotchas" (bug real, tema 21).
