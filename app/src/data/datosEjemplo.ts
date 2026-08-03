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

// Estructura de almacenamiento real: tabla tramos_distancia en Supabase
// (migración supabase/migrations/20260803123118_agrega_tramos_distancia.sql),
// caché por par de puntos (cliente_origen_id, cliente_destino_id, perfil_viaje)
// — ver docs/diseno-cache-distancias-tramos.md para el diseño completo.
// Este tipo espeja esa tabla para los datos de ejemplo del frontend; los
// nombres de parada son genéricos ("Parada N") porque el generador de ejemplo
// no tiene identidad real de cliente por día — eso llega con los endpoints.
export type TramoDistancia = {
  origen: string;
  destino: string;
  distanciaMetros: number;
  duracionSegundos: number;
};

// Detalle del rutero mes a mes por ESF — día a día: puntos programados, cuántos
// generan venta identificada, la venta promedio por punto ese día, y los
// tramos punto a punto de la secuencia de ese día. TODO DE EJEMPLO por ahora
// (generado, no consultado): la versión real cruza rutas_puntos con ventas
// por ruta+cliente+fecha (ya se probó y es viable) y los tramos vendrían de
// tramos_distancia — queda pendiente de conectar, ver docs/.
export type DiaRutero = {
  fecha: string; // YYYY-MM-DD
  puntosProgramados: number;
  puntosConVenta: number;
  ventaTotal: number; // COP
  tramos: TramoDistancia[];
};

function generarRuteroEjemplo(semilla: number): DiaRutero[] {
  const dias: DiaRutero[] = [];
  let s = semilla;
  const azar = () => {
    s = (s * 9301 + 49297) % 233280;
    return s / 233280;
  };
  for (let dia = 1; dia <= 31; dia++) {
    const fecha = new Date(2026, 6, dia);
    if (fecha.getMonth() !== 6) break; // julio tiene 31 días, guarda por si acaso
    if (fecha.getDay() === 0) continue; // sin rutero los domingos, como en los datos reales

    const puntosProgramados = Math.round(10 + azar() * 25);
    const tasaConVenta = 0.25 + azar() * 0.4;
    const puntosConVenta = Math.round(puntosProgramados * tasaConVenta);
    const ventaPromedioPunto = 60000 + azar() * 90000;
    const ventaTotal = Math.round(puntosConVenta * ventaPromedioPunto);

    // Un tramo por cada par consecutivo de la secuencia del día (perfil DRIVING,
    // ~18-20 km/h urbanos — mismo supuesto del diseño de tramos_distancia).
    const tramos: TramoDistancia[] = [];
    for (let i = 1; i < puntosProgramados; i++) {
      const distanciaMetros = Math.round(120 + azar() * 1600);
      const duracionSegundos = Math.round(distanciaMetros / 5.2);
      tramos.push({ origen: `Parada ${i}`, destino: `Parada ${i + 1}`, distanciaMetros, duracionSegundos });
    }

    dias.push({ fecha: fecha.toISOString().slice(0, 10), puntosProgramados, puntosConVenta, ventaTotal, tramos });
  }
  return dias;
}

export const ruteroMensualEjemplo: Record<(typeof RUTAS)[number], DiaRutero[]> = {
  "ESF-D-007": generarRuteroEjemplo(7),
  "ESF-D-008": generarRuteroEjemplo(8),
  "ESF-D-009": generarRuteroEjemplo(9),
  "ESF-D-010": generarRuteroEjemplo(10),
  "ESF-D-011": generarRuteroEjemplo(11),
};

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
