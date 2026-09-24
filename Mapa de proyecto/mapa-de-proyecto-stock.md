# Mapa de proyecto — Control de stock

Estado del control de insumos del consultorio por WhatsApp.
Actualizado el 23 de septiembre de 2026.

**Etapa actual:** el control de stock está construido y probado, y se les
presentó a los dentistas el 23/09, que lo probaron desde sus celulares. Por
ahora funciona con un **inventario de ejemplo**. Cuando los dentistas pasen
sus datos reales (qué insumos usan, cuánto gasta cada tratamiento y qué día
compran), se cargan y se prende la parte automática. De la reunión salió un
pedido nuevo: poder agregar insumos que no están cargados, como los
implantes.

---

## Ya está funcionando

Probado de punta a punta por WhatsApp.

**Preguntar cuánto queda**
El dentista pregunta por un insumo ("¿cómo estamos de guantes?") o por todo
("¿qué insumos tengo?") y el asistente contesta al momento. Además avisa solo
lo que se está por terminar.

**Escribirle como se habla**
Entiende plurales, sinónimos y nombres a medias ("anestesias", "carpules"). Si
hay dos insumos que podrían ser, pregunta cuál. Si el insumo no existe, no
inventa nada: muestra la lista de lo que hay cargado.

**Avisar un cambio: roturas, compras, uso de más**
"Se me rompieron 4 pares de guantes" o "llegaron 100 barbijos". Antes de tocar
nada, el asistente confirma el cambio. Queda registrado quién lo hizo y por
qué.

**Contar lo que hay (recuento)**
El dentista mira el estante y le dicta lo que ve: "guantes 300, barbijos 180",
o "el adhesivo está a la mitad". Lo toma como el número real y corrige, sin
pedir confirmación.

**Se descuenta solo por tratamiento**
El sistema sabe qué gasta cada tratamiento (una extracción usa anestesia y
aguja, un conducto usa hipoclorito, y todos usan guantes, barbijo, campo y
eyectores). Con un solo mensaje, "vinieron todos, pero en la extracción usé 2
anestesias", se marcan los turnos del día y se descuenta todo. Si alguien
faltó, de su turno no se descuenta nada.

**Planilla de stock**
Una planilla que los dentistas abren desde el celular, solo para ver. Se
actualiza sola con cada cambio. Cada insumo tiene un color según si hay que
comprarlo:
- Rojo, "Comprar ya": no llega al próximo día de compra.
- Naranja, "Sumar a la próxima compra": llega a la compra, pero no alcanza
  hasta la siguiente.
- Gris, "Sin datos": insumos que no se cuentan, solo se sabe si hay o no.
- Sin color: por ahora no hay que hacer nada.

**Historial de movimientos**
Una pestaña por mes en la misma planilla, ordenada por día. Muestra cada
cambio con la hora, quién lo hizo, qué pasó y el motivo. Sirve para ver quién
cargó qué cuando una cuenta no da.

---

## Listo, se prende con los datos reales

Construido y probado, pero apagado a propósito para que no les escriba a los
dentistas con números de ejemplo.

**Pregunta después de cada turno**
A los 15 minutos de terminar un turno que nadie marcó, el asistente pregunta:
"¿Todo en orden con el turno de las 9:00 (Juan, limpieza)?". Se contesta con
"sí", "faltó" o "usé 2 anestesias de más". Si no contestan, la pregunta
siguiente junta todos los turnos pendientes en un solo mensaje.

**Repaso de las 20:00**
Al final del día manda, en un solo mensaje, lo que quedó sin marcar. Si todo
se contestó durante el día, no manda nada.

**Descuento aunque nadie conteste**
Si al día siguiente un turno sigue sin marcar, se descuenta igual según su
tratamiento, y queda anotado que nadie lo confirmó.

**Pedido de recuento**
Una vez por mes, el asistente les pide que cuenten lo que hay, para corregir
las diferencias que se van acumulando.

**Lista de compra automática**
Antes del día de compra, el sistema calcula qué comprar y cuánto. Tiene en
cuenta los turnos que ya están agendados y alcanza hasta la compra
siguiente, con unos días de margen. Separa la lista por proveedor.

---

## Falta por hacer

**Bloqueante: el inventario real**
Hace falta que los dentistas pasen la lista de insumos que usan, cuánto gasta
cada tratamiento, qué día compran y a qué hora cierran el día. Con eso se
reemplaza el inventario de ejemplo y se prende todo lo de la sección
anterior.

**Diseñado, falta construirlo: agregar insumos nuevos**
Pedido de los dentistas en la reunión. Hoy el asistente no puede dar de alta
un insumo que no está cargado. El plan: si el dentista escribe "compré 3
implantes" y no están cargados, el asistente ofrece agregarlos y pregunta
cómo se cuentan, cuántos hay y, si quiere, un **mínimo a tener** (por
ejemplo, tener siempre 2 implantes). Si quedan menos que ese mínimo, se pinta
en rojo y entra a la lista de compra. Está pensado para lo que se usa de vez
en cuando, que no tiene un gasto fijo.

**Falta diseñarlo: mandar la lista de compra y confirmar la compra**
La lista ya se arma, pero todavía no se le manda a nadie. Falta que llegue
por WhatsApp y que el dentista confirme con "compré todo", o avise lo que no
consiguió, para que se sume al stock.

**Definido: días de compra y de recuento en el calendario**
Que el día de compra y el próximo recuento aparezcan en el calendario del
consultorio, como recordatorio. Se activa junto con los datos reales.

**Definido: aviso urgente de insumos críticos**
Si un insumo indispensable, como la anestesia, se está por terminar un día
que no es de compra, avisar igual en el momento, sin esperar a la lista.

---

## Se podría sumar

Ideas a futuro, todavía sin decidir.

- **Dar de baja un insumo** que ya no se usa, o **cambiar el mínimo** de uno
  existente, por WhatsApp. Hoy se hace a mano.
- **Estadísticas de consumo** en el panel web que se está pensando para la
  clínica: cuánto se gasta por mes, por tratamiento y por dentista.
- **Vencimientos**: avisar de los insumos que están por vencer.

---

*Detalle técnico de cada punto: `today's plan/control-de-stock.md`.*
