import { Fragment, useEffect, useRef, useState } from "react";
import { X, ChevronRight, ChevronDown, MapPin, TrendingUp, TrendingDown, CheckCircle2, Clock, AlertTriangle, CalendarX } from "lucide-react";
import { AvisoError, Esqueleto, FilasEsqueleto } from "./ui";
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

// Cada estado tiene su ícono (forma distinta), no solo color: se lee igual con
// daltonismo o en una impresión en blanco y negro.
const SEMAFORO_ESTILO: Record<Semaforo, { Icono: typeof CheckCircle2; color: string; corto: string; etiqueta: string }> = {
  verde: { Icono: CheckCircle2, color: "text-positive", corto: "al día", etiqueta: "Compró dentro de los últimos 3 meses" },
  amarillo: { Icono: Clock, color: "text-warning", corto: "3-6 meses", etiqueta: "Sin comprar hace más de 3 meses" },
  rojo: { Icono: AlertTriangle, color: "text-negative", corto: "+6 meses", etiqueta: "Sin comprar hace más de 6 meses, o nunca" },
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
  onResaltarParada,
}: {
  esf: string;
  mes: string;
  onCerrar: () => void;
  onDiaSeleccionado: (fecha: string | null) => void;
  /** cursor sobre una parada de la tabla: el mapa la resalta */
  onResaltarParada?: (clienteId: number | null) => void;
}) {
  const [historial, setHistorial] = useState<DiaRutero[]>([]);
  const [cargandoHistorial, setCargandoHistorial] = useState(true);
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
    setCargandoHistorial(true);
    fetchRutero(esf)
      .then(setHistorial)
      .catch((err) => setErrorApi(err.message))
      .finally(() => setCargandoHistorial(false));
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
    <div className="w-[38rem] bg-white border-l border-gray-200 shadow-[-8px_0_24px_-12px_rgba(16,24,40,0.18)] shrink-0 flex flex-col z-10 animar-entrar-derecha">
      <div className="px-5 pt-4 pb-3 border-b border-gray-100 flex items-start justify-between">
        <div>
          <p className="text-xs font-semibold uppercase tracking-wider text-gray-400">Rutero día a día</p>
          <h3 className="brand-font font-bold text-xl text-text-body">
            {esf} <span className="font-medium text-gray-500 capitalize">· {mesEtiqueta}</span>
          </h3>
        </div>
        <button
          onClick={onCerrar}
          aria-label="Cerrar el detalle de la ruta"
          className="rounded-md p-1.5 text-gray-400 hover:text-text-body hover:bg-gray-100 transition-colors shrink-0"
        >
          <X size={18} />
        </button>
      </div>

      {errorApi && (
        <div className="p-3 border-b border-gray-100">
          <AvisoError compacto />
        </div>
      )}

      <div className="flex-1 min-h-0 overflow-y-auto">
        <div className="grid grid-cols-3 gap-3 px-5 py-4 border-b border-gray-100">
          {[
            { etiqueta: "Visitas programadas", valor: totalProgramados.toLocaleString("es-CO") },
            { etiqueta: "Clientes con venta", valor: totalClientesConVenta.toLocaleString("es-CO") },
            { etiqueta: "Venta real del mes", valor: formatoCOP(totalVenta), negativo: totalVenta < 0 },
          ].map((k) => (
            <div key={k.etiqueta} className="rounded-xl border border-gray-200 bg-white px-3 py-2.5 shadow-[0_1px_2px_rgba(16,24,40,0.04)]">
              <div className="text-xs text-gray-500">{k.etiqueta}</div>
              {cargandoHistorial ? (
                <Esqueleto className="h-6 w-20 mt-1" />
              ) : (
                <div className={`brand-font cifra font-bold text-lg mt-0.5 ${k.negativo ? "text-negative" : "text-text-body"}`}>{k.valor}</div>
              )}
            </div>
          ))}
        </div>

        {cargandoHistorial && !errorApi && <FilasEsqueleto filas={8} columnas={5} />}

        {!cargandoHistorial && dias.length === 0 && !errorApi && (
          <div className="flex flex-col items-center gap-2 px-6 py-10 text-center animar-aparecer">
            <CalendarX size={28} className="text-gray-300" />
            <p className="text-sm font-medium text-gray-600">
              Sin rutero cargado para {esf} en <span className="capitalize">{mesEtiqueta}</span>
            </p>
            <p className="text-xs text-gray-500">Prueba con otro mes en el filtro de la izquierda.</p>
          </div>
        )}

        {mesSinVenta && (
          <div className="mx-5 mt-4 rounded-xl border border-warning/20 bg-warning-bg px-3.5 py-2.5 text-xs text-gray-700 leading-relaxed">
            {rutaSinVentaNunca ? (
              <>
                <span className="font-semibold text-warning">Esta ruta no tiene cobertura de sell-out.</span> Hay {totalProgramados}{" "}
                visitas reales cargadas, pero ninguna venta en todo el histórico: no hay sell-out cargado de su
                distribuidor. El $0 no significa que no vendan.
              </>
            ) : (
              <>
                <span className="font-semibold text-warning">Sin venta cargada para este mes.</span> Hay {totalProgramados} visitas
                reales, pero el sell-out todavía no llega a{" "}
                <span className="capitalize">{mesEtiqueta}</span>. El $0 es falta de dato, no una caída.
              </>
            )}
          </div>
        )}

        {dias.length > 0 && (
          <table className="w-full table-fixed text-xs mt-2">
            <colgroup>
              <col className="w-[19%]" />
              <col className="w-[13%]" />
              <col className="w-[20%]" />
              <col className="w-[25%]" />
              <col className="w-[23%]" />
            </colgroup>
            <thead className="sticky top-0 bg-white border-b border-gray-200 text-gray-500 z-10">
              <tr>
                <th className="text-left font-semibold uppercase tracking-wider px-4 py-2.5">Día</th>
                <th className="text-right font-semibold uppercase tracking-wider px-2 py-2.5">Progr.</th>
                <th className="text-right font-semibold uppercase tracking-wider px-2 py-2.5" title="Clientes con venta">Con venta</th>
                <th className="text-right font-semibold uppercase tracking-wider px-2 py-2.5">Venta real</th>
                <th className="text-right font-semibold uppercase tracking-wider px-4 py-2.5" title="Promedio por cliente">Prom./cliente</th>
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
                      onKeyDown={(e) => {
                        if (e.key === "Enter" || e.key === " ") {
                          e.preventDefault();
                          setDiaExpandido(expandido ? null : d.fecha);
                        }
                      }}
                      tabIndex={0}
                      aria-expanded={expandido}
                      className={`cursor-pointer transition-colors ${
                        expandido ? "bg-brand-red/[0.04] shadow-[inset_3px_0_0_0_var(--color-brand-red)]" : "hover:bg-gray-50"
                      }`}
                    >
                      <td className={`px-4 py-2.5 flex items-center gap-1.5 ${expandido ? "font-semibold text-text-body" : "text-gray-700"}`}>
                        {expandido ? <ChevronDown size={13} className="text-brand-red" /> : <ChevronRight size={13} className="text-gray-400" />}
                        <span className="capitalize">{nombresDia[fecha.getDay()]}</span> {fecha.getDate()}
                      </td>
                      <td className="px-2 py-2.5 text-right text-gray-600">{d.puntosProgramados || "—"}</td>
                      <td className="px-2 py-2.5 text-right text-gray-600">{d.clientesConVenta}</td>
                      <td className={`px-2 py-2.5 text-right font-semibold ${d.ventaTotal < 0 ? "text-negative" : "text-text-body"}`}>
                        {formatoCOP(d.ventaTotal)}
                      </td>
                      <td className={`px-4 py-2.5 text-right ${promedioPorCliente < 0 ? "text-negative" : "text-gray-600"}`}>
                        {d.clientesConVenta > 0 ? formatoCOP(Math.round(promedioPorCliente)) : "—"}
                      </td>
                    </tr>
                    {expandido && (
                      <tr>
                        <td colSpan={5} className="bg-gray-50 px-4 py-4 min-w-0 shadow-[inset_3px_0_0_0_var(--color-brand-red)] animar-aparecer">
                          {/* Rendimiento mes a mes de ESTAS paradas puntuales (no de toda la
                              ruta) -- sirve para juzgar tendencia real y como meta de
                              referencia, reemplaza el gráfico de tendencia (decisión 2026-08-31). */}
                          <div className="flex items-center justify-between gap-3 mb-2">
                            <div className="text-xs font-bold uppercase tracking-wider text-gray-600">
                              Rendimiento de estas paradas
                            </div>
                            {metaReferencia > 0 && mesActualRendimiento && (
                              <div className={`flex items-center gap-1 text-xs font-medium ${variacionVsMeta >= 0 ? "text-positive" : "text-negative"}`}>
                                {variacionVsMeta >= 0 ? <TrendingUp size={11} /> : <TrendingDown size={11} />}
                                {variacionVsMeta > 0 ? "+" : ""}
                                {variacionVsMeta.toFixed(0)}% vs. meta de referencia
                              </div>
                            )}
                          </div>

                          {paradasCargando && (
                            <div className="flex gap-1.5 pb-1" aria-label="Cargando">
                              {Array.from({ length: 6 }, (_, i) => (
                                <Esqueleto key={i} className="h-11 w-[4.5rem] shrink-0" />
                              ))}
                            </div>
                          )}

                          {!paradasCargando && rendimientoMensual.length > 0 && (
                            <>
                              <div className="flex flex-wrap gap-1.5 pb-1">
                                {mesesPrevios.map((m) => (
                                  <div key={m.mes} className="shrink-0 bg-white border border-gray-100 rounded-md px-2 py-1.5 text-center min-w-[4.5rem]">
                                    <div className="text-xs text-gray-400">{formatoMesCorto(m.mes)}</div>
                                    <div className="text-xs font-medium text-gray-700">{formatoCOP(m.valor)}</div>
                                  </div>
                                ))}
                                {mesActualRendimiento && (
                                  <div className="shrink-0 bg-brand-aqua/5 border border-brand-aqua/20 rounded-md px-2 py-1.5 text-center min-w-[4.5rem]">
                                    <div className="text-xs text-brand-aqua font-medium">{formatoMesCorto(mesActualRendimiento.mes)} (este mes)</div>
                                    <div className="text-xs font-semibold text-gray-800">{formatoCOP(mesActualRendimiento.valor)}</div>
                                  </div>
                                )}
                              </div>
                              {metaReferencia > 0 && (
                                <p className="text-xs text-gray-400 mt-1 mb-2">
                                  Meta de referencia (promedio de los {mesesPrevios.length} meses anteriores, mismas
                                  paradas): <span className="font-medium text-gray-500">{formatoCOP(metaReferencia)}</span>
                                </p>
                              )}
                            </>
                          )}

                          <div className="flex items-center gap-1.5 text-xs font-bold uppercase tracking-wider text-gray-600 mb-2 mt-4">
                            <MapPin size={14} />
                            {paradasData?.extraRuta ? "Venta real sin visita agendada" : "Productividad de las paradas"}
                            {paradasData ? ` — ${paradasData.paradas.length} ${paradasData.extraRuta ? "clientes" : "puntos"}` : ""}
                          </div>
                          {paradasCargando && (
                            <div className="rounded-lg border border-gray-200 bg-white">
                              <FilasEsqueleto filas={5} columnas={3} />
                            </div>
                          )}
                          {!paradasCargando && paradasData?.paradas.length === 0 && (
                            <div className="text-xs text-gray-400 px-2 py-3">
                              Sin rutero programado y sin venta real para este día.
                            </div>
                          )}
                          {!paradasCargando && paradasData && paradasData.paradas.length > 0 && (
                            <div className="max-h-72 overflow-auto rounded-lg border border-gray-200 bg-white">
                              {paradasData.extraRuta && (
                                <p className="text-xs text-gray-400 px-2.5 py-1.5 border-b border-gray-100 bg-amber-50/50">
                                  No hubo rutero agendado este día — esta lista sale de la venta real por cliente, no
                                  del orden de visita.
                                </p>
                              )}
                              <table className="w-full text-xs border-collapse">
                                <thead className="sticky top-0 bg-gray-50 text-gray-500 z-10">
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
                                    <tr
                                      key={p.clienteId}
                                      onMouseEnter={() => onResaltarParada?.(p.clienteId)}
                                      onMouseLeave={() => onResaltarParada?.(null)}
                                      className="bg-white text-gray-600 hover:bg-brand-red/[0.04] transition-colors"
                                    >
                                      <td className="px-2.5 py-1.5 whitespace-nowrap">
                                        {p.orden !== null && (
                                          <span className="inline-flex items-center justify-center w-5 h-5 rounded-full bg-brand-red text-white text-[11px] font-bold mr-2 align-middle">
                                            {p.orden}
                                          </span>
                                        )}
                                        <span className="text-gray-800 font-medium inline-block max-w-[13rem] truncate align-middle" title={p.nombre}>
                                          {p.nombre}
                                        </span>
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
                                          <span className="text-gray-400">sin compras previas</span>
                                        )}
                                      </td>
                                      <td className="w-6 px-1 py-1.5 text-center">
                                        {(() => {
                                          const { Icono, color, etiqueta } = SEMAFORO_ESTILO[semaforo];
                                          return (
                                            <span title={etiqueta} className={`inline-flex ${color}`}>
                                              <Icono size={14} aria-hidden="true" />
                                              <span className="sr-only">{etiqueta}</span>
                                            </span>
                                          );
                                        })()}
                                      </td>
                                    </tr>
                                    );
                                  })}
                                </tbody>
                              </table>
                              <p className="text-xs text-gray-400 px-2.5 py-1.5 border-t border-gray-100">
                                Venta real por punto (Consolidado Corbeta Centro, prueba local). Toda venta queda
                                atribuida a una tienda, así que un "—" sí significa que no compró ese mes; lo que
                                falta en 1,3% de las filas es el detalle de producto, no el cliente.
                                <span className="flex flex-wrap gap-x-3 gap-y-1 mt-1.5">
                                  <span className="inline-flex items-center gap-1 text-positive"><CheckCircle2 size={12} /> compró hace 3 meses o menos</span>
                                  <span className="inline-flex items-center gap-1 text-warning"><Clock size={12} /> hace 3-6 meses</span>
                                  <span className="inline-flex items-center gap-1 text-negative"><AlertTriangle size={12} /> hace más de 6 meses o nunca</span>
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
