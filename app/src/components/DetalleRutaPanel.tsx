import { Fragment, useEffect, useRef, useState } from "react";
import { X, ChevronRight, ChevronDown, MapPin, TrendingUp, TrendingDown, LineChart, Clock } from "lucide-react";
import { fetchRutero, fetchParadas, SinDatosError, type DiaRutero, type ParadaDia } from "../api";
import { MESES_DISPONIBLES } from "../data/datosEjemplo";
import { GraficoRendimientoTrimestral } from "./GraficoRendimientoTrimestral";

const formatoCOP = (n: number) => `$${Math.round(n).toLocaleString("es-CO")}`;

const formatoFechaCorta = (iso: string) => {
  const f = new Date(iso + "T00:00:00");
  return f.toLocaleDateString("es-CO", { day: "numeric", month: "short" });
};

const nombresDia = ["dom", "lun", "mar", "mié", "jue", "vie", "sáb"];

export function DetalleRutaPanel({
  esf,
  mes,
  onCerrar,
  onDiaSeleccionado,
}: {
  esf: string;
  mes: string;
  onCerrar: () => void;
  onDiaSeleccionado: (fecha: string | null) => void;
}) {
  const [historial, setHistorial] = useState<DiaRutero[]>([]);
  const [errorApi, setErrorApi] = useState<string | null>(null);
  const [diaExpandido, setDiaExpandidoState] = useState<string | null>(null);
  const [paradas, setParadas] = useState<ParadaDia[] | null>(null);
  const [paradasCargando, setParadasCargando] = useState(false);
  const paradasCacheRef = useRef<Map<string, ParadaDia[]>>(new Map());

  useEffect(() => {
    setHistorial([]);
    setErrorApi(null);
    setDiaExpandidoState(null);
    setParadas(null);
    paradasCacheRef.current = new Map();
    fetchRutero(esf)
      .then(setHistorial)
      .catch((err) => setErrorApi(err.message));
  }, [esf]);

  // Cambiar de mes no necesita volver a pedir el historial (fetchRutero ya
  // trae todos los meses de la ruta) pero sí colapsar el día expandido: si
  // quedó abierto un día que ya no pertenece al mes mostrado, tanto la tabla
  // como el trazado en el mapa quedarían mostrando algo de otro mes.
  useEffect(() => {
    setDiaExpandidoState(null);
    setParadas(null);
    onDiaSeleccionado(null);
  }, [mes, onDiaSeleccionado]);

  const setDiaExpandido = (fecha: string | null) => {
    setDiaExpandidoState(fecha);
    onDiaSeleccionado(fecha);
    if (!fecha) {
      setParadas(null);
      return;
    }
    const cacheada = paradasCacheRef.current.get(fecha);
    if (cacheada) {
      setParadas(cacheada);
      return;
    }
    setParadas(null);
    setParadasCargando(true);
    fetchParadas(esf, fecha)
      .then((p) => {
        paradasCacheRef.current.set(fecha, p);
        setParadas(p);
      })
      .catch((err) => {
        if (err instanceof SinDatosError) {
          // Dia real sin rutero programado (ej. hubo venta real pero ningun
          // punto agendado) — no es una falla de conexion, es un hueco real.
          paradasCacheRef.current.set(fecha, []);
          setParadas([]);
          return;
        }
        setErrorApi(err.message);
      })
      .finally(() => setParadasCargando(false));
  };

  // ventaTotal ya incluye pedidosGestionados (pedidos tomados, la mayoría
  // todavía sin confirmación de entrega -- ver banner/callout más abajo).
  // Se combinan acá, una sola vez, para que tabla/tarjetas/gráfico de
  // tendencia y comparación "vs. últimas veces" usen todos el mismo número.
  const historialCombinado = historial.map((d) => ({ ...d, ventaTotal: d.ventaTotal + d.pedidosGestionados }));
  const dias = historialCombinado.filter((d) => d.mes === mes);
  const mesEtiqueta = MESES_DISPONIBLES.find((m) => m.valor === mes)?.etiqueta ?? mes;

  const totalProgramados = dias.reduce((acc, d) => acc + d.puntosProgramados, 0);
  const totalClientesConVenta = dias.reduce((acc, d) => acc + d.clientesConVenta, 0);
  const totalVenta = dias.reduce((acc, d) => acc + d.ventaTotal, 0);
  const totalPedidosGestionados = dias.reduce((acc, d) => acc + d.pedidosGestionados, 0);

  return (
    <div className="w-[38rem] bg-white border-l border-gray-200 shadow-lg shrink-0 flex flex-col z-10">
      <div className="p-3 border-b border-gray-100 flex items-start justify-between">
        <div>
          <h3 className="brand-font font-bold text-lg">{esf}</h3>
          <p className="text-sm text-gray-500">
            Rutero de <span className="capitalize">{mesEtiqueta}</span>, día a día
          </p>
        </div>
        <button onClick={onCerrar} className="text-gray-400 hover:text-gray-700 shrink-0">
          <X size={18} />
        </button>
      </div>

      {errorApi && (
        <div className="bg-brand-red/5 border-b border-brand-red/20 p-2.5 text-xs text-brand-red">
          No se pudo conectar con el backend ({errorApi}). Corré <code>cd app/api && uvicorn index:app --reload --port 8000</code>.
        </div>
      )}

      <div className="flex-1 min-h-0 overflow-y-auto">
        <div className="grid grid-cols-3 gap-2 p-3 border-b border-gray-100">
          <div className="bg-gray-50 rounded-lg p-2">
            <div className="text-[10px] uppercase text-gray-400 font-semibold">Programados</div>
            <div className="brand-font font-bold text-lg">{totalProgramados}</div>
          </div>
          <div className="bg-gray-50 rounded-lg p-2">
            <div className="text-[10px] uppercase text-gray-400 font-semibold">Clientes con venta</div>
            <div className="brand-font font-bold text-lg">{totalClientesConVenta}</div>
          </div>
          <div className="bg-gray-50 rounded-lg p-2">
            <div className="text-[10px] uppercase text-gray-400 font-semibold">Venta real del mes</div>
            <div className="brand-font font-bold text-base">{formatoCOP(totalVenta)}</div>
          </div>
        </div>

        {totalPedidosGestionados > 0 && (
          <div className="mx-3 mb-3 flex items-start gap-2 bg-amber-50 border border-amber-200 rounded-lg px-3 py-2">
            <Clock size={14} className="text-amber-600 shrink-0 mt-0.5" />
            <p className="text-xs text-amber-800">
              De la venta de este mes, <strong className="font-semibold">{formatoCOP(totalPedidosGestionados)}</strong> son
              pedidos gestionados (marcados en la tabla con <Clock size={10} className="inline -mt-0.5" />), la mayoría todavía
              sin confirmación de entrega.
            </p>
          </div>
        )}

        {dias.length === 0 && !errorApi && (
          <div className="p-4 text-sm text-gray-400 text-center">
            Sin rutero cargado para {esf} en <span className="capitalize">{mesEtiqueta}</span>.
          </div>
        )}

        {dias.length > 0 && (
          <table className="w-full text-xs">
            <thead className="sticky top-0 bg-white border-b border-gray-100 text-gray-400 z-10 shadow-[0_1px_0_0_rgba(0,0,0,0.03)]">
              <tr>
                <th className="text-left font-semibold uppercase tracking-wider px-4 py-2">Día</th>
                <th className="text-right font-semibold uppercase tracking-wider px-2 py-2">Progr.</th>
                <th className="text-right font-semibold uppercase tracking-wider px-2 py-2">Clientes c/venta</th>
                <th className="text-right font-semibold uppercase tracking-wider px-2 py-2">Venta real</th>
                <th className="text-right font-semibold uppercase tracking-wider px-4 py-2">Prom./cliente</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-gray-50">
              {dias.map((d) => {
                const fecha = new Date(d.fecha + "T00:00:00");
                const promedioPorCliente = d.clientesConVenta > 0 ? d.ventaTotal / d.clientesConVenta : 0;
                const expandido = diaExpandido === d.fecha;
                const idxEnHistorial = historialCombinado.findIndex((t) => t.fecha === d.fecha);
                const ultimasVeces = idxEnHistorial > 0 ? historialCombinado.slice(Math.max(0, idxEnHistorial - 5), idxEnHistorial) : [];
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
                        {d.pedidosGestionados > 0 && (
                          <Clock size={11} className="text-amber-500 shrink-0" aria-label="Tiene pedidos gestionados sin confirmar" />
                        )}
                      </td>
                      <td className="px-2 py-2 text-right text-gray-600">{d.puntosProgramados || "—"}</td>
                      <td className="px-2 py-2 text-right text-gray-600">{d.clientesConVenta}</td>
                      <td className="px-2 py-2 text-right text-gray-900 font-medium">{formatoCOP(d.ventaTotal)}</td>
                      <td className="px-4 py-2 text-right text-gray-600">
                        {d.clientesConVenta > 0 ? formatoCOP(Math.round(promedioPorCliente)) : "—"}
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
                            <GraficoRendimientoTrimestral dias={historialCombinado} diaDestacado={d.fecha} />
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

                          {d.pedidosGestionados > 0 && (
                            <div className="flex items-center gap-1.5 text-xs text-amber-800 bg-amber-50 border border-amber-200 rounded-md px-2.5 py-1.5 mb-3">
                              <Clock size={12} className="text-amber-600 shrink-0" />
                              De la venta de este día, <strong className="font-semibold">{formatoCOP(d.pedidosGestionados)}</strong> son
                              pedidos gestionados, todavía sin confirmación de entrega.
                            </div>
                          )}

                          <div className="flex items-center gap-1.5 text-[11px] font-semibold uppercase tracking-wider text-gray-400 mb-2">
                            <MapPin size={12} />
                            Detalle de paradas{paradas ? ` — ${paradas.length} puntos` : ""}
                          </div>
                          {paradasCargando && <div className="text-xs text-gray-400 px-2 py-3">Cargando paradas…</div>}
                          {!paradasCargando && paradas?.length === 0 && (
                            <div className="text-xs text-gray-400 px-2 py-3">
                              Sin rutero programado para este día (la venta real puede venir de un pedido fuera de la
                              visita agendada).
                            </div>
                          )}
                          {!paradasCargando && paradas && paradas.length > 0 && (
                            <div className="max-h-72 overflow-y-auto rounded border border-gray-100">
                              <table className="w-full text-xs border-collapse">
                                <thead className="sticky top-0 bg-gray-50 text-gray-400">
                                  <tr>
                                    <th className="text-left font-semibold uppercase tracking-wider px-2.5 py-1.5">PDV</th>
                                    <th className="text-right font-semibold uppercase tracking-wider px-2.5 py-1.5">Fecha últ. visita</th>
                                  </tr>
                                </thead>
                                <tbody className="divide-y divide-gray-50">
                                  {paradas.map((p) => (
                                    <tr key={p.orden} className="bg-white text-gray-600">
                                      <td className="px-2.5 py-1.5 whitespace-nowrap">
                                        <span className="text-gray-400 font-mono w-5 inline-block text-right mr-1.5">{p.orden}</span>
                                        <span className="text-gray-800 font-medium">{p.nombre}</span>
                                      </td>
                                      <td className="px-2.5 py-1.5 text-right text-gray-500 whitespace-nowrap">
                                        {p.ultimaVisita ? formatoFechaCorta(p.ultimaVisita) : <span className="text-gray-400 italic">sin visita previa</span>}
                                      </td>
                                    </tr>
                                  ))}
                                </tbody>
                              </table>
                              <p className="text-[10px] text-gray-400 px-2.5 py-1.5 border-t border-gray-100">
                                Venta y distancia por punto individual: sin dato real confiable todavía (ver "Venta real del mes"
                                arriba para la cifra agregada de la ruta, esa sí es real).
                              </p>
                            </div>
                          )}
                        </td>
                      </tr>
                    )}
                  </Fragment>
                );
              })}
            </tbody>
          </table>
        )}
      </div>
    </div>
  );
}
