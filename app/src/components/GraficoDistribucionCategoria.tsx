import { useState } from "react";

// Orden fijo de color por categoría: una categoría conserva SIEMPRE su hue,
// sin importar en qué puesto quede para esta tienda puntual -- si el color
// siguiera al ranking, comparar dos tiendas entre sí sería engañoso.
//
// Los hues salen de la marca real que domina cada categoría (>=90% de la
// venta de esa categoría es de esa marca, ver conteo real antes de fijarlos)
// -- no son un color arbitrario, buscan que el vendedor reconozca el envase
// de un vistazo:
//   MONTAJE      -> Pattex  (100% Pattex): amarillo #FFD500, tomado a pixel
//                   exacto del logo oficial (Wikimedia Commons).
//   SELLADORES   -> Sista   (~90% Sista): aguamarina #009D98, tomado del
//                   CSS del sitio oficial sista-selladores.com (Henkel).
//   INSTANTANEOS -> Loctite (100% Loctite): rojo -- se reusa el mismo
//                   --color-brand-red de la app (#E1000F), que ya es un
//                   rojo Henkel/Loctite (el SVG oficial de Loctite en
//                   Wikimedia Commons literalmente declara fill:red).
//   REPARADORES  -> Loctite tambien (100%): incompatible compartir el mismo
//                   rojo que Instantaneos (quedarian dos arcos identicos),
//                   asi que se usa un rojo mas oscuro/vinotinto de la misma
//                   familia -- sigue leyendose "Loctite" sin confundirse.
// PVC/PVA/CONTACTO quedan fuera de este mapeo (buscar su color de marca
// real -- Tangit -- no dio una fuente confiable) y caen en el gris "Otros".
const COLOR_CATEGORIA: Record<string, string> = {
  MONTAJE: "#FFD500",
  SELLADORES: "#009D98",
  INSTANTANEOS: "#E1000F",
  REPARADORES: "#7A1B26",
};
const COLOR_OTROS = "#9CA3AF";
const SUPERFICIE = "#FFFFFF";

const ANCHO = 150;
const RADIO = 62;
const GROSOR = 26; // dona, no pastel: el hueco central carga el total

const formatoCOPCompacto = (n: number) => {
  if (n >= 1_000_000_000) return `$${(n / 1_000_000_000).toFixed(1)}B`;
  if (n >= 1_000_000) return `$${(n / 1_000_000).toFixed(1)}M`;
  if (n >= 1_000) return `$${Math.round(n / 1000)}K`;
  return `$${Math.round(n)}`;
};

// PVC/PVA son siglas: capitalizarlas daría "Pvc". Los nombres de 3 letras
// o menos se dejan en mayúscula; el resto va capitalizado normal.
const nombreCategoria = (c: string) => (c.length <= 3 ? c.toUpperCase() : c.charAt(0) + c.slice(1).toLowerCase());

const arco = (cx: number, cy: number, inicio: number, fin: number) => {
  const rExt = RADIO;
  const rInt = RADIO - GROSOR;
  const p = (r: number, a: number) => [cx + r * Math.cos(a), cy + r * Math.sin(a)];
  const [x1, y1] = p(rExt, inicio);
  const [x2, y2] = p(rExt, fin);
  const [x3, y3] = p(rInt, fin);
  const [x4, y4] = p(rInt, inicio);
  const largo = fin - inicio > Math.PI ? 1 : 0;
  return `M${x1},${y1} A${rExt},${rExt} 0 ${largo} 1 ${x2},${y2} L${x3},${y3} A${rInt},${rInt} 0 ${largo} 0 ${x4},${y4} Z`;
};

/** Distribución de la venta histórica de una tienda por categoría de
 * producto. Dona en vez de pastel para que el hueco cargue el total, y
 * limitada a 4 hues + "Otros": más clases de color se vuelven
 * indistinguibles y la cola de categorías chicas no aporta lectura. */
