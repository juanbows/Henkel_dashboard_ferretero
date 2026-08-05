import { useMemo, useRef, useState } from "react";
import type { DiaRutero } from "../api";

const HK_AQUA = "#005FBE";
const HK_RED = "#E1000F";
const GRID = "#E4E7E8"; // un paso fuera de la superficie blanca, recesivo
const INK_MUTED = "#6E767C";
const INK_SECONDARY = "#4B535A";

const ANCHO = 552;
const ALTO = 168;
const PAD_IZQ = 44;
const PAD_DER = 8;
const PAD_ARR = 10;
const PAD_ABJ = 22;

const formatoCOPCompacto = (n: number) => {
  if (n >= 1_000_000) return `$${(n / 1_000_000).toFixed(1)}M`;
  if (n >= 1_000) return `$${Math.round(n / 1000)}K`;
  return `$${n}`;
};

const formatoFechaLarga = (iso: string) =>
  new Date(iso + "T00:00:00").toLocaleDateString("es-CO", { weekday: "short", day: "numeric", month: "short" });

const nombresMes: Record<string, string> = {
  "01": "enero", "02": "febrero", "03": "marzo", "04": "abril", "05": "mayo", "06": "junio",
  "07": "julio", "08": "agosto", "09": "septiembre", "10": "octubre", "11": "noviembre", "12": "diciembre",
};

