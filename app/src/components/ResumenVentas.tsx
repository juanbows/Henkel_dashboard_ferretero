import { useEffect, useMemo, useState } from "react";
import { ArrowDownRight, ArrowUpRight, ChevronRight, Info } from "lucide-react";
import { fetchPanoramaVentas, type PanoramaVentas, type RutaResumen } from "../api";
import { MESES_DISPONIBLES } from "../data/datosEjemplo";
import { TODAS_LAS_REGIONALES, etiquetaRegional, ordenarRegionales } from "../data/regionales";
import { GraficoVentaMensualRegional } from "./GraficoVentaMensualRegional";
import { AvisoError, Esqueleto } from "./ui";

const formatoCOP = (n: number) => `$${Math.round(n).toLocaleString("es-CO")}`;
const formatoCOPCompacto = (n: number) => {
  if (Math.abs(n) >= 1_000_000_000) return `$${(n / 1_000_000_000).toFixed(2)} MM`;
  if (Math.abs(n) >= 1_000_000) return `$${(n / 1_000_000).toFixed(1)} M`;
  if (Math.abs(n) >= 1_000) return `$${Math.round(n / 1000)} K`;
  return `$${Math.round(n)}`;
};
const formatoFechaCorta = (iso: string) =>
  new Date(iso + "T00:00:00").toLocaleDateString("es-CO", { day: "numeric", month: "short", year: "numeric" });

// Variación con dirección explícita (flecha + signo), no solo color.
function Variacion({ pct, pequeña = false }: { pct: number | null; pequeña?: boolean }) {
  if (pct === null || !isFinite(pct)) return <span className="text-gray-300">—</span>;
  const sube = pct >= 0;
  const Icono = sube ? ArrowUpRight : ArrowDownRight;
  return (
    <span
      className={`inline-flex items-center gap-0.5 font-semibold ${sube ? "text-positive" : "text-negative"} ${pequeña ? "text-xs" : "text-sm"}`}
    >
      <Icono size={pequeña ? 12 : 14} />
      {sube ? "+" : ""}
      {pct.toLocaleString("es-CO", { maximumFractionDigits: 1 })}%
    </span>
  );
}

function Tile({ etiqueta, valor, pie }: { etiqueta: string; valor: React.ReactNode; pie?: React.ReactNode }) {
  return (
    <div className="bg-white border border-gray-200 rounded-2xl p-5 shadow-[0_1px_2px_rgba(16,24,40,0.05)] transition-shadow hover:shadow-md">
      <div className="text-xs font-medium text-gray-500">{etiqueta}</div>
      <div className="brand-font cifra text-[28px] leading-tight font-bold text-text-body mt-1">{valor}</div>
      {pie && <div className="text-xs text-gray-500 mt-1.5 flex items-center gap-1.5 flex-wrap">{pie}</div>}
    </div>
  );
}

