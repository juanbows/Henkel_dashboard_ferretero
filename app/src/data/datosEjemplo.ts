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

// Meses con datos reales de visitas en Supabase (visitas.fecha_hora_visita: 2025-01 a 2026-07).
// La composición de puntos por ruta (rutas_puntos) hoy solo existe para julio 2026 —
// los demás meses sirven para filtrar historial de visitas, no la lista de PDV de la ruta.
function generarMesesDisponibles(): { valor: string; etiqueta: string }[] {
  const nombres = [
    "enero", "febrero", "marzo", "abril", "mayo", "junio",
    "julio", "agosto", "septiembre", "octubre", "noviembre", "diciembre",
  ];
  const meses: { valor: string; etiqueta: string }[] = [];
  for (let anio = 2025; anio <= 2026; anio++) {
    const ultimoMes = anio === 2026 ? 7 : 12;
    for (let mes = 1; mes <= ultimoMes; mes++) {
      meses.push({ valor: `${anio}-${String(mes).padStart(2, "0")}`, etiqueta: `${nombres[mes - 1]} ${anio}` });
    }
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
