# Recuperar pacientes y consultas perdidas (temas 4 y 20)

> Abierto 22/10, etapa 1 (Planificar), sin nada construido. Sale de
> `ideas-de-reuniones.md`, temas 4 y 20 (cubo 2). Tamaño estimado: L
> (cron nuevo, plantillas de Meta, permiso del paciente, cambios de prompt y
> de base). Decisión de Dueño (22/10): se construye **antes de la salida**,
> como demo de venta.

## Qué resuelve

Dos tipos de paciente que se pierden:

- **Tema 4, ya fue paciente:** canceló y no volvió a sacar turno, no vino, o
  hace mucho que no viene.
- **Tema 20, nunca sacó turno:** escribió, preguntó y no agendó.

El bot les escribe para que vuelvan, con una oferta fija si la clínica quiere.

## Lo que ya hay en el sistema

- `turnos.estado` ya acepta `ausente`. Lo escribe `Registrar cierre de día`
  (`fsXcGxrDrZO6IbQS`) con la lista `ausentes` que da el dentista al cierre
  del día (la función de stock que nombró Dueño: sirve tal cual).
  **Ojo:** si el dentista no contesta, el barrido de las 06:00 pasa todo a
  `atendido`; un ausente sin marcar se pierde. Y los crons del cierre siguen
  en borrador hasta el paso 46 de stock (`tanda-4-crons-stock.md`): mientras
  no se prendan, nadie queda `ausente`.
- La base ya tiene pacientes "reales" (gente de la clínica, todavía sin
  mensajes; memoria `project_turnos_son_de_prueba`).
- Regla de Meta, la misma con integrador (Twilio): hasta 24 h después del
  último mensaje del paciente se le escribe un mensaje normal (tarifa
  "utilidad", ~US$0,012 en Argentina, `integrador-whatsapp.md`). Después,
  solo con una plantilla aprobada; la de marketing sale entre US$0,02 y 0,07
  según la fuente (a confirmar con Twilio). Twilio suma su recargo por
  mensaje, pero no cambia la regla.

## Decisiones de Dueño (22/10)

| # | Tema | Decisión |
|---|---|---|
| 1 | Casos del tema 4 | Los tres: canceló y no volvió, no vino, hace mucho que no viene |
| 2 | Cuándo se escribe | 2 días después de cancelar, 1 día después de faltar, 3 meses después del último turno |
| 4 | "No vino" | Lo marca el dentista, con el cierre de día que ya existe |
| 5 | Casos del tema 20 | Preguntó y no agendó, dejó la reserva por la mitad, dijo "lo pienso". Quien dijo "no, gracias" queda afuera |
| 6 | Ventana barata | Usar las 24 h para el tema 20, con un **horario de no escribir** (ej.: 00 a 06): si el aviso cae ahí, espera a que termine |
| 8 | Dejar de insistir | Solo cuando el paciente pide que no le escriban más |
| 9 | "No escribirle" | El dentista puede marcar a un paciente para que no se le escriba |
| 11 | Textos | Los escribe el sistema (plantillas armadas por nosotros) |
| 12 | Aviso del descuento | El bot le avisa al dentista y le dice al paciente que mencione el descuento al llegar |
| 13 | Oferta | Fija; el bot no negocia |
| 14 | Costo de plantillas | Se cobra aparte a la clínica |
| 15 | Informe de "pacientes recuperados" | Opcional, no es el argumento principal |
| 16 | Permiso | Se le pide permiso al paciente; solo se le escribe a quien dijo que sí |
| 18 | Con qué dentista | Con su dentista si tiene lugar; si no, el sistema ofrece otros horarios con ese o con otro y el paciente elige |
| 19 | Aviso a la clínica | Las dos cosas: en el momento y en el resumen del mes |
| 21 | Cuándo | Antes de la salida |
| 6b | Tema 20: cuándo | Entre 6 y 10 h después del último mensaje del paciente (parámetro, 8 por defecto). Horario de no escribir: 22 a 08. Con esos valores nunca se pasa de las 24 h: el peor caso es 10 h + 10 h de noche = 20 h |
| 7 | Intentos por caso | Canceló: día 2 y día 5. No vino: día 1 y día 3. Hace mucho: 3 meses, 3 meses y 2 semanas, 4 meses (los 3 meses cambian por tratamiento cuando la clínica conteste D10). Preguntó sin agendar: uno solo, dentro de las 24 h. Si no contesta, no se le escribe más |
| 17 | Tope | Arranque gradual (máx. 20 por día las primeras semanas; el resto sale en los días siguientes) + tope por mes en US$ que elige la clínica |
| 20b | Pacientes que ya están en la base | Opción a: solo se les escribe a los que acepten de ahora en adelante |
| 10 | A quién no se le escribe | Renegociación abierta; charla abierta con un dentista en Chatwoot; escribió en las últimas 48 h; marcado "no escribirle" por el dentista (= 9); pidió que no le escriban (= 8); no dio permiso (= 16). Un paciente en dos casos a la vez recibe una sola tanda |
| 10a | Tiene otro turno a futuro | **No se excluye:** se le escribe por el turno perdido y se le ofrece reprogramarlo o sumarlo a su próxima consulta, sin pisar el turno que sigue después (ej.: "Ricardo, cancelaste tu limpieza, ¿la reprogramamos o la sumamos a tu próxima consulta?") |
| 10e | Contestó "ahora no" | La tanda se retoma más adelante (cuándo: pendiente) |
| — | "Canceló" | Solo cuenta si canceló el paciente (propuesta de Claude, a confirmar) |
| — | Pruebas | Interruptor "solo paciente de prueba" (el 35) hasta la salida: ningún paciente de la base recibe nada antes |