export function ResumenVentas({
  mes,
  onCambiarMes,
  regional,
  onCambiarRegional,
  rutas,
  onElegirRuta,
}: {
  mes: string;
  onCambiarMes: (mes: string) => void;
  regional: string;
  onCambiarRegional: (regional: string) => void;
  rutas: RutaResumen[];
  onElegirRuta: (codigoRuta: string) => void;
}) {
  const [panorama, setPanorama] = useState<PanoramaVentas | null>(null);
  const [cargando, setCargando] = useState(false);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    let cancelado = false;
    setCargando(true);
    setError(null);
    fetchPanoramaVentas(mes, regional || undefined)
      .then((p) => {
        if (!cancelado) setPanorama(p);
      })
      .catch((e) => {
        if (!cancelado) setError(e.message);
      })
      .finally(() => {
        if (!cancelado) setCargando(false);
      });
    return () => {
      cancelado = true;
    };
  }, [mes, regional]);

  const regionales = useMemo(() => ordenarRegionales(rutas.map((r) => r.regional).filter((r): r is string => !!r)), [rutas]);
  const mesesElegibles = useMemo(() => new Set(MESES_DISPONIBLES.map((m) => m.valor)), []);

  const rutasConVentaHistorica = panorama?.rutas.filter((r) => r.ultimaVenta) ?? [];
  const rutasSinVentaNunca = panorama?.rutas.filter((r) => !r.ultimaVenta) ?? [];
  const maxValorRuta = Math.max(1, ...rutasConVentaHistorica.map((r) => r.valorMes));
  const sinDatosConHistoria = rutasConVentaHistorica.filter((r) => !r.conDatos);

  return (
    <section className="space-y-5">
      <header className="border-b border-gray-200 pb-5 flex items-end justify-between gap-4 flex-wrap">
        <div>
          <h1 className="brand-font text-2xl font-bold text-text-body">Ventas · {etiquetaRegional(regional)}</h1>
        </div>
        {/* Filtros: una fila, arriba de todo lo que filtran */}
        <div className="flex gap-2">
          <select
            value={regional}
            onChange={(e) => onCambiarRegional(e.target.value)}
            className="select-hk rounded-lg border border-gray-300 pl-3 pr-9 py-2 text-sm text-text-body bg-white outline-none shadow-sm transition-colors hover:border-gray-400 focus:border-brand-aqua focus:ring-2 focus:ring-brand-aqua/20"
            aria-label="Regional"
          >
            <option value={TODAS_LAS_REGIONALES}>{etiquetaRegional(TODAS_LAS_REGIONALES)}</option>
            {regionales.map((r) => (
              <option key={r} value={r}>
                {etiquetaRegional(r)}
              </option>
            ))}
          </select>
          <select
            value={mes}
            onChange={(e) => onCambiarMes(e.target.value)}
            className="select-hk rounded-lg border border-gray-300 pl-3 pr-9 py-2 text-sm text-text-body bg-white outline-none shadow-sm transition-colors hover:border-gray-400 focus:border-brand-aqua focus:ring-2 focus:ring-brand-aqua/20 capitalize"
            aria-label="Mes"
          >
            {MESES_DISPONIBLES.map((m) => (
              <option key={m.valor} value={m.valor} className="capitalize">
                {m.etiqueta}
              </option>
            ))}
          </select>
        </div>
      </header>

      {error && <AvisoError compacto />}
      {!panorama && cargando && (
        <div className="space-y-5" aria-label="Cargando ventas">
          <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
            {Array.from({ length: 4 }, (_, i) => (
              <div key={i} className="bg-white border border-gray-200 rounded-2xl p-5 shadow-sm">
                <Esqueleto className="h-3 w-24" />
                <Esqueleto className="h-7 w-32 mt-3" />
                <Esqueleto className="h-3 w-40 mt-3" />
              </div>
            ))}
          </div>
          <div className="bg-white border border-gray-200 rounded-2xl p-5 shadow-sm">
            <Esqueleto className="h-4 w-56" />
            <div className="mt-6 flex items-end gap-6 h-44 px-4">
              {[70, 55, 50, 40, 58, 64, 52, 50, 38, 45, 60, 66].map((alto, i) => (
                <div key={i} className="flex-1 flex items-end h-full">
                  <span className="esqueleto w-full" style={{ height: `${alto}%` }} />
                </div>
              ))}
            </div>
          </div>
        </div>
      )}

      {panorama && (
        <div className={`space-y-5 transition-opacity animar-aparecer ${cargando ? "opacity-60" : ""}`}>
          {/* KPI row */}
          <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
            <Tile
              etiqueta="Venta del mes"
              valor={panorama.rutasConDatos ? formatoCOPCompacto(panorama.totalMes) : "Sin datos"}
              pie={
                panorama.rutasConDatos ? (
                  <>
                    <Variacion pct={panorama.tendenciaPct} pequeña />
                    <span>vs. mes anterior, mismas rutas</span>
                  </>
                ) : (
                  <span>Ningún distribuidor ha enviado venta de este mes</span>
                )
              }
            />
            <Tile
              etiqueta="Tiendas con venta"
              valor={panorama.tiendasConVenta.toLocaleString("es-CO")}
              pie={<span>compraron al menos una vez en el mes</span>}
            />
            <Tile
              etiqueta="% de tiendas con venta"
              valor={
                panorama.pctTiendasConVenta === null || !panorama.rutasConDatos
                  ? "—"
                  : `${panorama.pctTiendasConVenta.toLocaleString("es-CO", { maximumFractionDigits: 1 })}%`
              }
              pie={
                !panorama.tiendasRutero ? (
                  <span>sin rutero cargado este mes</span>
                ) : !panorama.rutasConDatos ? (
                  <span>sin venta cargada este mes</span>
                ) : (
                  <span>
                    {panorama.tiendasRuteroConVenta.toLocaleString("es-CO")} de {panorama.tiendasRutero.toLocaleString("es-CO")} tiendas del rutero compraron
                  </span>
                )
              }
            />
            <Tile
              etiqueta="Rutas con datos este mes"
              valor={`${panorama.rutasConDatos} de ${rutasConVentaHistorica.length}`}
              pie={
                sinDatosConHistoria.length ? (
                  <span title={sinDatosConHistoria.map((r) => `${r.codigo_ruta}: datos hasta ${r.ultimaVenta}`).join("\n")}>
                    Faltan {sinDatosConHistoria.map((r) => r.codigo_ruta).join(", ")}
                  </span>
                ) : (
                  <span>todas las rutas con venta están al día</span>
                )
              }
            />
          </div>

          {/* Tendencia */}
          <div className="bg-white border border-gray-200 rounded-2xl p-5 shadow-sm">
            <div className="flex items-baseline justify-between mb-2">
              <h2 className="text-sm font-semibold text-text-body">Venta real por mes · últimos 12 meses</h2>
              <span className="text-xs text-gray-400">Los meses “parcial” aún no tienen el archivo de todos los distribuidores</span>
            </div>
            <GraficoVentaMensualRegional
              serie={panorama.serieMensual}
              totalRutas={rutasConVentaHistorica.length}
              mesSeleccionado={mes}
              mesesElegibles={mesesElegibles}
              onElegirMes={onCambiarMes}
            />
          </div>

          {/* Desglose por ruta */}
          <div className="bg-white border border-gray-200 rounded-2xl overflow-hidden shadow-sm">
            <div className="px-5 pt-4 pb-2 flex items-baseline justify-between">
              <h2 className="text-sm font-semibold text-text-body">Por ruta</h2>
              <span className="text-xs text-gray-400">Clic en una ruta para ver sus tiendas abajo</span>
            </div>
            <div className="overflow-x-auto">
              <table className="w-full text-left text-sm">
                <thead className="text-xs uppercase tracking-wider text-gray-400 border-b border-gray-100">
                  <tr>
                    <th className="px-5 py-2 font-medium">Ruta</th>
                    {!regional && <th className="px-3 py-2 font-medium">Regional</th>}
                    <th className="px-3 py-2 font-medium">Distribuidor</th>
                    <th className="px-3 py-2 font-medium w-[32%]">Venta del mes</th>
                    <th className="px-3 py-2 font-medium text-right">vs. mes ant.</th>
                    <th className="px-3 py-2 font-medium text-right">Tiendas con venta</th>
                    <th className="px-3 py-2 font-medium text-right">PDV en rutero</th>
                    <th className="px-5 py-2 font-medium" />
                  </tr>
                </thead>
                <tbody>
                  {rutasConVentaHistorica.map((r) => {
                    const pct =
                      r.conDatos && r.conDatosMesAnterior && r.valorMesAnterior
                        ? ((r.valorMes - r.valorMesAnterior) / r.valorMesAnterior) * 100
                        : null;
                    return (
                      <tr
                        key={r.codigo_ruta}
                        onClick={() => onElegirRuta(r.codigo_ruta)}
                        className="border-b border-gray-50 hover:bg-gray-50 cursor-pointer group"
                      >
                        <td className="px-5 py-2.5 font-semibold text-text-body whitespace-nowrap">{r.codigo_ruta}</td>
                        {!regional && <td className="px-3 py-2.5 text-gray-500 whitespace-nowrap">{etiquetaRegional(r.regional)}</td>}
                        <td className="px-3 py-2.5 text-gray-500 whitespace-nowrap">{r.distribuidores ?? "—"}</td>
                        <td className="px-3 py-2.5">
                          {r.conDatos ? (
                            <div className="flex items-center gap-3">
                              <div className="flex-1 h-2 bg-gray-100 rounded-full overflow-hidden min-w-[60px]">
                                <div
                                  className="h-full bg-brand-aqua rounded-full"
                                  style={{ width: `${Math.max(2, (Math.max(r.valorMes, 0) / maxValorRuta) * 100)}%` }}
                                />
                              </div>
                              <span className="font-semibold text-gray-900 tabular-nums whitespace-nowrap w-28 text-right">
                                {formatoCOP(r.valorMes)}
                              </span>
                            </div>
                          ) : (
                            <span className="text-xs text-gray-500 inline-flex items-center gap-1.5 rounded-full bg-gray-100 px-2.5 py-1">
                              <Info size={12} /> Sin datos aún · venta cargada hasta {r.ultimaVenta ? formatoFechaCorta(r.ultimaVenta) : "—"}
                            </span>
                          )}
                        </td>
                        <td className="px-3 py-2.5 text-right">
                          <Variacion pct={pct} pequeña />
                        </td>
                        <td className="px-3 py-2.5 text-right tabular-nums text-gray-700">
                          {r.conDatos ? r.clientesConVenta.toLocaleString("es-CO") : "—"}
                        </td>
                        <td className="px-3 py-2.5 text-right tabular-nums text-gray-500">
                          {r.pdv_rutero ? r.pdv_rutero.toLocaleString("es-CO") : "sin rutero"}
                        </td>
                        <td className="px-5 py-2.5 text-gray-300 group-hover:text-brand-aqua">
                          <ChevronRight size={16} />
                        </td>
                      </tr>
                    );
                  })}
                </tbody>
              </table>
            </div>
            {rutasSinVentaNunca.length > 0 && (
              <div className="px-5 py-3 text-xs text-gray-400 border-t border-gray-100">
                Sin consolidado de venta todavía: {rutasSinVentaNunca.map((r) => r.codigo_ruta).join(", ")} (tienen rutero, pero ningún
                distribuidor de su zona ha enviado sell-out).
              </div>
            )}
          </div>
        </div>
      )}
    </section>
  );
}
