import { useMemo, useState } from "react";

// Mismos tokens que GraficoRendimientoTrimestral: un solo tono de marca para
// la magnitud, el mes elegido en el acento y el resto en gris de contexto
// (énfasis, no categórico -- es una sola serie).
const HK_AQUA = "#005FBE";
const CONTEXTO = "#A9B4BF"; // un paso más oscuro: se ven los meses sin competir con el elegido
const GRID = "#E4E7E8";
const INK_MUTED = "#6E767C";

const ANCHO = 1200; // ~ancho real del contenedor: el texto del SVG queda a su tamaño, sin escalar
const ALTO = 230;
const PAD_IZQ = 56;
const PAD_DER = 8;
const PAD_ARR = 18;
const PAD_ABJ = 38;
const ANCHO_COLUMNA_MAX = 24;

const formatoCOPCompacto = (n: number) => {
  if (Math.abs(n) >= 1_000_000_000) return `$${(n / 1_000_000_000).toFixed(1)}MM`;
  if (Math.abs(n) >= 1_000_000) return `$${(n / 1_000_000).toFixed(1)}M`;
  if (Math.abs(n) >= 1_000) return `$${Math.round(n / 1000)}K`;
  return `$${Math.round(n)}`;
};
const formatoCOP = (n: number) => `$${Math.round(n).toLocaleString("es-CO")}`;
const MESES_CORTOS = ["ene", "feb", "mar", "abr", "may", "jun", "jul", "ago", "sep", "oct", "nov", "dic"];
const MESES_LARGOS = ["enero", "febrero", "marzo", "abril", "mayo", "junio", "julio", "agosto", "septiembre", "octubre", "noviembre", "diciembre"];

export type PuntoMensual = { mes: string; valor: number; rutasConDatos: number };

