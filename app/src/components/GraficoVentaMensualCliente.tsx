import { useMemo, useRef, useState } from "react";

const HK_AQUA = "#005FBE";
const GRID = "#E4E7E8"; // un paso fuera de la superficie blanca, recesivo
const INK_MUTED = "#6E767C";
const INK_SECONDARY = "#4B535A";

const ANCHO = 460;
const ALTO = 140;
const PAD_IZQ = 44;
const PAD_DER = 8;
const PAD_ARR = 10;
const PAD_ABJ = 20;

const formatoCOPCompacto = (n: number) => {
  if (n >= 1_000_000) return `$${(n / 1_000_000).toFixed(1)}M`;
  if (n >= 1_000) return `$${Math.round(n / 1000)}K`;
  return `$${Math.round(n)}`;
};

const nombresMesCorto: Record<string, string> = {
  "01": "ene", "02": "feb", "03": "mar", "04": "abr", "05": "may", "06": "jun",
  "07": "jul", "08": "ago", "09": "sep", "10": "oct", "11": "nov", "12": "dic",
};

const formatoMesLargo = (mes: string) => {
  const [anio, m] = mes.split("-");
  return `${nombresMesCorto[m]} ${anio}`;
};

/** Venta mensual real de un solo cliente — mismo lenguaje visual que
 * GraficoRendimientoTrimestral (línea + área, crosshair, un solo hue) pero a
 * granularidad de mes, para el drill-down por tienda de "Ventas por ruta". */
export function GraficoVentaMensualCliente({ serie }: { serie: { mes: string; valor_total: number }[] }) {
  const [hoverIdx, setHoverIdx] = useState<number | null>(null);
  const svgRef = useRef<SVGSVGElement>(null);

  const anchoUtil = ANCHO - PAD_IZQ - PAD_DER;
  const altoUtil = ALTO - PAD_ARR - PAD_ABJ;

  const maxValor = useMemo(() => {
    const m = Math.max(...serie.map((d) => d.valor_total), 1);
    const magnitud = Math.pow(10, Math.floor(Math.log10(m)));
    return Math.ceil(m / (magnitud / 2)) * (magnitud / 2);
  }, [serie]);

  const x = (i: number) => PAD_IZQ + (serie.length > 1 ? (i / (serie.length - 1)) * anchoUtil : anchoUtil / 2);
  const y = (v: number) => PAD_ARR + altoUtil - (v / maxValor) * altoUtil;

  if (serie.length === 0) {
    return <div className="text-xs text-gray-400 text-center py-8">Sin historial de venta mensual para esta tienda.</div>;
  }

  const puntosLinea = serie.map((d, i) => `${x(i)},${y(d.valor_total)}`).join(" ");
  const areaPath = `M${PAD_IZQ},${y(0)} L${puntosLinea.split(" ").join(" L")} L${x(serie.length - 1)},${y(0)} Z`;
  const ticksY = [0, maxValor / 2, maxValor];

  const manejarMovimiento = (e: React.PointerEvent<SVGSVGElement>) => {
    const rect = svgRef.current?.getBoundingClientRect();
    if (!rect) return;
    const xRelativo = ((e.clientX - rect.left) / rect.width) * ANCHO;
    const posicion = serie.length > 1 ? ((xRelativo - PAD_IZQ) / anchoUtil) * (serie.length - 1) : 0;
    setHoverIdx(Math.min(serie.length - 1, Math.max(0, Math.round(posicion))));
  };

  const activo = hoverIdx !== null ? serie[hoverIdx] : null;

  return (
    <div className="relative">
      <svg
        ref={svgRef}
        viewBox={`0 0 ${ANCHO} ${ALTO}`}
        className="w-full h-auto touch-none"
        onPointerMove={manejarMovimiento}
        onPointerLeave={() => setHoverIdx(null)}
        role="img"
        aria-label="Venta mensual real de esta tienda"
      >
        {ticksY.map((v) => (
          <line key={v} x1={PAD_IZQ} x2={ANCHO - PAD_DER} y1={y(v)} y2={y(v)} stroke={GRID} strokeWidth={1} />
        ))}
        {ticksY.map((v) => (
          <text key={v} x={PAD_IZQ - 6} y={y(v) + 3} textAnchor="end" fontSize={9} fill={INK_MUTED}>
            {formatoCOPCompacto(v)}
          </text>
        ))}

        {serie.map((d, i) => (
          <text key={d.mes} x={x(i)} y={ALTO - 5} textAnchor="middle" fontSize={9} fill={INK_MUTED}>
            {formatoMesLargo(d.mes).split(" ")[0]}
          </text>
        ))}

        <path d={areaPath} fill={HK_AQUA} opacity={0.1} stroke="none" />
        <polyline points={puntosLinea} fill="none" stroke={HK_AQUA} strokeWidth={2} strokeLinejoin="round" strokeLinecap="round" />

        {serie.map((d, i) => (
          <circle key={d.mes} cx={x(i)} cy={y(d.valor_total)} r={3} fill={HK_AQUA} stroke="#fff" strokeWidth={1.5} />
        ))}

        {activo && hoverIdx !== null && (
          <line x1={x(hoverIdx)} x2={x(hoverIdx)} y1={PAD_ARR} y2={ALTO - PAD_ABJ} stroke={INK_SECONDARY} strokeWidth={1} opacity={0.25} />
        )}
      </svg>

      {activo && (
        <div
          className="absolute top-0 bg-white border border-gray-200 rounded-md shadow-md px-2.5 py-2 text-xs pointer-events-none"
          style={{
            left: `${Math.min(80, Math.max(0, (x(hoverIdx!) / ANCHO) * 100))}%`,
            transform: (x(hoverIdx!) / ANCHO) * 100 > 65 ? "translateX(-100%)" : "translateX(8px)",
          }}
        >
          <div className="text-gray-500 capitalize mb-1">{formatoMesLargo(activo.mes)}</div>
          <div className="font-semibold text-gray-900">{formatoCOPCompacto(activo.valor_total)}</div>
        </div>
      )}
    </div>
  );
}
