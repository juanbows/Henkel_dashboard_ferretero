import { Fragment, useEffect, useRef, useState } from "react";
import { X, ChevronRight, ChevronDown, MapPin, TrendingUp, TrendingDown } from "lucide-react";
import { fetchRutero, fetchParadas, SinDatosError, type DiaRutero, type ParadasDelDia, type ParadaDia } from "../api";
import { MESES_DISPONIBLES } from "../data/datosEjemplo";

const formatoCOP = (n: number) => `$${Math.round(n).toLocaleString("es-CO")}`;

const formatoMesCorto = (iso: string) => {
  const f = new Date(iso + "T00:00:00");
  return f.toLocaleDateString("es-CO", { month: "short", year: "numeric" });
};

const nombresDia = ["dom", "lun", "mar", "mié", "jue", "vie", "sáb"];

type Semaforo = "verde" | "amarillo" | "rojo";

// Meses transcurridos entre la última compra real y el mes de la parada que
// se está viendo -- no "hoy": esto es una vista histórica, así que "cuánto
// lleva sin comprar" se mide contra el mes de esa parada puntual, igual que
// ya hace compraEsteMes/ultimaCompraAntesMes en el backend (paradas_de_ruta).
// null = nunca compró (peor caso que cualquier gap numérico).
const mesesSinComprar = (p: ParadaDia, mesReferencia: string): number | null => {
  if (p.compraEsteMes) return 0;
  if (!p.ultimaCompraAntesMes) return null;
  const [ay, am] = mesReferencia.slice(0, 7).split("-").map(Number);
  const [by, bm] = p.ultimaCompraAntesMes.slice(0, 7).split("-").map(Number);
  return (ay - by) * 12 + (am - bm);
};

const SEMAFORO_ESTILO: Record<Semaforo, { punto: string; etiqueta: string }> = {
  verde: { punto: "bg-emerald-500", etiqueta: "Compró dentro de los últimos 3 meses" },
  amarillo: { punto: "bg-amber-400", etiqueta: "Sin comprar hace más de 3 meses" },
  rojo: { punto: "bg-red-500", etiqueta: "Sin comprar hace más de 6 meses, o nunca" },
};

