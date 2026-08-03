import { Fragment, useState } from "react";
import { X, ChevronRight, ChevronDown, Route } from "lucide-react";
import { ruteroMensualEjemplo } from "../data/datosEjemplo";

const formatoCOP = (n: number) => `$${n.toLocaleString("es-CO")}`;

const formatoDistancia = (metros: number) => (metros >= 1000 ? `${(metros / 1000).toFixed(1)} km` : `${metros} m`);

const formatoDuracion = (segundos: number) => {
  const min = Math.round(segundos / 60);
  return min < 1 ? "<1 min" : `${min} min`;
};

const nombresDia = ["dom", "lun", "mar", "mié", "jue", "vie", "sáb"];

export function DetalleRutaPanel({ esf, onCerrar }: { esf: string; onCerrar: () => void }) {
  const dias = ruteroMensualEjemplo[esf as keyof typeof ruteroMensualEjemplo] ?? [];
  const [diaExpandido, setDiaExpandido] = useState<string | null>(null);

  const totalProgramados = dias.reduce((acc, d) => acc + d.puntosProgramados, 0);
  const totalConVenta = dias.reduce((acc, d) => acc + d.puntosConVenta, 0);
  const totalVenta = dias.reduce((acc, d) => acc + d.ventaTotal, 0);

  return (
    <div className="w-[26rem] bg-white border-l border-gray-200 shadow-lg shrink-0 flex flex-col z-10">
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

      <p className="px-4 pt-3 text-[11px] text-gray-400">Clic en un día para ver la distancia entre cada parada.</p>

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
                          <Route size={12} />
                          Distancia entre paradas — {d.tramos.length} tramos
                        </div>
                        <ul className="flex flex-col gap-1 max-h-56 overflow-y-auto pr-1">
                          {d.tramos.map((t, i) => (
                            <li key={i} className="flex items-center justify-between text-xs text-gray-600 bg-white rounded px-2 py-1.5 border border-gray-100">
                              <span>
                                {t.origen} <span className="text-gray-300">→</span> {t.destino}
                              </span>
                              <span className="font-medium text-gray-800 whitespace-nowrap ml-2">
                                {formatoDistancia(t.distanciaMetros)} · {formatoDuracion(t.duracionSegundos)}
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
        Cifras y tramos de ejemplo. La versión real toma los tramos de la tabla <code>tramos_distancia</code> en
        Supabase (caché por par de puntos, ver docs/diseno-cache-distancias-tramos.md).
      </div>
    </div>
  );
}
