# Nodo 05: Calcular slots libres

- **ID en n8n**: `a2e6dcf6-e6c3-4a4c-98dd-f29ef16c98b8`
- **Workflow / archivo**: "Consultar disponibilidad" (`O0HPAy2gzbT3uveh`).
- **Tipo**: `n8n-nodes-base.code`, v2.
- **Nombre visible**: Calcular slots libres
- **Grupo funcional**: 4-Compartidas — Consultar disponibilidad.
- **Estado**: Productivo.
- **Descripción**: Calcula slots por franjas de horarios_atencion, une las que se tocan o superponen y descuenta ocupados; pasos de 15 minutos y duración del tratamiento.
- **Rol en el sistema**: Lee ocupados, duración y horario por nombre de nodo; no usa el ítem combinado como fuente de esos datos.
- **Credenciales**: N/A.
- **Entradas**: `Quién toma su obra social` (main, output 0 → input 0), con `filtra`, `obra_social` y `aceptan_ids`. Lee además el trigger, los ocupados, la duración y las franjas por nombre de nodo; los campos figuran completos en el código.

- **Parámetros técnicos** (publicado; solo datos de instalación sustituidos por marcadores):

`parameters.jsCode` se copia completo abajo; `mode` no está configurado (runOnceForAllItems por defecto).

Código completo (`jsCode`; JavaScript, runOnceForAllItems (por defecto)):

