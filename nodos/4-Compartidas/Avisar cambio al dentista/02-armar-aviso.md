# Nodo 02: Armar aviso

- **ID en n8n**: `5c859812-bae3-4a18-a966-b789fdc3640a`
- **Workflow / archivo**: Avisar cambio al dentista (`30sSU3xC2lEeiRWb`).
- **Tipo**: `n8n-nodes-base.code` (v2).
- **Nombre visible**: Armar aviso
- **Grupo funcional**: 4-Compartidas.
- **Estado**: Productivo.
- **Descripción**: Construye el aviso de alta, cambio o cancelación en el idioma del dentista; conserva las ramas de renegociación y origen sistema.
- **Rol en el sistema**: Construye el aviso de alta, cambio o cancelación en el idioma del dentista; conserva las ramas de renegociación y origen sistema.
- **Credenciales**: N/A.
- **Entradas**: `¿Avisar?` (main, output 0 → entrada 0)

**Fuente**: `n8n-nativo.get_workflow_details`, versión publicada `ec6d67dd-7c83-4d88-ac76-55f9205bafa6`; `updatedAt: 2026-11-09T17:35:29.822Z`; leído el 2026-11-09. Publicado = borrador.

## Parámetros técnicos

```json
{
  "mode": "runOnceForEachItem",
  "language": "javaScript"
}
```

**`jsCode` literal:**

```javascript
const t = $json;
const e = $('When Executed by Another Workflow').item.json;
const zona = 'America/Argentina/Buenos_Aires';
const dia = (f) => {
  const hoy = $now.setZone(zona).toISODate();
  const man = $now.setZone(zona).plus({ days: 1 }).toISODate();
  if (f === hoy) return 'hoy';
  if (f === man) return 'mañana';
  const d = new Date(f + 'T12:00:00Z');
  return 'el ' + d.toLocaleDateString('es-AR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' }).replace(',', '');
};
const hora = (h) => String(h || '').slice(0, 5);
const paciente = t.paciente ? t.paciente : 'Un paciente';
const nuevo = `${dia(t.fecha)} a las ${t.hora}`;
const viejo = e.fecha_anterior ? `${dia(e.fecha_anterior)} a las ${hora(e.hora_anterior)}` : '';
const trat = t.tratamiento ? ` (${t.tratamiento})` : '';
const reneg = t.es_renegociacion === true;
if (t.idioma_dentista === 'pt-BR') {
  const TRAT = {'Limpiezas':'Limpezas','Restauraciones (arreglos)':'Restaurações','Blanqueamientos':'Clareamentos','Extracciones':'Extrações','Extracciones muela de juicio':'Extrações de siso','Coronas e incrustaciones':'Coroas e incrustações','Prótesis':'Próteses','Tratamientos de conducto':'Tratamentos de canal','Placas bruxismo':'Placas de bruxismo'};
  const diaPt = (f) => {
    if (f === $now.setZone(zona).toISODate()) return 'hoje';
    if (f === $now.setZone(zona).plus({ days: 1 }).toISODate()) return 'amanhã';
    return new Date(f + 'T12:00:00Z').toLocaleDateString('pt-BR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' });
  };
  const p = t.paciente ? t.paciente : 'Um paciente';
  const novo = `${diaPt(t.fecha)} às ${t.hora}`;
  const antigo = e.fecha_anterior ? `${diaPt(e.fecha_anterior)} às ${hora(e.hora_anterior)}` : '';
  const tratPt = t.tratamiento ? ` (${TRAT[t.tratamiento] || t.tratamiento})` : '';
  let msg;
  if (e.accion === 'agendo') msg = `${p} marcou uma consulta com você para ${novo}${tratPt}.`;
  else if (e.accion === 'movio') msg = reneg ? `Por causa do horário que você bloqueou: ${p} trocou a consulta para ${novo}.` : `${p} trocou o horário da consulta: era ${antigo}, agora é ${novo}.`;
  else if (e.origen === 'sistema') msg = `${p} não respondeu sobre o horário que você bloqueou, e a consulta de ${novo} foi desmarcada.`;
  else msg = reneg ? `Por causa do horário que você bloqueou: ${p} preferiu desmarcar a consulta de ${novo}.` : `${p} desmarcou a consulta de ${novo}${tratPt}.`;
  return { json: { telefono: t.telefono_dentista, mensaje: msg, origen: 'aviso_dentista_' + e.accion } };
}
let mensaje;
if (e.accion === 'agendo') {
  mensaje = `${paciente} sacó turno con vos ${nuevo}${trat}.`;
} else if (e.accion === 'movio') {
  mensaje = reneg
    ? `Por el horario que bloqueaste: ${paciente} pasó su turno a ${nuevo}.`
    : `${paciente} movió su turno: era ${viejo}, ahora es ${nuevo}.`;
} else if (e.origen === 'sistema') {
  mensaje = `${paciente} no contestó por el horario que bloqueaste y su turno de ${nuevo} quedó cancelado.`;
} else {
  mensaje = reneg
    ? `Por el horario que bloqueaste: ${paciente} prefirió cancelar su turno de ${nuevo}.`
    : `${paciente} canceló su turno de ${nuevo}${trat}.`;
}
// "a el lunes" -> "al lunes", "de el lunes" -> "del lunes"
mensaje = mensaje.replace(/ a el /g, ' al ').replace(/ de el /g, ' del ');
return { json: { telefono: t.telefono_dentista, mensaje, origen: 'aviso_dentista_' + e.accion } };
```

## Expresiones clave

N/A.

## Comportamiento

Construye el aviso de alta, cambio o cancelación en el idioma del dentista; conserva las ramas de renegociación y origen sistema.

Solo selecciona portugués cuando idioma_dentista es pt-BR; el resto conserva el aviso español. runOnceForEachItem: usa el turno del ítem y la acción del trigger. Traduce tratamientos conocidos y conserva los no incluidos en el mapa.

## Salidas

Un ítem {telefono, mensaje, origen}; origen es aviso_dentista_ seguido de la acción. Va a Call 'Avisar al paciente' (main, output 0 a entrada 0), reutilizado también para avisos a dentistas. No conserva todos los campos del ítem.

## Conexiones

- **Nodo(s) anterior(es)**: `¿Avisar?` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `Call 'Avisar al paciente'` (main, output 0 → entrada 0)

## Manejo de errores (configuración)

N/A (comportamiento por defecto: falla y detiene el workflow).

## Notas / gotchas

Lee el idioma del dentista. Las fechas lejanas usan pt-BR y UTC al mediodía; hoy y mañana se comparan en la zona de la clínica. El mapa de tratamientos usa nombres de la base como claves.

## Historial de cambios

- 2026-11-09: Nota creada contra la versión publicada: idioma del dentista y aviso bilingüe (4a).
