// Meses disponibles para los filtros de Cobertura y Ventas por ruta.

// Meses reales con rutero cargado (rutas_puntos.fecha_ejecucion: ene-nov 2026
// en Centro; dic 2026 en 006, Costa y Pacífico; con huecos reales: Antioquia
// sin abr, Costa sin oct, Pacífico sin ene, jun ni oct, Oriente hasta ago,
// 005 hasta oct, ANT-ORIENTE solo oct). ventas.fecha_pedido
// tiene historia más larga (desde ene-2025), pero el filtro se acota a este
// rango para que Ventas por ruta y el detalle día a día de cada ruta (que sí
// depende de rutas_puntos) muestren siempre algo real juntos, no una mitad
// vacía. Cada distribuidor manda su venta con distinto corte (Corbeta hasta
// sep-2026, Costa hasta ago/jul, ninguno llega a oct): esos meses se marcan
// "sin datos" en Ventas, no se muestran como venta cero -- ver
// v_ventas_ruta_vigencia. Si se carga más historia de Ruteros, extender este
// rango.
const nombresMes = [
  "enero", "febrero", "marzo", "abril", "mayo", "junio",
  "julio", "agosto", "septiembre", "octubre", "noviembre", "diciembre",
];

function generarMesesDisponibles(): { valor: string; etiqueta: string }[] {
  const meses: { valor: string; etiqueta: string }[] = [];
  for (let mes = 1; mes <= 12; mes++) {
    meses.push({ valor: `2026-${String(mes).padStart(2, "0")}`, etiqueta: `${nombresMes[mes - 1]} 2026` });
  }
  return meses.reverse(); // más reciente primero
}

export const MESES_DISPONIBLES = generarMesesDisponibles();

// Mes con el que abre el dashboard: el último con rutero de Centro (la regional
// con la que arranca). Diciembre todavía no tiene rutero de Centro.
export const MES_INICIAL = "2026-11";