## Preguntas abiertas

| # | Pregunta | Quién |
|---|---|---|
| 3 | Cada cuánto vuelve un paciente según el tratamiento (limpieza, controles…) | Dentistas: `cuestionario-clinica.md`, D10 |
| 10a-1 | Si el turno futuro es del **mismo** tratamiento que el perdido, ¿se le escribe? Ej.: canceló la limpieza del martes y ya sacó otra para el viernes. **Recomendación de Claude:** no escribirle (ya se recuperó solo); la oferta de "sumarlo" va solo si el turno que viene es de otro tratamiento | Dueño |
| 10a-2 | "Sumarlo a la próxima consulta", ¿cómo? Ej.: arreglo el 15 de 10 a 11, limpieza de 60 min. **a)** turno nuevo pegado (11 a 12, o 9 a 10 si antes está libre): dos turnos, como hoy (**recomendación de Claude**). **b)** alargar el turno a 10-12 con dos tratamientos: cambia la base (hoy un tratamiento por turno) y el descuento de stock. Si antes y después están ocupados, solo se ofrece reprogramar. Si el turno es con otro dentista, la pegada va con quien tenga lugar en ese horario | Dueño |
| 10e | Cuándo se retoma la tanda después de un "ahora no". **Recomendación de Claude:** el bot pregunta "¿te escribo más adelante?"; si da fecha, esa; si no, 30 días | Dueño |
| 4b | Confirmar que "canceló" cuenta solo si canceló el paciente (si cancela el dentista, el paciente ya está en renegociación) | Dueño |
| 12b | Qué promociones hacer, por tratamiento, y si vencen | Dentistas: `cuestionario-clinica.md`, D11 |

## Próximos pasos

1. ✅ (22/10) 6b, 7, 10, 17 y 20b contestadas. **Faltan 10a-1, 10a-2, 10e
   y 4b** (`## Preguntas abiertas`, con ejemplo y recomendación cada una):
   Dueño las contesta al retomar. D10 y D11 son de los dentistas y no frenan
   el diseño (se arranca con 3 meses y sin promoción).
2. Con eso, diseño completo de la etapa 1 (tablas, cron, plantillas, prompts,
   pruebas) según la skill `ciclo`, revisión de Codex y OK de Dueño.
