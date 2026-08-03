import { Fragment, useMemo, useState } from "react";
import { X, ChevronRight, ChevronDown, MapPin, TrendingUp, TrendingDown, Minus } from "lucide-react";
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

export function DetalleRutaPanel({ esf, onCerrar }: { esf: string; onCerrar: () => void }) {
  const dias = ruteroMensualEjemplo[esf as keyof typeof ruteroMensualEjemplo] ?? [];
  const trimestre = rendimientoTrimestralEjemplo[esf as keyof typeof rendimientoTrimestralEjemplo] ?? [];
  const [diaExpandido, setDiaExpandido] = useState<string | null>(null);

  const promediosPorMes = useMemo(() => {
    const grupos = new Map<string, { suma: number; dias: number }>();
    for (const d of trimestre) {
      const g = grupos.get(d.mes) ?? { suma: 0, dias: 0 };
      g.suma += d.ventaTotal;
      g.dias += 1;
      grupos.set(d.mes, g);
    }
    const porMes = [...grupos.entries()]
      .sort(([a], [b]) => a.localeCompare(b))
      .map(([mes, g]) => ({ mes, promedio: g.suma / g.dias }));
    return porMes.map((m, i) => ({
      ...m,
      variacion: i > 0 ? ((m.promedio - porMes[i - 1].promedio) / porMes[i - 1].promedio) * 100 : null,
    }));
  }, [trimestre]);

  const totalProgramados = dias.reduce((acc, d) => acc + d.puntosProgramados, 0);
  const totalConVenta = dias.reduce((acc, d) => acc + d.puntosConVenta, 0);
  const totalVenta = dias.reduce((acc, d) => acc + d.ventaTotal, 0);

  return (
    <div className="w-[38rem] bg-white border-l border-gray-200 shadow-lg shrink-0 flex flex-col z-10">
      <div className="p-4 border-b border-gray-100 flex items-start justify-between">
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

      <div className="grid grid-cols-3 gap-2 p-4 border-b border-gray-100">
        <div className="bg-gray-50 rounded-lg p-2.5">
          <div className="text-[10px] uppercase text-gray-400 font-semibold">Programados</div>
          <div className="brand-font font-bold text-lg">{totalProgramados}</div>
        </div>
        <div className="bg-gray-50 rounded-lg p-2.5">
          <div className="text-[10px] uppercase text-gray-400 font-semibold">Con venta</div>
          <div className="brand-font font-bold text-lg">{totalConVenta}</div>
        </div>
        <div className="bg-gray-50 rounded-lg p-2.5">
          <div className="text-[10px] uppercase text-gray-400 font-semibold">Venta del mes</div>
          <div className="brand-font font-bold text-base">{formatoCOP(totalVenta)}</div>
        </div>
      </div>

      {/* Rendimiento diario del trimestre */}
      <div className="p-4 border-b border-gray-100">
        <h4 className="text-xs font-semibold uppercase tracking-wider text-gray-400 mb-1">
          Rendimiento del trimestre — venta diaria
        </h4>
        <p className="text-[11px] text-gray-400 mb-2">Mayo a julio 2026, día por día. Pasa el cursor para ver el detalle.</p>

        <GraficoRendimientoTrimestral dias={trimestre} />

        <div className="flex gap-4 mt-2 pt-2 border-t border-gray-50">
          {promediosPorMes.map((m) => {
            const Icono = m.variacion === null || Math.abs(m.variacion) < 1 ? Minus : m.variacion > 0 ? TrendingUp : TrendingDown;
            const color = m.variacion === null || Math.abs(m.variacion) < 1 ? "text-gray-400" : m.variacion > 0 ? "text-brand-green" : "text-brand-red";
            return (
              <div key={m.mes} className="flex-1 text-xs">
                <div className="text-gray-400 capitalize">{new Date(m.mes + "-01T00:00:00").toLocaleDateString("es-CO", { month: "long" })}</div>
                <div className="flex items-center gap-1 font-medium text-gray-700">
                  {formatoCOP(Math.round(m.promedio))}/día
                  <Icono size={11} className={color} />
                </div>
              </div>
            );
          })}
        </div>
      </div>

      <p className="px-4 pt-3 text-[11px] text-gray-400">Clic en un día para ver el detalle de cada parada.</p>

      <div className="flex-1 overflow-y-auto">
        <table className="w-full text-xs">
          <thead className="sticky top-0 bg-white border-b border-gray-100 text-gray-400 z-10">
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
                        <div className="flex items-center gap-1.5 text-[11px] font-semibold uppercase tracking-wider text-gray-400 mb-2">
                          <MapPin size={12} />
                          Detalle de paradas — {d.paradas.length} puntos
                        </div>
                        <ul className="flex flex-col gap-1 max-h-72 overflow-y-auto pr-1">
                          {d.paradas.map((p) => (
                            <li key={p.orden} className="flex items-center justify-between gap-3 text-xs text-gray-600 bg-white rounded px-2.5 py-1.5 border border-gray-100">
                              <span className="flex items-center gap-2 shrink-0">
                                <span className="text-gray-400 font-mono w-5 text-right">{p.orden}</span>
                                <span className="text-gray-800 font-medium">{p.nombre}</span>
                              </span>
                              <span className="text-gray-400 whitespace-nowrap">
                                {p.distanciaDesdeAnteriorMetros !== null
                                  ? `${formatoDistancia(p.distanciaDesdeAnteriorMetros)} · ${formatoDuracion(p.duracionDesdeAnteriorSegundos!)}`
                                  : "punto de partida"}
                              </span>
                              <span className="text-right whitespace-nowrap">
                                {p.ultimaVisita ? (
                                  <>
                                    <span className="text-gray-500">últ. visita {formatoFechaCorta(p.ultimaVisita)}</span>{" "}
                                    <span className={p.ventaUltimaVisita ? "text-gray-800 font-medium" : "text-gray-400 italic"}>
                                      {p.ventaUltimaVisita ? formatoCOP(p.ventaUltimaVisita) : "sin venta"}
                                    </span>
                                  </>
                                ) : (
                                  <span className="text-gray-400 italic">sin visita previa</span>
                                )}
                              </span>
                            </li>
                          ))}
                        </ul>
                      </td>
                    </tr>
                  )}
                </Fragment>
              );
            })}
          </tbody>
        </table>
      </div>

      <div className="p-3 border-t border-gray-100 text-[11px] text-gray-400 leading-relaxed">
        Cifras, comparador y detalle de paradas de ejemplo (generados al azar). La versión real toma las distancias
        de <code>tramos_distancia</code> y el historial de <code>visitas</code>/<code>ventas</code> en Supabase.
      </div>
    </div>
  );
}
