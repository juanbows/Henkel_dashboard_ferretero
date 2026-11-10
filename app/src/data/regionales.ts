// Regionales reales (tabla `regionales`; cada ruta trae la suya en
// /api/rutas). Orden fijo para los selectores: CENTRO primero porque es donde
// arrancó el dashboard y la única con historia completa de rutero.
export const ORDEN_REGIONALES = ["CENTRO", "ANTIOQUIA", "COSTA", "PACIFICO", "ORIENTE"] as const;

// Solo el nombre de la regional, sin la ciudad entre paréntesis (pedido del
// usuario, 2026-11-11).
const ETIQUETAS: Record<string, string> = {
  CENTRO: "Centro",
  ANTIOQUIA: "Antioquia",
  COSTA: "Costa",
  PACIFICO: "Pacífico",
  ORIENTE: "Oriente",
};

// "" = todas las regionales (sin filtro).
export const TODAS_LAS_REGIONALES = "";

export const etiquetaRegional = (regional: string | null | undefined) =>
  !regional ? "Todas las regionales" : (ETIQUETAS[regional] ?? regional);

// Referencia geográfica para buscar en Google Maps una tienda sin
// coordenada: la dirección sola es ambigua entre ciudades. En Costa la zona
// ya es el municipio (Barranquilla, Soledad...), así que no se agrega nada.
const REFERENCIA_MAPA: Record<string, string> = {
  CENTRO: "Bogotá",
  ANTIOQUIA: "Antioquia",
  PACIFICO: "Cali",
  ORIENTE: "Santander",
};
export const referenciaMapaRegional = (regional: string | null | undefined) =>
  (regional && REFERENCIA_MAPA[regional]) || "";

export const ordenarRegionales = (regionales: Iterable<string>) =>
  [...new Set(regionales)].sort(
    (a, b) =>
      (ORDEN_REGIONALES.indexOf(a as (typeof ORDEN_REGIONALES)[number]) + 1 || 99) -
      (ORDEN_REGIONALES.indexOf(b as (typeof ORDEN_REGIONALES)[number]) + 1 || 99),
  );
