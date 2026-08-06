// Datos de ejemplo para maquetar la interfaz mientras se conecta a Supabase.
// Lo que sigue en este archivo (alertas) es lo único que aún no tiene
// endpoint real — cobertura, ventas por ruta y el detalle día a día de cada
// ruta ya vienen del backend (app/src/api.ts).

export const REGIONES = ["CENTRO"] as const;

// Único campo de HECHOS_REALES que sigue en uso — el resto (totales, rutas
// activas, puntos sin geocodificar) ahora viene en vivo del backend
// (CoverageView, vía app/src/api.ts), no de esta constante.
export const HECHOS_REALES = {
  cuotaMensualDisponible: false,
};

// Meses reales con rutero cargado (rutas_puntos.fecha_ejecucion: feb-jul 2026,
// verificado en vivo — las 6 rutas cubren ese mismo rango). ventas.fecha_pedido
// tiene historia mucho más larga (desde 2024), pero el filtro se acota a este
// rango para que Ventas por ruta y el detalle día a día de cada ruta (que sí
// depende de rutas_puntos) muestren siempre algo real juntos, no una mitad
// vacía. Si se carga más historia de Ruteros, extender este rango.
const nombresMes = [
  "enero", "febrero", "marzo", "abril", "mayo", "junio",
  "julio", "agosto", "septiembre", "octubre", "noviembre", "diciembre",
];

function generarMesesDisponibles(): { valor: string; etiqueta: string }[] {
  const meses: { valor: string; etiqueta: string }[] = [];
  for (let mes = 2; mes <= 7; mes++) {
    meses.push({ valor: `2026-${String(mes).padStart(2, "0")}`, etiqueta: `${nombresMes[mes - 1]} 2026` });
  }
  return meses.reverse(); // más reciente primero
}

export const MESES_DISPONIBLES = generarMesesDisponibles();

export type Severidad = "alta" | "media" | "baja";

export const alertasEjemplo: {
  severidad: Severidad;
  titulo: string;
  descripcion: string;
  ruta: string;
  fecha: string;
}[] = [
  {
    severidad: "alta",
    titulo: "La ruta ESF-D-008 no se visita hace más de 15 días",
    descripcion:
      "El cumplimiento cayó a 44%. 186 puntos de venta están pendientes de su visita programada. Esto afecta directamente la cobertura de la zona.",
    ruta: "ESF-D-008",
    fecha: "hace 2 horas",
  },
  {
    severidad: "alta",
    titulo: "Punto atípico: cero ventas registradas",
    descripcion:
      "La ruta ESF-D-009 muestra visitas activas pero ninguna venta gestionada en 3 días consecutivos. Posible falla de sincronización o novedad en campo.",
    ruta: "ESF-D-009",
    fecha: "hace 5 horas",
  },
  {
    severidad: "media",
    titulo: "Posible punto de venta duplicado cerca de Suba",
    descripcion: "Dos ferreterías a menos de 10 metros con nombres casi idénticos.",
    ruta: "ESF-D-011",
    fecha: "hace 1 día",
  },
  {
    severidad: "baja",
    titulo: "Meta de cobertura alcanzada",
    descripcion: "La ruta ESF-D-010 va excepcionalmente bien, con 92% de cobertura.",
    ruta: "ESF-D-010",
    fecha: "hace 2 días",
  },
];