export function GraficoRendimientoTrimestral({
  dias,
  diaDestacado,
}: {
  dias: DiaRutero[];
  /** fecha YYYY-MM-DD a marcar de forma permanente, ej. el día que se acaba de hacer clic */
  diaDestacado?: string;
}) {
  const [hoverIdx, setHoverIdx] = useState<number | null>(null);
  const svgRef = useRef<SVGSVGElement>(null);
  const idxDestacado = diaDestacado ? dias.findIndex((d) => d.fecha === diaDestacado) : -1;

  const anchoUtil = ANCHO - PAD_IZQ - PAD_DER;
  const altoUtil = ALTO - PAD_ARR - PAD_ABJ;

  const maxVenta = useMemo(() => {
    const m = Math.max(...dias.map((d) => d.ventaTotal), 1);
    // redondea el techo a un número limpio para el eje
    const magnitud = Math.pow(10, Math.floor(Math.log10(m)));
    return Math.ceil(m / (magnitud / 2)) * (magnitud / 2);
  }, [dias]);

  const x = (i: number) => PAD_IZQ + (dias.length > 1 ? (i / (dias.length - 1)) * anchoUtil : 0);
  const y = (v: number) => PAD_ARR + altoUtil - (v / maxVenta) * altoUtil;

  const puntosLinea = dias.map((d, i) => `${x(i)},${y(d.ventaTotal)}`).join(" ");
  const areaPath = `M${PAD_IZQ},${y(0)} L${puntosLinea.split(" ").join(" L")} L${x(dias.length - 1)},${y(0)} Z`;

  // límites de mes: primer índice de cada mes distinto
  const limitesMes: { idx: number; mes: string }[] = [];
  let mesAnterior = "";
  dias.forEach((d, i) => {
    if (d.mes !== mesAnterior) {
      limitesMes.push({ idx: i, mes: d.mes });
      mesAnterior = d.mes;
    }
  });

  const manejarMovimiento = (e: React.PointerEvent<SVGSVGElement>) => {
    const rect = svgRef.current?.getBoundingClientRect();
    if (!rect) return;
    const xRelativo = ((e.clientX - rect.left) / rect.width) * ANCHO;
    const posicion = ((xRelativo - PAD_IZQ) / anchoUtil) * (dias.length - 1);
    const idx = Math.min(dias.length - 1, Math.max(0, Math.round(posicion)));
    setHoverIdx(idx);
  };

  const activo = hoverIdx !== null ? dias[hoverIdx] : null;
  const ticksY = [0, maxVenta / 2, maxVenta];

  return (
    <div className="relative">
      <svg
        ref={svgRef}
        viewBox={`0 0 ${ANCHO} ${ALTO}`}
        className="w-full h-auto touch-none"
        onPointerMove={manejarMovimiento}
        onPointerLeave={() => setHoverIdx(null)}
        role="img"
        aria-label="Venta diaria de la ruta a lo largo del histórico cargado"
      >
        {/* Gridlines horizontales, recesivas */}
        {ticksY.map((v) => (
          <line key={v} x1={PAD_IZQ} x2={ANCHO - PAD_DER} y1={y(v)} y2={y(v)} stroke={GRID} strokeWidth={1} />
        ))}
        {ticksY.map((v) => (
          <text key={v} x={PAD_IZQ - 6} y={y(v) + 3} textAnchor="end" fontSize={9} fill={INK_MUTED}>
            {formatoCOPCompacto(v)}
          </text>
        ))}

        {/* Límites de mes */}
        {limitesMes.map(({ idx, mes }) => (
          <g key={mes}>
            {idx > 0 && (
              <line x1={x(idx)} x2={x(idx)} y1={PAD_ARR} y2={ALTO - PAD_ABJ} stroke={GRID} strokeWidth={1} strokeDasharray="2 2" />
            )}
            <text x={x(idx) + 4} y={ALTO - 6} fontSize={9} fill={INK_MUTED} className="capitalize">
              {nombresMes[mes.slice(5)]}
            </text>
          </g>
        ))}

        {/* Área (10% opacidad) + línea (2px) */}
        <path d={areaPath} fill={HK_AQUA} opacity={0.1} stroke="none" />
        <polyline points={puntosLinea} fill="none" stroke={HK_AQUA} strokeWidth={2} strokeLinejoin="round" strokeLinecap="round" />

        {/* Marcador del último punto */}
        <circle cx={x(dias.length - 1)} cy={y(dias[dias.length - 1]?.ventaTotal ?? 0)} r={4} fill={HK_AQUA} stroke="#fff" strokeWidth={2} />

        {/* Día destacado (el que se hizo clic) — marcador permanente, no depende del hover */}
        {idxDestacado >= 0 && (
          <g>
            <line
              x1={x(idxDestacado)}
              x2={x(idxDestacado)}
              y1={PAD_ARR}
              y2={ALTO - PAD_ABJ}
              stroke={HK_RED}
              strokeWidth={1}
              strokeDasharray="3 2"
              opacity={0.6}
            />
            <circle cx={x(idxDestacado)} cy={y(dias[idxDestacado].ventaTotal)} r={6} fill={HK_RED} stroke="#fff" strokeWidth={2} />
          </g>
        )}

        {/* Crosshair */}
        {activo && hoverIdx !== null && (
          <g>
            <line x1={x(hoverIdx)} x2={x(hoverIdx)} y1={PAD_ARR} y2={ALTO - PAD_ABJ} stroke={INK_SECONDARY} strokeWidth={1} opacity={0.25} />
            <circle cx={x(hoverIdx)} cy={y(activo.ventaTotal)} r={4} fill={HK_AQUA} stroke="#fff" strokeWidth={2} />
          </g>
        )}
      </svg>

      {activo && (
        <div
          className="absolute top-0 bg-white border border-gray-200 rounded-md shadow-md px-2.5 py-2 text-xs pointer-events-none"
          style={{
            left: `${Math.min(85, Math.max(0, (x(hoverIdx!) / ANCHO) * 100))}%`,
            transform: (x(hoverIdx!) / ANCHO) * 100 > 70 ? "translateX(-100%)" : "translateX(8px)",
          }}
        >
          <div className="text-gray-500 capitalize mb-1">{formatoFechaLarga(activo.fecha)}</div>
          <div className="font-semibold text-gray-900">
            {formatoCOPCompacto(activo.ventaTotal)}
            {activo.ventaEsPromedio && activo.ventaTotal > 0 && <span className="text-gray-400 font-normal"> (prom.)</span>}
          </div>
          <div className="text-gray-500">
            {activo.puntosConVenta} de {activo.puntosProgramados} puntos con venta
          </div>
        </div>
      )}
    </div>
  );
}
