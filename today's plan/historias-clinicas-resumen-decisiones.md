# Historias clínicas: resumen de las 15 decisiones (para el OK de Dueño)

> Resumen para leer de una vez. La numeración es la misma de `historias-clinicas.md`
> (`## Decisiones (con el porqué)`), donde está el detalle. Este archivo no
> reemplaza al plan: si algo cambia, se cambia allá.
> **Estado:** ✅ Dueño dio el OK a las 15 decisiones y al borrador de esquema el
> 15/11. El plan de E1 está en `historias-clinicas-e1.md`.

## Cómo y cuándo se trabaja

1. **Orden: base → Asesor con datos de prueba → panel mínimo → revisión legal →
   datos reales.** La ley exige la firma de cada entrada de forma distinta según
   el país y eso define las tablas; con datos de prueba no hay riesgo legal.
2. **Ningún paciente real hasta cerrar revisión legal, panel mínimo, contratos y
   respaldos probados.** Por WhatsApp se mandarían datos de salud a OpenAI y la
   firma sería débil.
3. **No se espera a los dentistas.** Se parte de la ley y de la ficha de la
   UNCuyo; lo que ellos aportarían (abreviaturas, campos que usan) se corrige con
   datos de prueba sin cambiar la estructura. Validar con uno cuando se pueda; no
   traba.

## Qué se guarda y cómo

4. **Cada entrada es `borrador_ia` o `firmada`.** Lo que la IA registra por
   WhatsApp queda en borrador hasta que el dentista firma en el panel: un "sí" por
   WhatsApp no identifica a una persona y la ley remite a la firma digital.
5. **Solo se agrega: nada se pisa ni se borra.** Corregir es una entrada nueva
   que apunta a la anterior, y cada entrada guarda una huella que incluye la de la
   anterior para detectar alteraciones. La ley exige integridad e
   inalterabilidad, y la huella es barata hoy y cara después.
6. **El odontograma se calcula de las entradas, no es una tabla que se pisa.**
   Cada hallazgo se registra por pieza y cara; el "inicial" es lo primero y el
   "actual" lo último vigente. Así no contradice el "solo agregar" y coincide con
   la ficha universitaria.
7. **Las piezas incluyen dientes de leche (51-85).** Son 52 piezas, no 32; la
   clínica atiende niños.
12. **El consentimiento informado y el aviso de datos son entradas de la historia**
    (con fecha y firma), aparte del permiso para mensajes de seguimiento. La ley
    los incluye en la historia.
15. **El vínculo con un turno es opcional.** Hay urgencias y cargas del papel sin
    turno.

## Quién ve qué

8. **Se registra quién leyó cada historial, también por WhatsApp.** La ley pide
   acceso restringido y controlado.
9. **Acceso "compartida / independiente" en las reglas desde el primer día**,
   aunque la clínica actual sea compartida. Agregarlo después obliga a reescribir
   todas las reglas.
10. **El paciente se identifica por algo que no se repite (documento), sin
    duplicados; el menor lleva un tutor.** La herramienta muestra quién es antes
    de leer o escribir, porque "Fulano" puede ser otro paciente.
13. **Lo que devuelven las herramientas clínicas no entra a la memoria del chat.**
    Esa memoria sería una segunda copia no oficial de la historia, y además se
    limpia.
14. **Se puede exportar la ficha completa de un paciente** (la ley da 48 h para
    entregar copia). El paciente es el titular.

## Por clínica

11. **País, provincia y años de conservación se configuran por clínica.**
    Argentina: mínimo 10 años desde la última actuación; Brasil: a confirmar con el abogado (valor provisorio 20 años desde el último registro).
    Cambian según la jurisdicción.

## Lo que sigue abierto (no traba el OK)

- **Consulta legal corta:** 5 preguntas sin responder (firma, responsable e
  inscripción, transferencia a OpenAI, plazos en Brasil, qué pasa cuando una
  clínica se va). Se necesitan antes de datos reales, no antes de E1.
- **OpenAI:** falta verificar la retención cero de datos y el contrato (DPA).
- **Demanda:** cuántos dentistas usan papel contra software lo confirma el socio.
- **Panel (E3):** depende del login del panel central
  (`futuras mejoras/panel-central.md`, eslabón 7).

## Qué se aprueba con el OK

Las 15 decisiones, el borrador de tablas (`hc_fichas`, `hc_entradas`, `hc_piezas`,
`hc_lecturas`, `hc_ajustes` y la vista del odontograma; los nombres finales los
cierra E1) y el orden de trabajo. Lo siguiente es el plan de E1, que Codex revisa
y construye; se instala también en `config/esquema-base.sql` y en `claude_pruebas`.
