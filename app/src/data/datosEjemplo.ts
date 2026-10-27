// Meses disponibles para los filtros de Cobertura y Ventas por ruta.

export const REGIONES = ["CENTRO"] as const;

// Meses reales con rutero cargado (rutas_puntos.fecha_ejecucion: feb-oct 2026;
// sep-oct sin venta cargada todavía, ver
// supabase/etl/cargas_incrementales/20261027_ruteros_sep_oct_2026_todas_regionales.sql). ventas.fecha_pedido
// tiene historia mucho más larga (desde 2024), pero el filtro se acota a este
// rango para que Ventas por ruta y el detalle día a día de cada ruta (que sí
// depende de rutas_puntos) muestren siempre algo real juntos, no una mitad
// vacía. Agosto todavía no tiene venta SELL_OUT confirmada (sell out.xlsx no
// llega hasta ahí) — "Clientes con venta" sale en 0 ese mes, pero Programados
// y Venta real (de pedidos gestionados) ya son reales. Si se carga más
// historia de Ruteros, extender este rango.
const nombresMes = [
  "enero", "febrero", "marzo", "abril", "mayo", "junio",
  "julio", "agosto", "septiembre", "octubre", "noviembre", "diciembre",
];

function generarMesesDisponibles(): { valor: string; etiqueta: string }[] {
  const meses: { valor: string; etiqueta: string }[] = [];
  for (let mes = 2; mes <= 10; mes++) {
    meses.push({ valor: `2026-${String(mes).padStart(2, "0")}`, etiqueta: `${nombresMes[mes - 1]} 2026` });
  }
  return meses.reverse(); // más reciente primero
}

export const MESES_DISPONIBLES = generarMesesDisponibles();
