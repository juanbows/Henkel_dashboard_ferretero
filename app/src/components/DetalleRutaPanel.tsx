import { Fragment, useState } from "react";
import { X, ChevronRight, ChevronDown, MapPin, TrendingUp, TrendingDown, LineChart } from "lucide-react";
import { ruteroMensualEjemplo, rendimientoTrimestralEjemplo } from "../data/datosEjemplo";
import { GraficoRendimientoTrimestral } from "./GraficoRendimientoTrimestral";

const formatoCOP = (n: number) => `$${n.toLocaleString("es-CO")}`;

const formatoDistancia = (metros: number) => (metros >= 1000 ? `${(metros / 1000).toFixed(1)} km` : `${metros} m`);

const formatoDuracion = (segundos: number) => {
  const min = Math.round(segundos / 60);
  return min < 1 ? "<1 min" : `${min} min`;
};

const formatoFechaCorta = (iso: string) => {
  const f = new Date(iso + "T00:00:00");
  return f.toLocaleDateString("es-CO", { day: "numeric", month: "short" });
};

const nombresDia = ["dom", "lun", "mar", "mié", "jue", "vie", "sáb"];

export function DetalleRutaPanel({
  esf,
  onCerrar,
  onDiaSeleccionado,
}: {
  esf: string;
  onCerrar: () => void;
  onDiaSeleccionado: (fecha: string | null) => void;
}) {
  const dias = ruteroMensualEjemplo[esf as keyof typeof ruteroMensualEjemplo] ?? [];
  const trimestre = rendimientoTrimestralEjemplo[esf as keyof typeof rendimientoTrimestralEjemplo] ?? [];
  const [diaExpandido, setDiaExpandidoState] = useState<string | null>(null);

  const setDiaExpandido = (fecha: string | null) => {
    setDiaExpandidoState(fecha);
    onDiaSeleccionado(fecha);
  };

  const totalProgramados = dias.reduce((acc, d) => acc + d.puntosProgramados, 0);
  const totalConVenta = dias.reduce((acc, d) => acc + d.puntosConVenta, 0);
  const totalVenta = dias.reduce((acc, d) => acc + d.ventaTotal, 0);

  return (
    <div className="w-[38rem] bg-white border-l border-gray-200 shadow-lg shrink-0 flex flex-col z-10">
      <div className="p-3 border-b border-gray-100 flex items-start justify-between">
        <div>
          <div className="flex items-center gap-2">
            <h3 className="brand-font font-bold text-lg">{esf}</h3>
            <span className="text-[10px] uppercase font-bold tracking-wider bg-gray-100 text-gray-500 px-1.5 py-0.5 rounded">
              ejemplo
            </span>
          </div>
          <p className="text-sm text-gray-500">Rutero de julio 2026, día a día</p>
        </div>
        <button onClick={onCerrar} className="text-gray-400 hover:text-gray-700 shrink-0">
          <X size={18} />
        </button>
      </div>

      <div className="flex-1 min-h-0 overflow-y-auto">
        <div className="grid grid-cols-3 gap-2 p-3 border-b border-gray-100">
          <div className="bg-gray-50 rounded-lg p-2">
            <div className="text-[10px] uppercase text-gray-400 font-semibold">Programados</div>
            <div className="brand-font font-bold text-lg">{totalProgramados}</div>
          </div>
          <div className="bg-gray-50 rounded-lg p-2">
            <div className="text-[10px] uppercase text-gray-400 font-semibold">Con venta</div>
            <div className="brand-font font-bold text-lg">{totalConVenta}</div>
          </div>
          <div className="bg-gray-50 rounded-lg p-2">
            <div className="text-[10px] uppercase text-gray-400 font-semibold">Venta del mes</div>
            <div className="brand-font font-bold text-base">{formatoCOP(totalVenta)}</div>
          </div>
        </div>

        <table className="w-full text-xs">
          <thead className="sticky top-0 bg-white border-b border-gray-100 text-gray-400 z-10 shadow-[0_1px_0_0_rgba(0,0,0,0.03)]">
            <tr>
              <th className="text-left font-semibold uppercase tracking-wider px-4 py-2">Día</th>
              <th className="text-right font-semibold uppercase tracking-wider px-2 py-2">Progr.</th>
              <th className="text-right font-semibold uppercase tracking-wider px-2 py-2">Con venta</th>
              <th className="text-right font-semibold uppercase tracking-wider px-2 py-2">Venta total</th>
              <th className="text-right font-semibold uppercase tracking-wider px-4 py-2">Prom./punto</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-gray-50">
            {dias.map((d) => {
              const fecha = new Date(d.fecha + "T00:00:00");
              const promedio = d.puntosConVenta > 0 ? d.ventaTotal / d.puntosConVenta : 0;
              const expandido = diaExpandido === d.fecha;
              const idxEnTrimestre = trimestre.findIndex((t) => t.fecha === d.fecha);
              const ultimasVeces = idxEnTrimestre > 0 ? trimestre.slice(Math.max(0, idxEnTrimestre - 5), idxEnTrimestre) : [];
              const promedioUltimasVeces = ultimasVeces.length
                ? ultimasVeces.reduce((acc, t) => acc + t.ventaTotal, 0) / ultimasVeces.length
                : 0;
              const variacionVsPromedio =
                promedioUltimasVeces > 0 ? ((d.ventaTotal - promedioUltimasVeces) / promedioUltimasVeces) * 100 : 0;

              return (
                <Fragment key={d.fecha}>
                  <tr
                    onClick={() => setDiaExpandido(expandido ? null : d.fecha)}
                    className={`cursor-pointer hover:bg-gray-50/80 ${expandido ? "bg-brand-aqua/5" : ""}`}
                  >
                    <td className="px-4 py-2 text-gray-700 flex items-center gap-1">
                      {expandido ? <ChevronDown size={12} className="text-gray-400" /> : <ChevronRight size={12} className="text-gray-400" />}
                      {nombresDia[fecha.getDay()]} {fecha.getDate()}
                    </td>
                    <td className="px-2 py-2 text-right text-gray-600">{d.puntosProgramados}</td>
                    <td className="px-2 py-2 text-right text-gray-600">{d.puntosConVenta}</td>
                    <td className="px-2 py-2 text-right text-gray-900 font-medium">{formatoCOP(d.ventaTotal)}</td>
                    <td className="px-4 py-2 text-right text-gray-600">
                      {d.puntosConVenta > 0 ? formatoCOP(Math.round(promedio)) : "—"}
                    </td>
                  </tr>
                  {expandido && (
                    <tr>
                      <td colSpan={5} className="bg-gray-50/70 px-4 py-3">
                        {/* Rendimiento de la ruta vs. las últimas veces que se hizo, con este día marcado */}
                        <div className="flex items-center justify-between mb-2">
                          <div className="flex items-center gap-1.5 text-[11px] font-semibold uppercase tracking-wider text-gray-400">
                            <LineChart size={12} />
                            Rendimiento de {esf} vs. últimas veces
                          </div>
                          {promedioUltimasVeces > 0 && (
                            <div className={`flex items-center gap-1 text-[11px] font-medium ${variacionVsPromedio >= 0 ? "text-brand-green" : "text-brand-red"}`}>
                              {variacionVsPromedio >= 0 ? <TrendingUp size={11} /> : <TrendingDown size={11} />}
                              {variacionVsPromedio > 0 ? "+" : ""}
                              {variacionVsPromedio.toFixed(0)}% vs. promedio de las últimas {ultimasVeces.length} veces
                            </div>
                          )}
                        </div>
                        <div className="bg-white rounded-lg border border-gray-100 p-2 mb-2">
                          <GraficoRendimientoTrimestral dias={trimestre} diaDestacado={d.fecha} />
                        </div>

                        {ultimasVeces.length > 0 && (
                          <div className="flex gap-1.5 mb-3 overflow-x-auto pb-1">
                            {ultimasVeces.map((u) => (
                              <div key={u.fecha} className="shrink-0 bg-white border border-gray-100 rounded-md px-2 py-1.5 text-center min-w-[4.5rem]">
                                <div className="text-[10px] text-gray-400">{formatoFechaCorta(u.fecha)}</div>
                                <div className="text-[11px] font-medium text-gray-700">{formatoCOP(u.ventaTotal)}</div>
                              </div>
                            ))}
                            <div className="shrink-0 bg-brand-aqua/5 border border-brand-aqua/20 rounded-md px-2 py-1.5 text-center min-w-[4.5rem]">
                              <div className="text-[10px] text-brand-aqua font-medium">{formatoFechaCorta(d.fecha)} (hoy)</div>
                              <div className="text-[11px] font-semibold text-gray-800">{formatoCOP(d.ventaTotal)}</div>
                            </div>
                          </div>
                        )}

                        <div className="flex items-center gap-1.5 text-[11px] font-semibold uppercase tracking-wider text-gray-400 mb-2">
                          <MapPin size={12} />
                          Detalle de paradas — {d.paradas.length} puntos
                        </div>
                        <div className="max-h-72 overflow-y-auto rounded border border-gray-100">
                          <table className="w-full text-xs border-collapse">
                            <thead className="sticky top-0 bg-gray-50 text-gray-400">
                              <tr>
                                <th className="text-left font-semibold uppercase tracking-wider px-2.5 py-1.5">PDV</th>
                                <th className="text-right font-semibold uppercase tracking-wider px-2 py-1.5">Distancia</th>
                                <th className="text-right font-semibold uppercase tracking-wider px-2 py-1.5">Fecha últ. visita</th>
                                <th className="text-right font-semibold uppercase tracking-wider px-2 py-1.5">Fecha últ. venta</th>
                                <th className="text-right font-semibold uppercase tracking-wider px-2.5 py-1.5">Valor últ. venta</th>
                              </tr>
                            </thead>
                            <tbody className="divide-y divide-gray-50">
                              {d.paradas.map((p) => (
                                <tr key={p.orden} className="bg-white text-gray-600">
                                  <td className="px-2.5 py-1.5 whitespace-nowrap">
                                    <span className="text-gray-400 font-mono w-5 inline-block text-right mr-1.5">{p.orden}</span>
                                    <span className="text-gray-800 font-medium">{p.nombre}</span>
                                  </td>
                                  <td className="px-2 py-1.5 text-right text-gray-400 whitespace-nowrap">
                                    {p.distanciaDesdeAnteriorMetros !== null
                                      ? `${formatoDistancia(p.distanciaDesdeAnteriorMetros)} · ${formatoDuracion(p.duracionDesdeAnteriorSegundos!)}`
                                      : "punto de partida"}
                                  </td>
                                  <td className="px-2 py-1.5 text-right text-gray-500 whitespace-nowrap">
                                    {p.ultimaVisita ? formatoFechaCorta(p.ultimaVisita) : <span className="text-gray-400 italic">sin visita previa</span>}
                                  </td>
                                  <td className="px-2 py-1.5 text-right text-gray-500 whitespace-nowrap">
                                    {p.ultimaVisita && p.ventaUltimaVisita ? formatoFechaCorta(p.ultimaVisita) : <span className="text-gray-400 italic">sin venta</span>}
                                  </td>
                                  <td className="px-2.5 py-1.5 text-right whitespace-nowrap">
                                    {p.ventaUltimaVisita ? (
                                      <span className="text-gray-800 font-medium">{formatoCOP(p.ventaUltimaVisita)}</span>
                                    ) : (
                                      <span className="text-gray-400">—</span>
                                    )}
                                  </td>
                                </tr>
                              ))}
                            </tbody>
                          </table>
                        </div>
                      </td>
                    </tr>
                  )}
                </Fragment>
              );
            })}
          </tbody>
        </table>
      </div>
    </div>
  );
}
