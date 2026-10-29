# Recordatorios al paciente configurables — plan escrito

> **12/10: el plan está en `Archivo/Recordatorios/planes/2026-10-16.md`**
> (tamaño L). **Estado (29/10):** el plan se cerró el 16/10 y quedó
> construido y apagado hasta la salida (publicarlo prende los recordatorios;
> `reunion-y-salida.md`, `## Para la reunión y lo que se promete para la
> salida`). Lo de abajo es la nota original; las decisiones vigentes están en
> el plan.

## Qué se decidió (Dueño, 2026-10-12)

- A la clínica se le pregunta **cuántos avisos quiere antes de cada turno y
  cuánto tiempo antes** (pregunta D1 de `today's plan/cuestionario-clinica.md`).
  Ejemplos: "uno el día anterior a las 10 y otro 2 horas antes", o "ninguno".
- **Los flujos tienen que estar construidos y probados antes de preguntar.**
  Con la respuesta solo se cambian dos parámetros: la cantidad de avisos (0 a
  3) y el momento de cada uno (horas antes, o el día anterior a una hora fija).
  Nada se construye después de recibir la respuesta.

## Lo que hay hoy

- En n8n existe `Recordatorios de Turnos (Polling 24h y 2h)`, **inactivo** y
  fuera de alcance de la documentación (`project status/node-list-sistema.md`,
  "Fuera de alcance"). Es de antes de la reestructuración: no se sabe si sirve
  de base. Leerlo antes de diseñar.
- `turnos` tiene columnas para los recordatorios de 24 h y 2 h (hay que
  revisar cuáles y si sirven para N avisos).

## A tener en cuenta al diseñar

- Desde el 1/10 Meta cobra cada aviso desde el primero, y lo pagamos nosotros
  (abono fijo). `today's plan/integrador-whatsapp.md` cuenta 2 recordatorios
  por turno en el costo, y pide que no se manden dos veces.
- Van fuera de la ventana de 24 h, así que salen como **plantilla de Meta**
  (`pase-a-produccion.md`, decisión 2).
- Zona horaria: n8n y Supabase están en zonas distintas, así que toda consulta
  lleva `AT TIME ZONE`.
- El aviso tiene que respetar turnos cancelados o reprogramados entre que se
  programa y que sale.
- Multi-clínica: los parámetros tienen que ser por clínica (un n8n por clínica,
  así que pueden ir en la base o en la ficha de la instancia).