export function GraficoVentaMensualRegional({
  serie,
  totalRutas,
  mesSeleccionado,
  mesesElegibles,
  onElegirMes,
}: {
  serie: PuntoMensual[]; // mes "YYYY-MM", 12 meses terminando en el elegido
  totalRutas: number; // rutas de la regional, para marcar meses parciales
  mesSeleccionado: string;
  mesesElegibles: Set<string>; // meses que el selector permite elegir
  onElegirMes: (mes: string) => void;
}) {
  const [hover, setHover] = useState<number | null>(null);

  const maxValor = useMemo(() => {
    const m = Math.max(...serie.map((p) => p.valor), 1);
    const magnitud = Math.pow(10, Math.floor(Math.log10(m)));
    return Math.ceil(m / (magnitud / 2)) * (magnitud / 2);
  }, [serie]);

  const anchoUtil = ANCHO - PAD_IZQ - PAD_DER;
  const altoUtil = ALTO - PAD_ARR - PAD_ABJ;
  const banda = anchoUtil / Math.max(serie.length, 1);
  const anchoColumna = Math.min(ANCHO_COLUMNA_MAX, banda * 0.6);
  const xCentro = (i: number) => PAD_IZQ + banda * i + banda / 2;
  const y = (v: number) => PAD_ARR + altoUtil - (Math.max(v, 0) / maxValor) * altoUtil;
  const base = y(0);
  const ticks = [0, maxValor / 2, maxValor];

  // columna con 4px redondeados arriba y base cuadrada
  const columna = (i: number, valor: number) => {
    const x0 = xCentro(i) - anchoColumna / 2;
    const top = y(valor);
    const alto = base - top;
    if (alto <= 0) return "";
    const r = Math.min(4, alto, anchoColumna / 2);
    return `M${x0},${base} L${x0},${top + r} Q${x0},${top} ${x0 + r},${top} L${x0 + anchoColumna - r},${top} Q${x0 + anchoColumna},${top} ${x0 + anchoColumna},${top + r} L${x0 + anchoColumna},${base} Z`;
  };

  const activo = hover !== null ? serie[hover] : null;
  const esParcial = (p: PuntoMensual) => p.rutasConDatos > 0 && p.rutasConDatos < totalRutas;

  return (
    <div className="relative">
      <svg
        viewBox={`0 0 ${ANCHO} ${ALTO}`}
        className="w-full h-auto"
        role="img"
        aria-label="Venta real por mes, últimos 12 meses"
        onPointerLeave={() => setHover(null)}
      >
        {ticks.map((v) => (
          <g key={v}>
            <line x1={PAD_IZQ} x2={ANCHO - PAD_DER} y1={y(v)} y2={y(v)} stroke={GRID} strokeWidth={1} />
            <text x={PAD_IZQ - 8} y={y(v) + 3} textAnchor="end" fontSize={11} fill={INK_MUTED} style={{ fontVariantNumeric: "tabular-nums" }}>
              {formatoCOPCompacto(v)}
            </text>
          </g>
        ))}

        {serie.map((p, i) => {
          const seleccionado = p.mes === mesSeleccionado;
          const parcial = esParcial(p);
          const sinDatos = p.rutasConDatos === 0;
          const elegible = mesesElegibles.has(p.mes);
          const [anio, num] = p.mes.split("-");
          return (
            <g
              key={p.mes}
              onPointerEnter={() => setHover(i)}
              onClick={() => elegible && onElegirMes(p.mes)}
              style={{ cursor: elegible ? "pointer" : "default" }}
            >
              {/* zona de hover más grande que la columna */}
              <rect x={PAD_IZQ + banda * i} y={PAD_ARR} width={banda} height={altoUtil + PAD_ABJ} fill="transparent" />
              {!sinDatos && (
                <path
                  d={columna(i, p.valor)}
                  fill={seleccionado ? HK_AQUA : CONTEXTO}
                  opacity={parcial ? 0.45 : hover === i || seleccionado ? 1 : 0.85}
                  className="animar-crecer"
                  style={{ animationDelay: `${i * 35}ms`, transition: "fill 0.2s, opacity 0.2s" }}
                />
              )}
              {seleccionado && !sinDatos && (
                <text x={xCentro(i)} y={y(p.valor) - 5} textAnchor="middle" fontSize={12} fontWeight={600} fill="#3B3B3B">
                  {formatoCOPCompacto(p.valor)}
                </text>
              )}
              <text x={xCentro(i)} y={ALTO - PAD_ABJ + 16} textAnchor="middle" fontSize={11.5} fill={seleccionado ? "#3B3B3B" : INK_MUTED} fontWeight={seleccionado ? 600 : 400}>
                {MESES_CORTOS[Number(num) - 1]}
                {num === "01" || i === 0 ? ` ${anio.slice(2)}` : ""}
              </text>
              {(parcial || sinDatos) && (
                <text x={xCentro(i)} y={ALTO - PAD_ABJ + 30} textAnchor="middle" fontSize={10} fill={INK_MUTED}>
                  {sinDatos ? "sin datos" : "parcial"}
                </text>
              )}
            </g>
          );
        })}
      </svg>

      {activo && hover !== null && (
        <div
          className="absolute top-0 bg-white border border-gray-200 rounded-md shadow-md px-2.5 py-2 text-xs pointer-events-none z-10"
          style={{
            left: `${(xCentro(hover) / ANCHO) * 100}%`,
            transform: xCentro(hover) / ANCHO > 0.7 ? "translateX(calc(-100% - 8px))" : "translateX(8px)",
          }}
        >
          <div className="text-gray-500 capitalize mb-0.5">
            {MESES_LARGOS[Number(activo.mes.slice(5)) - 1]} {activo.mes.slice(0, 4)}
          </div>
          {activo.rutasConDatos === 0 ? (
            <div className="text-gray-500">Sin venta cargada todavía</div>
          ) : (
            <>
              <div className="font-semibold text-gray-900">{formatoCOP(activo.valor)}</div>
              <div className="text-gray-500">
                {activo.rutasConDatos === totalRutas
                  ? `Las ${totalRutas} rutas con datos`
                  : `Datos de ${activo.rutasConDatos} de ${totalRutas} rutas (faltan distribuidores)`}
              </div>
            </>
          )}
          {mesesElegibles.has(activo.mes) && activo.mes !== mesSeleccionado && (
            <div className="text-brand-aqua mt-0.5">Clic para ver este mes</div>
          )}
        </div>
      )}
    </div>
  );
}