```js
const NOMBRES_DIA = ['', 'lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'];
const PASO_MINUTOS = 15;

const entradaNodo = $('Consultar disponibilidad').first().json;
const dentistaId = Number(entradaNodo.dentista_id);
const fecha = entradaNodo.fecha;
const horaDeseada = entradaNodo.hora_deseada || null;
// "10,11,12" → [10, 11, 12], sin repetidos y sin el dentista original
const otrosIds = [...new Set(
  String(entradaNodo.otros_dentistas_ids || '')
    .split(',')
    .map(s => Number(s.trim()))
    .filter(id => id && id !== dentistaId)
)];
const os = $('Quién toma su obra social').first().json || {};
const filtra = os.filtra === true;
const aceptan = new Set((Array.isArray(os.aceptan_ids) ? os.aceptan_ids : JSON.parse(os.aceptan_ids || '[]')).map(Number));
const principalNoLaToma = filtra && !aceptan.has(dentistaId);
const noLaToman = filtra ? [dentistaId, ...otrosIds].filter(id => !aceptan.has(id)) : [];
const otrosCompatibles = filtra ? otrosIds.filter(id => aceptan.has(id)) : otrosIds;

const filasOcupadas = $('Turnos ocupados del día').all().map(item => item.json);
const duracionMin = $('Duración del tratamiento').first().json.duracion_minutos;

// Franjas de atención de la base (tabla horarios_atencion), de todos los dentistas pedidos
const horarioNodo = $('Horario de atención').first().json;
const franjasTodas = typeof horarioNodo.franjas === 'string'
  ? JSON.parse(horarioNodo.franjas || '[]')
  : (horarioNodo.franjas || []);
const diaPedido = Number(horarioNodo.dia_pedido); // ISO: 1 = lunes … 7 = domingo

function aMinutos(horaStr) {
  const [h, m] = horaStr.split(':').map(Number);
  return h * 60 + m;
}
function aHoraStr(minutos) {
  const h = Math.floor(minutos / 60).toString().padStart(2, '0');
  const m = (minutos % 60).toString().padStart(2, '0');
  return `${h}:${m}`;
}

// Cada fila trae para_dentista: de quién es ese intervalo ocupado
function ocupadosDe(id) {
  return filasOcupadas
    .filter(t => Number(t.para_dentista) === id)
    .map(t => ({ inicio: aMinutos(t.hora_inicio), fin: aMinutos(t.hora_fin) }));
}
// Franjas del día pedido, ordenadas y juntando las que se pisan o se tocan
function franjasDe(id) {
  const ordenadas = franjasTodas
    .filter(f => Number(f.dentista_id) === id && Number(f.dia_semana) === diaPedido)
    .map(f => ({ inicio: aMinutos(f.inicio), fin: aMinutos(f.fin) }))
    .sort((a, b) => a.inicio - b.inicio);
  const juntas = [];
  for (const f of ordenadas) {
    const ultima = juntas[juntas.length - 1];
    if (ultima && f.inicio <= ultima.fin) ultima.fin = Math.max(ultima.fin, f.fin);
    else juntas.push({ ...f });
  }
  return juntas;
}
function diasQueAtiende(id) {
  return [...new Set(franjasTodas
    .filter(f => Number(f.dentista_id) === id)
    .map(f => Number(f.dia_semana)))]
    .sort((a, b) => a - b)
    .map(d => NOMBRES_DIA[d]);
}

function horaDeseadaLibre(id) {
  const inicioDeseado = aMinutos(horaDeseada);
  const finDeseado = inicioDeseado + duracionMin;
  const dentroDeAtencion = franjasDe(id).some(f => inicioDeseado >= f.inicio && finDeseado <= f.fin);
  return dentroDeAtencion && !ocupadosDe(id).some(o => inicioDeseado < o.fin && finDeseado > o.inicio);
}

function slotsDe(id) {
  const franjasDelDia = franjasDe(id);
  const ocupados = ocupadosDe(id);
  const slotsLibres = [];
  for (const franja of franjasDelDia) {
    for (let inicio = franja.inicio; inicio + duracionMin <= franja.fin; inicio += PASO_MINUTOS) {
      const fin = inicio + duracionMin;
      if (!ocupados.some(o => inicio < o.fin && fin > o.inicio)) {
        slotsLibres.push({ hora_inicio: aHoraStr(inicio), hora_fin: aHoraStr(fin) });
      }
    }
  }
  return slotsLibres;
}

const franjasDelDia = franjasDe(dentistaId);
const respuesta = {
  fecha,
  hora_deseada: horaDeseada,
  hora_deseada_disponible: null,
  atiende_ese_dia: franjasDelDia.length > 0,
  slots: slotsDe(dentistaId),
};
if (!respuesta.atiende_ese_dia) {
  respuesta.dias_que_atiende = diasQueAtiende(dentistaId); // [] = sin horario cargado
}
if (horaDeseada) {
  respuesta.hora_deseada_disponible = horaDeseadaLibre(dentistaId);
  if (otrosCompatibles.length) {
    respuesta.hora_deseada_en_otros = otrosCompatibles.map(id => ({
      dentista_id: id,
      atiende_ese_dia: franjasDe(id).length > 0,
      disponible: horaDeseadaLibre(id),
    }));
  }
}

if (!horaDeseada && otrosCompatibles.length > 0) {
  respuesta.slots_en_otros = otrosCompatibles.map(id => ({
    dentista_id: id,
    atiende_ese_dia: franjasDe(id).length > 0,
    slots: slotsDe(id),
  }));
}

if (principalNoLaToma) {
  respuesta.slots = [];
  if (horaDeseada) respuesta.hora_deseada_disponible = false;
}
if (filtra && noLaToman.length > 0) {
  respuesta.no_toman_su_obra_social = {
    obra_social: os.obra_social,
    dentistas_ids: noLaToman,
    la_toman_ids: [...aceptan],
  };
}

return [{ json: respuesta }];
```

- **Expresiones clave**: las expresiones literales están en los bloques anteriores; `$json` lee la entrada actual y `$('Nombre')` recupera la salida de ese nodo.
- **Comportamiento**: Calcula slots por franjas de horarios_atencion, une las que se tocan o superponen y descuenta ocupados; pasos de 15 minutos y duración del tratamiento.
  - `otrosIds` elimina repetidos, IDs falsy y el dentista principal. `otrosCompatibles` conserva solo los IDs de `aceptan_ids` si `filtra === true`; en otro caso conserva `otrosIds`.
  - `slotsDe(id)` reutiliza el cálculo de franjas y ocupados para cada dentista. Sin `hora_deseada` y con otros compatibles devuelve `slots_en_otros`; con hora pedida devuelve `hora_deseada_en_otros` para esos mismos compatibles.
  - Si el principal no toma la obra social, vacía `slots` y, si hay hora pedida, pone `hora_deseada_disponible=false`. Conserva `atiende_ese_dia` y `dias_que_atiende` como información del horario, independiente de la cobertura.
  - Con filtro activo y algún solicitado incompatible agrega `no_toman_su_obra_social`.