const semaforoParada = (p: ParadaDia, mesReferencia: string): Semaforo => {
  const meses = mesesSinComprar(p, mesReferencia);
  if (meses === null || meses > 6) return "rojo";
  if (meses > 3) return "amarillo";
  return "verde";
};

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
  const [paradasData, setParadasData] = useState<ParadasDelDia | null>(null);
  const [paradasCargando, setParadasCargando] = useState(false);
  const paradasCacheRef = useRef<Map<string, ParadasDelDia>>(new Map());

  useEffect(() => {
    setHistorial([]);
    setErrorApi(null);
    setDiaExpandidoState(null);
    setParadasData(null);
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
    setParadasData(null);
    onDiaSeleccionado(null);
  }, [mes, onDiaSeleccionado]);

  const setDiaExpandido = (fecha: string | null) => {
    setDiaExpandidoState(fecha);
    onDiaSeleccionado(fecha);
    if (!fecha) {
      setParadasData(null);
      return;
    }
    const cacheada = paradasCacheRef.current.get(fecha);
    if (cacheada) {
      setParadasData(cacheada);
      return;
    }
    setParadasData(null);
    setParadasCargando(true);
    fetchParadas(esf, fecha)
      .then((p) => {
        paradasCacheRef.current.set(fecha, p);
        setParadasData(p);
      })
      .catch((err) => {
        if (err instanceof SinDatosError) {
          // Dia real sin rutero Y sin venta real (el backend ya intenta el
          // fallback de venta real por cliente antes de devolver 404) — no
          // es una falla de conexion, es un hueco real.
          const vacio = { paradas: [], rendimientoMensual: [], extraRuta: false };
          paradasCacheRef.current.set(fecha, vacio);
          setParadasData(vacio);
          return;
        }
        setErrorApi(err.message);
      })
      .finally(() => setParadasCargando(false));
  };

  // ventaTotal es SOLO fuente SELL_OUT (venta confirmada) -- pedidosGestionados
  // NO se suma: se verificó que una porción real de los pedidos gestionados
  // (hasta 60% en algunos meses) es la MISMA venta que ya está en SELL_OUT,
  // solo capturada por otro archivo/pipeline (mismo cliente+producto+cantidad,
  // otro día). Sumarlos duplicaba plata real. Ver hallazgo 2026-08-27.
  //
  // "vs. últimas veces" compara el rendimiento de ESTA ruta contra sus
  // propias visitas reales anteriores (puntosProgramados > 0) -- no contra
  // cualquier día con datos, que puede incluir días sin visita programada
  // (venta extra-ruta) y diluye la comparación con algo que no es "la
  // misma ruta ejecutándose otra vez".
  const dias = historial.filter((d) => d.mes === mes);
  const mesEtiqueta = MESES_DISPONIBLES.find((m) => m.valor === mes)?.etiqueta ?? mes;

  const totalProgramados = dias.reduce((acc, d) => acc + d.puntosProgramados, 0);
  const totalClientesConVenta = dias.reduce((acc, d) => acc + d.clientesConVenta, 0);
  const totalVenta = dias.reduce((acc, d) => acc + d.ventaTotal, 0);

  // Hay rutero pero cero venta: el $0 no significa "nadie compró", significa
  // que el sell-out no cubre esto. Se distingue si le falta a toda la ruta
  // (no llegó el consolidado de su distribuidor, ej. Pacífico) o solo a este mes
  // (el sell-out todavía no llega hasta ahí). Sin esto, agosto 2026 y la
  // ruta de distribuidores se leían como una caída a cero (auditoría
  // 2026-09-02).
  const rutaSinVentaNunca = historial.length > 0 && historial.every((d) => d.ventaTotal === 0);
  const mesSinVenta = totalProgramados > 0 && totalVenta === 0;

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

        {dias.length === 0 && !errorApi && (
          <div className="p-4 text-sm text-gray-400 text-center">
            Sin rutero cargado para {esf} en <span className="capitalize">{mesEtiqueta}</span>.
          </div>
        )}

        {mesSinVenta && (
          <div className="mx-3 mt-3 rounded-lg border border-amber-200 bg-amber-50/60 px-3 py-2 text-[11px] text-amber-900 leading-relaxed">
            {rutaSinVentaNunca ? (
              <>
                <span className="font-semibold">Esta ruta no tiene cobertura de sell-out.</span> Hay {totalProgramados}{" "}
                visitas reales cargadas, pero ninguna venta en todo el histórico: no hay sell-out cargado de su
                distribuidor. El $0 no significa que no vendan.
              </>
            ) : (
              <>
                <span className="font-semibold">Sin venta cargada para este mes.</span> Hay {totalProgramados} visitas
                reales, pero el sell-out todavía no llega a{" "}
                <span className="capitalize">{mesEtiqueta}</span>. El $0 es falta de dato, no una caída.
              </>
            )}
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

                // Rendimiento mensual de ESTAS paradas puntuales (no de toda
                // la ruta): solo existe una vez que se cargan las paradas del
                // día expandido. El último mes de la ventana es el mes de
                // este día; el promedio de los anteriores sirve como meta de
                // referencia real (decisión 2026-08-31, reemplaza "vs.
                // últimas veces de la ruta").
                const rendimientoMensual = expandido ? paradasData?.rendimientoMensual ?? [] : [];
                const mesesPrevios = rendimientoMensual.slice(0, -1);
                const mesActualRendimiento = rendimientoMensual.at(-1);
                const metaReferencia = mesesPrevios.length
                  ? mesesPrevios.reduce((acc, m) => acc + m.valor, 0) / mesesPrevios.length
                  : 0;
                const variacionVsMeta =
                  metaReferencia > 0 && mesActualRendimiento
                    ? ((mesActualRendimiento.valor - metaReferencia) / metaReferencia) * 100
                    : 0;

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
                      <td className="px-2 py-2 text-right text-gray-600">{d.puntosProgramados || "—"}</td>
                      <td className="px-2 py-2 text-right text-gray-600">{d.clientesConVenta}</td>
                      <td className="px-2 py-2 text-right text-gray-900 font-medium">{formatoCOP(d.ventaTotal)}</td>
                      <td className="px-4 py-2 text-right text-gray-600">
                        {d.clientesConVenta > 0 ? formatoCOP(Math.round(promedioPorCliente)) : "—"}
                      </td>
                    </tr>
                    {expandido && (
                      <tr>
                        <td colSpan={5} className="bg-gray-50/70 px-4 py-3 min-w-0">
                          {/* Rendimiento mes a mes de ESTAS paradas puntuales (no de toda la
                              ruta) -- sirve para juzgar tendencia real y como meta de
                              referencia, reemplaza el gráfico de tendencia (decisión 2026-08-31). */}
                          <div className="flex items-center justify-between mb-2">
                            <div className="text-[13px] font-bold uppercase tracking-wider text-gray-600">
                              Rendimiento de estas paradas, mes a mes
                            </div>
                            {metaReferencia > 0 && mesActualRendimiento && (
                              <div className={`flex items-center gap-1 text-[11px] font-medium ${variacionVsMeta >= 0 ? "text-brand-green" : "text-brand-red"}`}>
                                {variacionVsMeta >= 0 ? <TrendingUp size={11} /> : <TrendingDown size={11} />}
                                {variacionVsMeta > 0 ? "+" : ""}
                                {variacionVsMeta.toFixed(0)}% vs. meta de referencia
                              </div>
                            )}
                          </div>

                          {paradasCargando && (
                            <div className="text-xs text-gray-400 px-2 py-3">Cargando rendimiento…</div>
                          )}

                          {!paradasCargando && rendimientoMensual.length > 0 && (
                            <>
                              <div className="flex gap-1.5 overflow-x-auto pb-1">
                                {mesesPrevios.map((m) => (
                                  <div key={m.mes} className="shrink-0 bg-white border border-gray-100 rounded-md px-2 py-1.5 text-center min-w-[4.5rem]">
                                    <div className="text-[10px] text-gray-400">{formatoMesCorto(m.mes)}</div>
                                    <div className="text-[11px] font-medium text-gray-700">{formatoCOP(m.valor)}</div>
                                  </div>
                                ))}
                                {mesActualRendimiento && (
                                  <div className="shrink-0 bg-brand-aqua/5 border border-brand-aqua/20 rounded-md px-2 py-1.5 text-center min-w-[4.5rem]">
                                    <div className="text-[10px] text-brand-aqua font-medium">{formatoMesCorto(mesActualRendimiento.mes)} (este mes)</div>
                                    <div className="text-[11px] font-semibold text-gray-800">{formatoCOP(mesActualRendimiento.valor)}</div>
                                  </div>
                                )}
                              </div>
                              {metaReferencia > 0 && (
                                <p className="text-[10px] text-gray-400 mt-1 mb-2">
                                  Meta de referencia (promedio de los {mesesPrevios.length} meses anteriores, mismas
                                  paradas): <span className="font-medium text-gray-500">{formatoCOP(metaReferencia)}</span>
                                </p>
                              )}
                            </>
                          )}

                          <div className="flex items-center gap-1.5 text-[13px] font-bold uppercase tracking-wider text-gray-600 mb-2 mt-3">
                            <MapPin size={14} />
                            {paradasData?.extraRuta ? "Venta real sin visita agendada" : "Productividad de las paradas"}
                            {paradasData ? ` — ${paradasData.paradas.length} ${paradasData.extraRuta ? "clientes" : "puntos"}` : ""}
                          </div>
                          {paradasCargando && <div className="text-xs text-gray-400 px-2 py-3">Cargando paradas…</div>}
                          {!paradasCargando && paradasData?.paradas.length === 0 && (
                            <div className="text-xs text-gray-400 px-2 py-3">
                              Sin rutero programado y sin venta real para este día.
                            </div>
                          )}
                          {!paradasCargando && paradasData && paradasData.paradas.length > 0 && (
                            <div className="max-h-72 overflow-auto rounded border border-gray-100">
                              {paradasData.extraRuta && (
                                <p className="text-[10px] text-gray-400 px-2.5 py-1.5 border-b border-gray-100 bg-amber-50/50">
                                  No hubo rutero agendado este día — esta lista sale de la venta real por cliente, no
                                  del orden de visita.
                                </p>
                              )}
                              <table className="w-full text-xs border-collapse">
                                <thead className="sticky top-0 bg-gray-50 text-gray-400">
                                  <tr>
                                    <th className="text-left font-semibold uppercase tracking-wider px-2.5 py-1.5">PDV</th>
                                    <th className="text-right font-semibold uppercase tracking-wider px-2.5 py-1.5">Compró este mes</th>
                                    <th className="text-right font-semibold uppercase tracking-wider px-2.5 py-1.5">Última compra antes</th>
                                    <th className="w-6 px-1 py-1.5" title="Alerta de inactividad" />
                                  </tr>
                                </thead>
                                <tbody className="divide-y divide-gray-50">
                                  {paradasData.paradas.map((p) => {
                                    const semaforo = semaforoParada(p, d.fecha);
                                    return (
                                    <tr key={p.clienteId} className="bg-white text-gray-600">
                                      <td className="px-2.5 py-1.5 whitespace-nowrap">
                                        {p.orden !== null && (
                                          <span className="text-gray-400 font-mono w-5 inline-block text-right mr-1.5">{p.orden}</span>
                                        )}
                                        <span className="text-gray-800 font-medium">{p.nombre}</span>
                                      </td>
                                      <td className="px-2.5 py-1.5 text-right whitespace-nowrap">
                                        {p.compraEsteMes ? (
                                          <span className="text-gray-800 font-medium">{formatoCOP(p.compraEsteMes)}</span>
                                        ) : (
                                          <span className="text-gray-300">—</span>
                                        )}
                                      </td>
                                      <td className="px-2.5 py-1.5 text-right text-gray-500 whitespace-nowrap">
                                        {p.ultimaCompraAntesValor && p.ultimaCompraAntesMes ? (
                                          <>
                                            {formatoCOP(p.ultimaCompraAntesValor)}{" "}
                                            <span className="text-gray-400">· {formatoMesCorto(p.ultimaCompraAntesMes)}</span>
                                          </>
                                        ) : (
                                          <span className="text-gray-400 italic">sin compras previas</span>
                                        )}
                                      </td>
                                      <td className="w-6 px-1 py-1.5 text-center">
                                        <span
                                          className={`inline-block w-2 h-2 rounded-full ${SEMAFORO_ESTILO[semaforo].punto}`}
                                          title={SEMAFORO_ESTILO[semaforo].etiqueta}
                                        />
                                      </td>
                                    </tr>
                                    );
                                  })}
                                </tbody>
                              </table>
                              <p className="text-[10px] text-gray-400 px-2.5 py-1.5 border-t border-gray-100">
                                Venta real por punto (Consolidado Corbeta Centro, prueba local). Toda venta queda
                                atribuida a una tienda, así que un "—" sí significa que no compró ese mes; lo que
                                falta en 1,3% de las filas es el detalle de producto, no el cliente.
                                <span className="block mt-1">
                                  <span className="inline-flex items-center gap-1"><span className="inline-block w-2 h-2 rounded-full bg-emerald-500" /> compró hace ≤3 meses</span>
                                  {" · "}
                                  <span className="inline-flex items-center gap-1"><span className="inline-block w-2 h-2 rounded-full bg-amber-400" /> hace 3-6 meses</span>
                                  {" · "}
                                  <span className="inline-flex items-center gap-1"><span className="inline-block w-2 h-2 rounded-full bg-red-500" /> hace más de 6 meses o nunca</span>
                                </span>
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