export function GraficoDistribucionCategoria({
  distribucion,
  etiquetaCentro = "venta histórica",
}: {
  distribucion: { categoria: string; valor: number }[];
  etiquetaCentro?: string;
}) {
  const [hoverIdx, setHoverIdx] = useState<number | null>(null);

  if (distribucion.length === 0) {
    return <div className="text-xs text-gray-400 text-center py-6">Sin venta atribuible para repartir por categoría.</div>;
  }

  // Las categorías sin hue propio se suman en un solo "Otros" gris en vez de
  // inventarles un color nuevo (un 5º hue generado no se distingue de los
  // otros bajo daltonismo).
  const conHue = distribucion.filter((d) => COLOR_CATEGORIA[d.categoria]);
  const sinHue = distribucion.filter((d) => !COLOR_CATEGORIA[d.categoria]);
  // Si la cola es UNA sola categoría, se muestra con su nombre real: llamarla
  // "Otros" no agruparía nada y solo esconde el dato (obligaba a preguntar
  // qué había adentro). Se agrupa recién desde dos.
  const cola =
    sinHue.length === 1
      ? [{ categoria: sinHue[0].categoria, valor: sinHue[0].valor, color: COLOR_OTROS, detalle: null as string | null }]
      : sinHue.length > 1
        ? [
            {
              categoria: "Otros",
              valor: sinHue.reduce((acc, d) => acc + d.valor, 0),
              color: COLOR_OTROS,
              detalle: sinHue.map((d) => nombreCategoria(d.categoria)).join(", "),
            },
          ]
        : [];
  const segmentos = [
    ...conHue.map((d) => ({ ...d, color: COLOR_CATEGORIA[d.categoria], detalle: null as string | null })),
    ...cola,
  ].sort((a, b) => b.valor - a.valor);

  const total = segmentos.reduce((acc, s) => acc + s.valor, 0);
  const cx = ANCHO / 2;
  const cy = ANCHO / 2;

  // 2px de superficie separando segmentos -- el hueco es lo que los separa,
  // no un borde dibujado encima.
  const huecoRad = total > 0 ? (2 / RADIO) : 0;
  let angulo = -Math.PI / 2;
  const arcos = segmentos.map((s) => {
    const barrido = (s.valor / total) * Math.PI * 2;
    const inicio = angulo;
    const fin = angulo + barrido;
    angulo = fin;
    // Un segmento que ocupa el 100% no se recorta: quedaría un tajo falso.
    const recorte = segmentos.length > 1 ? huecoRad / 2 : 0;
    return { ...s, d: arco(cx, cy, inicio + recorte, Math.max(inicio + recorte, fin - recorte)) };
  });

  const activo = hoverIdx !== null ? arcos[hoverIdx] : null;

  return (
    <div>
      <div className="flex items-center gap-4">
        <svg
          viewBox={`0 0 ${ANCHO} ${ANCHO}`}
          className="w-[150px] h-[150px] shrink-0"
          role="img"
          aria-label="Distribución de la venta por categoría de producto"
        >
          {arcos.map((a, i) => (
            <path
              key={a.categoria}
              d={a.d}
              fill={a.color}
              stroke={SUPERFICIE}
              strokeWidth={0.5}
              opacity={hoverIdx === null || hoverIdx === i ? 1 : 0.35}
              onPointerEnter={() => setHoverIdx(i)}
              onPointerLeave={() => setHoverIdx(null)}
              className="cursor-default transition-opacity"
            />
          ))}
          <text x={cx} y={cy - 2} textAnchor="middle" fontSize={15} fontWeight={700} fill="#2B3034">
            {formatoCOPCompacto(activo ? activo.valor : total)}
          </text>
          <text x={cx} y={cy + 12} textAnchor="middle" fontSize={8} fill="#6E767C">
            {activo ? `${Math.round((activo.valor / total) * 100)}% del total` : etiquetaCentro}
          </text>
        </svg>

        {/* Leyenda: la identidad nunca queda solo en el color. */}
        <div className="flex flex-col gap-1.5 min-w-0 flex-1">
          {arcos.map((a, i) => (
            <div
              key={a.categoria}
              className="flex items-baseline gap-2 text-xs min-w-0"
              onPointerEnter={() => setHoverIdx(i)}
              onPointerLeave={() => setHoverIdx(null)}
            >
              <span className="w-2.5 h-2.5 rounded-sm shrink-0 translate-y-0.5" style={{ backgroundColor: a.color }} />
              <span className={`truncate ${hoverIdx === i ? "text-gray-900 font-medium" : "text-gray-600"}`} title={a.detalle ?? undefined}>
                <span>{nombreCategoria(a.categoria)}</span>
                {a.detalle && <span className="text-gray-400"> ({a.detalle})</span>}
              </span>
              <span className="ml-auto shrink-0 text-gray-400">{Math.round((a.valor / total) * 100)}%</span>
              <span className="shrink-0 text-gray-800 font-medium w-14 text-right">{formatoCOPCompacto(a.valor)}</span>
            </div>
          ))}
        </div>
      </div>

    </div>
  );
}