- **Salidas**: Siempre devuelve un ítem si llega a ejecutarse: `{ fecha, hora_deseada, hora_deseada_disponible, atiende_ese_dia, slots }`. `atiende_ese_dia=false` distingue un día sin atención de una agenda ocupada; entonces agrega `dias_que_atiende` (`[]` indica horario sin cargar).
  - Con hora pedida y otros compatibles: `hora_deseada_en_otros: [{ dentista_id, atiende_ese_dia, disponible }]`.
  - Sin hora pedida y con otros compatibles: `slots_en_otros: [{ dentista_id, atiende_ese_dia, slots: [{ hora_inicio, hora_fin }] }]`. Incluye al compatible aunque no atienda ese día o tenga `slots=[]`; no incluye al principal. Si no hay compatibles, omite el campo.
  - Con filtro activo e incompatibles: `no_toman_su_obra_social: { obra_social, dentistas_ids, la_toman_ids }`. `dentistas_ids` contiene los solicitados incompatibles; `la_toman_ids` contiene todos los IDs devueltos como aceptantes, no solo los solicitados.
  - Sin hora pedida `hora_deseada_disponible` queda en `null`; con hora pedida se omite `slots_en_otros`.

- **Conexiones** (una fila por conexión; incluye entradas y salidas):

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `Quién toma su obra social` | main / 0 | `Calcular slots libres` / 0 |

Sin conexiones de salida: termina en este nodo.

- **Manejo de errores (configuración)**: `onError=stopWorkflow (por defecto)`; `retryOnFail=false`; `alwaysOutputData=false`.
- **Notas / gotchas**: Lee ocupados, duración y horario por nombre de nodo; no usa el ítem combinado como fuente de esos datos.
- **Versión consultada**: `updatedAt=2026-11-01T18:33:56.532Z`; `activeVersionId=fcabb10f-a704-46d8-ab7e-aa0c458d9a7f`; publicado idéntico al borrador. Leído con n8n-nativo el 2026-11-15. `updatedAt` es la fecha de guardado reportada por n8n, no una fecha de publicación separada.

- **Historial de cambios**:
  - 2026-11-15: documentados el filtro de obra social, `otrosCompatibles`, `slotsDe`, `slots_en_otros` y la conexión desde `Quién toma su obra social`, contra el publicado de 2026-11-01.
  - 2026-10-20: documentación del publicado de horario por dentista; Calcula slots por franjas de horarios_atencion, une las que se tocan o superponen y descuenta ocupados; pasos de 15 minutos y duración del tratamiento.

### Historial anterior
- 2026-10-01 (18:34 UTC): reescrito para separar ocupados por
    `para_dentista` y calcular `hora_deseada_en_otros`. Documentado el
    2026-10-05 contra la versión publicada
    `8317af12-b831-440e-aca1-a50003c58409`, igual al borrador;
    solo el mapa de atención se enmascara con `{{HORARIO}}`.
  - 2026-07-25 (aprox.): nodo creado con la lógica de `slots` original (sin
    `hora_deseada`).
  - 2026-08-11: agregados `hora_deseada`/`hora_deseada_disponible` (bug 3
    del paso 10).
  - 2026-09-24: nota movida a `nodos/4-Compartidas/Consultar disponibilidad/`
    (estructura nueva del L4), renumerada de `41` a `05` y reescrita:
    `HORARIO_ATENCION` cambió (menos días, otro rango horario) respecto a lo
    que documentaba la nota vieja — se corrigió y se enmascaró como dato de
    la clínica. Verificada contra n8n (updatedAt 2026-08-23T17:02:46.951Z).
