# Inventario completo y dashboard de stock — pendiente

Este archivo es solo referencia. No forma parte del plan activo.

Las dos cosas quedaron explícitamente fuera del alcance de
`today's plan/control-de-stock.md` (sección "Alcance"), decididas con Dueño el
2026-09-12. Ninguna de las dos está descartada: las dos están diferidas a
propósito, con un criterio concreto para retomarlas.

## 1. Resto del inventario (instrumental y equipamiento)

**Qué queda afuera hoy**: fresas, instrumental rotatorio, repuestos,
equipamiento — todo lo que no sea consumible de rotación rápida.

**Por qué se difirió**: el escalón 1 del plan de stock depende de que los
dentistas carguen el inventario inicial a mano, y esa carga es el cuello de
botella real de la feature. Con solo consumibles son unos 15-30 ítems; sumando
instrumental se va a 100 o más, la mayoría de los cuales casi no rota y por lo
tanto aporta poco al objetivo principal (saber cuándo conviene salir a
comprar). Arrancar por lo que rota valida el modelo con la menor carga posible.

**Qué haría falta para retomarlo**: casi nada de desarrollo. El modelo de datos
de `control-de-stock.md` ya lo soporta tal como está — un ítem de instrumental
es un `insumo` más, con `consumo_por_compra = 1` y `dias_alerta` alto. Lo que
cambia es de dominio, no de esquema:

- Muchos ítems de instrumental no se "consumen" por turno sino que se
  reemplazan por desgaste. Las recetas de `recetas_consumo` no aplican bien;
  probablemente convenga llevarlos solo con movimientos de tipo `ajuste` y
  `recuento`, sin descuento automático.
- Para los que sí se desgastan por uso (fresas), habría que decidir si se
  modela por cantidad de usos en vez de por unidades, que es un concepto nuevo.
- La proyección contra la agenda pierde sentido para ítems que duran meses: el
  aviso tendría que apoyarse solo en el histórico o directamente en un mínimo
  fijo.

**Cuándo retomarlo**: cuando los tres escalones de `control-de-stock.md` estén
cerrados y la clínica haya sostenido el uso de consumibles durante al menos un
ciclo de recuento completo. Si no sostienen la carga de 30 ítems, sumar 100 más
no va a mejorar nada.

## 2. Dashboard web propio

**Qué queda afuera hoy**: una interfaz web propia donde los dentistas vean
stock, días de cobertura, próxima compra y, eventualmente, agenda y pacientes.
En su lugar, `control-de-stock.md` (decisión 13) usa una planilla espejo de
Google Sheets, de solo lectura, una por consultorio.

**Por qué se difirió**: la planilla espejo cuesta un nodo más en un flujo que
igual hay que escribir, y reproduce un patrón que los dentistas ya entienden
(interactúan por WhatsApp, miran en Google Calendar). El dashboard, en cambio,
es un proyecto aparte con hosting, autenticación, separación multi-clínica y
mantenimiento propios — no es un anexo del plan de stock.

**El criterio para retomarlo es medible**: si en los primeros dos meses nadie
abre la planilla espejo, el dashboard no resuelve ningún problema real y se
ahorró construirlo entero. Si la abren seguido, ya se sabe que la vista se usa
y —más importante— ya se sabe **qué columnas miran**, que es la mitad del
trabajo de diseñar la interfaz.

**Qué haría falta para retomarlo**:

- Definir si es solo lectura (como la planilla) o si también permite escribir.
  Si permite escribir hay que resolver el conflicto de dos fuentes sobre el
  mismo dato y cómo se registra cada cambio como movimiento, que es la razón
  por la que la planilla quedó de solo lectura.
- Autenticación por dentista y separación estricta por `consultorio_id`. Se
  conecta con lo que ya está anotado en `google-oauth-produccion.md` sobre
  credenciales por clínica: los dos son el mismo problema de multi-tenant.
- Decidir el alcance: si el dashboard va a mostrar solo stock o también agenda
  y pacientes. Si es lo segundo, deja de ser una mejora de la feature de stock
  y pasa a ser el frente de producto del SaaS, con su propio plan.

**Nota de venta**: para vender el sistema a varias clínicas, el dashboard
probablemente termine siendo lo que lo diferencia de un bot de WhatsApp suelto.
Diferirlo es una decisión de secuencia, no de producto.
