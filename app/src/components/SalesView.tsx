import { useEffect, useState } from "react";
import { TrendingUp, TrendingDown, ChevronDown, MapPin, AlertCircle } from "lucide-react";
import { HECHOS_REALES } from "../data/datosEjemplo";
import { fetchVentasPorRuta, fetchVentasResumen, type VentaPorRuta, type VentasResumen } from "../api";

// "Mes actual" del dashboard, igual al que muestra el chip del header (Header.tsx).
// No es la fecha real de hoy: es el mes que este dashboard de ejemplo esta mostrando.
const MES_ACTUAL = "2026-07";

function formatoMillones(valor: number): string {
  return `$${(valor / 1_000_000).toFixed(1)}M`;
}

function formatoPeriodo(serieDiaria: { fecha: string }[]): string {
  if (serieDiaria.length === 0) return "";
  const primero = new Date(serieDiaria[0].fecha + "T00:00:00");
  const ultimo = new Date(serieDiaria[serieDiaria.length - 1].fecha + "T00:00:00");
  const mesEtiqueta = ultimo.toLocaleDateString("es-CO", { month: "short", year: "numeric" });
  return `${primero.getDate()} - ${ultimo.getDate()} ${mesEtiqueta}`;
}

export function SalesView() {
  const [resumen, setResumen] = useState<VentasResumen | null>(null);
  const [porRuta, setPorRuta] = useState<VentaPorRuta[]>([]);
  const [errorApi, setErrorApi] = useState<string | null>(null);

  useEffect(() => {
    Promise.all([fetchVentasResumen(MES_ACTUAL), fetchVentasPorRuta(MES_ACTUAL)])
      .then(([r, pr]) => {
        setResumen(r);
        setPorRuta(pr);
      })
      .catch((err) => setErrorApi(err.message));
  }, []);

  const maxVentaRuta = Math.max(1, ...porRuta.map((r) => r.valor_total));
  const maxSerieDiaria = Math.max(1, ...(resumen?.serieDiaria.map((d) => d.valor) ?? [1]));

  return (
    <div className="flex-1 p-10 overflow-y-auto bg-surface">
      <div className="max-w-6xl mx-auto space-y-10">
        <header className="flex justify-between items-end border-b border-gray-200 pb-6">
          <div>
            <h1 className="brand-font text-4xl font-bold mb-2 tracking-tight">Ventas por ruta</h1>
            <p className="text-gray-500 text-lg">
              Venta real, agregada sobre las {porRuta.length || "…"} rutas activas de CENTRO.
            </p>
          </div>
          <div className="flex items-center gap-3">
            <span className="text-sm font-medium text-gray-400 uppercase tracking-wider">Moneda</span>
            <div className="bg-white border border-gray-200 rounded-md px-3 py-1 font-semibold text-gray-700 shadow-sm">
              COP (millones)
            </div>
          </div>
        </header>

        {errorApi && (
          <div className="bg-brand-red/5 border border-brand-red/20 rounded-lg p-3 text-xs text-brand-red">
            No se pudo conectar con el backend ({errorApi}). Corré <code>cd app/api && uvicorn index:app --reload --port 8000</code>.
          </div>
        )}

        <div className="grid grid-cols-12 gap-8">
          <div className="col-span-12 lg:col-span-8 space-y-6">
            <div className="bg-white p-8 rounded-2xl border border-gray-200 shadow-sm relative overflow-hidden">
              <div className="absolute top-0 right-0 w-64 h-64 bg-brand-aqua/5 rounded-full blur-3xl -mr-10 -mt-10" />

              <div className="flex justify-between items-start mb-8 relative z-10">
                <div>
                  <h3 className="font-semibold text-gray-500 uppercase tracking-wider mb-2">Venta gestionada (mes actual)</h3>
                  <div className="flex items-baseline gap-3">
                    <div className="brand-font text-5xl font-bold text-gray-900">
                      {resumen ? formatoMillones(resumen.totalMes) : "…"}
                    </div>
                    {resumen && resumen.tendenciaPct !== null && (
                      <div
                        className={`font-medium flex items-center px-2 py-1 rounded-md text-sm ${
                          resumen.tendenciaPct >= 0 ? "text-brand-green bg-brand-green/10" : "text-brand-red bg-brand-red/10"
                        }`}
                      >
                        {resumen.tendenciaPct >= 0 ? (
                          <TrendingUp size={14} className="mr-1" />
                        ) : (
                          <TrendingDown size={14} className="mr-1" />
                        )}
                        {resumen.tendenciaPct >= 0 ? "+" : ""}
                        {resumen.tendenciaPct}% vs. mes anterior
                      </div>
                    )}
                  </div>
                </div>
                <div className="bg-gray-50 px-3 py-1.5 rounded-md text-xs font-semibold text-gray-500 border border-gray-100">
                  {resumen ? formatoPeriodo(resumen.serieDiaria) : ""}
                </div>
              </div>

              <div className="h-56 flex items-end gap-3 mt-4 relative z-10">
                {(resumen?.serieDiaria ?? []).map((d) => (
                  <div key={d.fecha} className="flex-1 h-full flex flex-col justify-end" title={`${d.fecha}: ${formatoMillones(d.valor)}`}>
                    <div
                      className="w-full bg-brand-sage rounded-t-sm opacity-80"
                      style={{ height: `${(Math.max(0, d.valor) / maxSerieDiaria) * 100}%` }}
                    />
                  </div>
                ))}
              </div>
            </div>

            <div className="bg-white border border-gray-200 rounded-2xl overflow-hidden shadow-sm">
              <div className="p-6 border-b border-gray-100 flex justify-between items-center bg-gray-50/50">
                <h3 className="font-bold text-lg brand-font text-gray-800">Ventas por ruta</h3>
                <button className="text-sm text-brand-aqua font-semibold flex items-center hover:underline">
                  Exportar datos <ChevronDown size={14} className="ml-1" />
                </button>
              </div>
              <table className="w-full text-left text-sm">
                <thead className="bg-white text-gray-400 border-b border-gray-100">
                  <tr>
                    <th className="px-6 py-4 font-semibold uppercase tracking-wider text-xs">Ruta</th>
                    <th className="px-6 py-4 font-semibold uppercase tracking-wider text-xs">PDV activos</th>
                    <th className="px-6 py-4 font-semibold uppercase tracking-wider text-xs">Ventas (M)</th>
                    <th className="px-6 py-4 font-semibold uppercase tracking-wider text-xs">vs. cuota</th>
                    <th className="px-6 py-4 font-semibold uppercase tracking-wider text-xs">Desempeño</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-gray-50">
                  {porRuta.map((r) => (
                    <tr key={r.codigo_ruta} className="hover:bg-gray-50/80 transition-colors group">
                      <td className="px-6 py-4 font-bold text-gray-800">{r.codigo_ruta}</td>
                      <td className="px-6 py-4 text-gray-600">{r.pdv_activos}</td>
                      <td className="px-6 py-4 font-semibold text-gray-900">{formatoMillones(r.valor_total)}</td>
                      <td className="px-6 py-4">
                        <span className="bg-gray-100 text-gray-400 text-xs px-2 py-1 rounded font-medium italic">N/D</span>
                      </td>
                      <td className="px-6 py-4">
                        <div className="w-24 h-1.5 bg-gray-100 rounded-full overflow-hidden">
                          <div
                            className="h-full bg-brand-aqua opacity-60 group-hover:opacity-100 transition-opacity"
                            style={{ width: `${(Math.max(0, r.valor_total) / maxVentaRuta) * 100}%` }}
                          />
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>

          <div className="col-span-12 lg:col-span-4 space-y-6">
            <div className="bg-gray-50 p-8 rounded-2xl border-2 border-dashed border-gray-200 flex flex-col justify-center items-center text-center h-72">
              <div className="w-16 h-16 bg-white shadow-sm border border-gray-100 rounded-full flex items-center justify-center text-gray-300 mb-6">
                <TrendingUp size={24} className="opacity-50" />
              </div>
              <h3 className="brand-font text-2xl font-bold mb-3 text-gray-800">Cuota mensual</h3>
              <p className="text-gray-500 mb-6 px-2 leading-relaxed">
                {HECHOS_REALES.cuotaMensualDisponible
                  ? "Cuota disponible."
                  : "No hay una meta de cuota definida en los datos reales de estas rutas todavía."}
              </p>
              <div className="inline-flex items-center gap-2 bg-white border border-gray-200 text-gray-600 px-4 py-2 rounded-full text-sm font-semibold shadow-sm">
                <AlertCircle size={14} className="text-gray-400" />
                Dato no disponible
              </div>
            </div>

            <div className="bg-brand-warm-grey/30 p-6 rounded-2xl border border-brand-warm-grey/50">
              <h4 className="font-bold text-gray-800 mb-2 flex items-center gap-2">
                <MapPin size={16} className="text-brand-aqua" /> Granularidad por PDV
              </h4>
              <p className="text-sm text-gray-600 leading-relaxed">
                Las ventas se agregan hoy a nivel de ruta. El desglose por punto de venta individual está
                deshabilitado porque el reporte de sell-out no trae un ID de punto de venta confiable (llega en cero
                en el 100% de las filas de CENTRO) — el cruce real se hace por NIT.
              </p>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
