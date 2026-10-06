# Índice del flujo: Ajustar stock

## Visión global

Aplica un ajuste manual (con signo) al stock de un insumo del consultorio del
dentista: valida que el insumo sea del consultorio, inserta un movimiento de
tipo `ajuste`, actualiza `stock_actual`, refresca la planilla y devuelve un
mensaje ya redactado. Lo llama la tool `Call 'Ajustar stock'` del agente
"Stock" (pipeline 2). Termina en `Respuesta ok` o `Respuesta no encontrado`.

## Nodos principales

- `01-when-executed-by-another-workflow.md` → recibe `dentista_id`,
  `insumo_id`, `delta`, `nota`.
- `02-buscar-insumo.md` → busca el insumo por id, del consultorio y activo.
- `03-evaluar-coincidencias.md` → arma `ok` o `no_encontrado`.
- `04-if-insumo-resuelto.md` → deja pasar solo `ok`.
- `05-insertar-movimiento-de-ajuste.md` → registra el movimiento.
- `06-actualizar-stock-actual.md` → suma el delta al saldo.
- `07-call-sincronizar-pantalla-de-stock.md` → refresca la planilla.
- `08-respuesta-ok.md` → arma la respuesta.

- `09-respuesta-no-encontrado.md` → Devuelve el mensaje preparado por `Evaluar coincidencias` cuando el insumo no quedó resuelto.

## Conexiones y lógica

### Validación del insumo y respuesta sin coincidencia

- **`When Executed by Another Workflow` → `Buscar insumo`** (Output 0, entrada 0)
  - **Razón**: Busca el insumo activo del consultorio del dentista; `alwaysOutputData` entrega `{}` sin match.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`Buscar insumo` → `Evaluar coincidencias`** (Output 0, entrada 0)
  - **Razón**: Arma `resultado: ok` o `no_encontrado` con mensaje.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`Evaluar coincidencias` → `If: ¿insumo resuelto?`** (Output 0, entrada 0)
  - **Razón**: Evalúa `resultado == 'ok'`.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`If: ¿insumo resuelto?` → `Insertar movimiento de ajuste`** (Output 0, entrada 0)
  - **Razón**: True: inserta un movimiento tipo `ajuste`.
  - **Lógica**: rama true; pasa el ítem al destino indicado.

- **`If: ¿insumo resuelto?` → `Respuesta no encontrado`** (Output 1, entrada 0)
  - **Razón**: False: devuelve `{ resultado: "no_encontrado", mensaje }`, copiando `$json.mensaje`; no escribe nada.
  - **Lógica**: rama false; pasa el ítem al destino indicado.

### Aplicación del ajuste y respuesta

- **`Insertar movimiento de ajuste` → `Actualizar stock_actual`** (Output 0, entrada 0)
  - **Razón**: Suma el delta al saldo; INSERT y UPDATE siguen siendo operaciones separadas.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`Actualizar stock_actual` → `Call 'Sincronizar pantalla de stock'`** (Output 0, entrada 0)
  - **Razón**: Refresca Sheets con `consultorio_id: 1`; `onError: continueRegularOutput`.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

- **`Call 'Sincronizar pantalla de stock'` → `Respuesta ok`** (Output 0, entrada 0)
  - **Razón**: Confirma el ajuste leyendo los nodos de la base, sin depender del contenido de Sheets.
  - **Lógica**: salida regular; pasa el ítem al destino indicado.

## Estado actual del flujo

- **Implementados**: los 9 nodos, activo (id `EDgQdsBlFBtw5kWW`).
- **En desarrollo**: ninguno.
- **Pendientes**: pinData del trigger
  desactualizado (ver notas 01 y 04).

## Llamadas a otros workflows

| Nodo | Workflow llamado (ID) | Para qué |
|---|---|---|
| `Call 'Sincronizar pantalla de stock'` | Sincronizar pantalla de stock (`Cycu3ROINJr965W0`) | Refrescar la planilla de Google Sheets |

## Historial de cambios

- 2026-09-15 (`today's plan/control-de-stock.md`): workflow creado.
- 2026-09-23 (paso 34d): recibe `insumo_id` en vez del nombre.
- 2026-09-28 (L10a): índice nuevo, escrito contra n8n (updatedAt
  2026-09-23T19:10:36.396Z).
- 2026-10-06 (tanda 1): conexiones contrastadas una por una contra la versión
  publicada `e05f410f-417f-40e6-8f8c-a6811badf131` (updatedAt 2026-10-06T22:18:24.161Z);
  nodos nuevos y respuestas para resultados vacíos documentados.
