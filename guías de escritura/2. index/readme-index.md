# Template para archivos index.md

## Qué es esto

El `index.md` de un flujo es el mapa de **conexiones entre nodos**: muestra qué nodo se conecta con cuál, por qué existe esa conexión y qué lógica aplica en el medio. Es el complemento de las notas de `nodos/` (`guías de escritura/1. nodes/readme-nodes-2.md`): esas notas explican cada nodo por separado, el index.md explica cómo se relacionan entre sí y da la visión global del flujo completo.

**Un index.md por flujo.** Si el proyecto tiene varios flujos activos en paralelo (ej. "Recepción de mensajes" y "Cerebro del agente"), cada uno tiene su propio archivo — no se mezclan en un índice único.

## Cómo usarla

- Nombre del archivo: `index-<nombre-del-flujo>.md`, guardado en `index/` (ej. `index-recepcion-de-mensajes.md`, `index-cerebro-del-agente.md`).
- Actualizarlo cada vez que se agrega o modifica un nodo/conexión del flujo — es el paso 6 del flujo de trabajo "construir feature nueva" en `AGENTS.md`.
- Si un campo no aplica, escribir `N/A` en vez de borrarlo — misma convención que la guía de nodos.
- Los nombres de nodo referenciados en este archivo deben coincidir exactamente con el nombre real del archivo en `nodos/` (ej. `01-webhook1.md`), para que las referencias no queden rotas.

---

## PLANTILLA

# Índice del flujo: [Nombre del flujo]

## Visión global

Qué hace este flujo en 2-4 frases: qué resuelve dentro del sistema completo, dónde empieza y dónde termina.

## Nodos principales

Lista de los nodos del flujo, cada uno con referencia a su archivo en `nodos/`. Si el flujo es grande, agrupar por rol funcional.

- `01-webhook1.md` → entrada de mensajes de WhatsApp.
- `02-mensaje-creado.md` → normaliza el payload entrante.
- ...

## Conexiones y lógica

Organizada en **subgrupos por bloque lógico**, en el **mismo orden en que ocurren dentro del flujo** — no alfabético, no agrupado por tipo de nodo. Esto es especialmente importante para nodos "conectores" (nodos que solo enlazan un bloque con el siguiente, sin lógica de negocio propia): cada uno se documenta en su lugar real de la secuencia, no todos juntos en una sección "Conectores" aparte. Si el flujo tiene tres conectores repartidos entre distintos bloques, van a aparecer tres veces bajo el título "Conector", cada uno en su bloque correspondiente — eso es correcto, refleja el orden real del flujo.

### [Nombre del bloque, ej. "Buffer de Redis"]

- **`Nodo origen` → `Nodo destino`**
  - **Razón**: por qué existe esta conexión, qué justifica que estén unidos.
  - **Lógica**: qué pasa en la práctica — condiciones evaluadas, transformación de datos.

Si el nodo origen es un Switch/If con varias ramas, usar tabla (mismo formato que la guía de nodos):

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 | ejemplo: `rol == "cliente"` | `nodo-x` |
| Output 1 | ejemplo: `rol == "dentista"` | `nodo-y` |

### [Nombre del siguiente bloque, en el orden real del flujo]

- **`Nodo origen` → `Nodo destino`**
  - **Razón**: ...
  - **Lógica**: ...

*(repetir tantos bloques como corresponda, siempre en el orden en que ocurren dentro del flujo)*

## Estado actual del flujo

- **Implementados**: lista de nodos/bloques ya productivos.
- **En desarrollo**: lista de nodos/bloques en progreso.
- **Pendientes**: lista de nodos/bloques planeados pero no empezados.

## Historial de cambios

- Fecha — descripción del cambio.

---

## Nota sobre el estado actual del proyecto

Resuelto el 2026-07-24: se reemplazó el `index/index.md` desactualizado (nombres de nodo que ya no coincidían con `nodos/`, sin distinguir de qué flujo era) por `index/index-recepción-de-mensajes.md` e `index/index-cerebro-del-agente.md`, uno por cada flujo activo, siguiendo esta guía. `AGENTS.md` ya refleja que puede haber más de un `index-<flujo>.md` activo a la vez.
