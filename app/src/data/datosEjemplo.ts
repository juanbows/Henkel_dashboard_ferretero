// Datos de ejemplo para maquetar la interfaz mientras se conecta a Supabase.
// Los conteos estructurales (rutas, puntos totales, puntos sin geocodificar,
// disponibilidad de cuota) SÍ son reales, verificados en docs/hallazgos-visitas-sgi.md
// y supabase/seed/README.md. Las cifras de cobertura, cumplimiento, ventas y
// alertas son ilustrativas — se reemplazan por consultas reales en la siguiente fase.

export const RUTAS = ["ESF-D-007", "ESF-D-008", "ESF-D-009", "ESF-D-010", "ESF-D-011"] as const;

export const REGIONES = ["CENTRO"] as const;

export const HECHOS_REALES = {
  totalPuntosVenta: 1676,
  rutasActivas: 5,
  puntosSinGeocodificar: 2,
  cuotaMensualDisponible: false,
};

// Puntos de venta por ESF (ruta) — consulta real contra Supabase el 2026-08-02:
// count(distinct cliente_id) en rutas_puntos, agrupado por codigo_ruta.
// La suma (1.679) difiere en 3 del total de clientes (1.676) porque unos pocos
// puntos aparecen en más de una ruta a lo largo del histórico — no es un error.
export const PDV_POR_ESF: Record<(typeof RUTAS)[number], number> = {
  "ESF-D-007": 156,
  "ESF-D-008": 383,
  "ESF-D-009": 498,
  "ESF-D-010": 296,
  "ESF-D-011": 346,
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

export const kpisCoberturaEjemplo = {
  visitados: { valor: "1.204", subtexto: "71.8% de la base", tendencia: "+2.1%" },
  pendientes: { valor: "470", subtexto: "28.2% de la base" },
};

export const cumplimientoPorRutaEjemplo = [
  { ruta: "ESF-D-010", porcentaje: 92, detalle: "310 / 337" },
  { ruta: "ESF-D-007", porcentaje: 85, detalle: "290 / 341" },
  { ruta: "ESF-D-009", porcentaje: 76, detalle: "254 / 334" },
  { ruta: "ESF-D-011", porcentaje: 61, detalle: "201 / 329" },
  { ruta: "ESF-D-008", porcentaje: 44, detalle: "149 / 335" },
];

export const ventasResumenEjemplo = {
  totalGestionadoMes: "$412.5M",
  tendencia: "+8.4%",
  periodo: "1 - 18 jul 2026",
  serieDiaria: [30, 45, 25, 60, 50, 80, 40, 55, 70, 90, 85, 100],
};

export const ventasPorRutaEjemplo = RUTAS.map((ruta, i) => ({
  ruta,
  puntosActivos: 300 + i * 8,
  ventasMillones: 80 - i * 12,
}));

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
