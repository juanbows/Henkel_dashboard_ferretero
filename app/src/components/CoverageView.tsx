import { AlertCircle, MapPinned } from "lucide-react";
import { KpiCard } from "./KpiCard";
import { RUTAS, HECHOS_REALES, kpisCoberturaEjemplo, cumplimientoPorRutaEjemplo } from "../data/datosEjemplo";

export function CoverageView() {
  return (
    <div className="flex-1 flex relative">
      {/* Panel izquierdo */}
      <div className="w-96 bg-white/90 backdrop-blur-md border-r border-gray-200 p-6 flex flex-col gap-6 z-10 shadow-lg shrink-0 overflow-y-auto">
        <div>
          <h2 className="brand-font text-2xl font-bold mb-1 text-text-body">Cobertura Bogotá</h2>
          <p className="text-sm text-gray-500">
            {HECHOS_REALES.totalPuntosVenta.toLocaleString("es-CO")} puntos de venta totales · {HECHOS_REALES.rutasActivas} rutas activas
          </p>
        </div>

        {/* Filtro de ruta */}
        <div className="flex flex-col gap-3">
          <select className="border border-gray-200 rounded-md p-2 text-sm bg-white outline-none focus:ring-1 focus:ring-brand-aqua">
            <option>Todas las rutas ({RUTAS.length})</option>
            {RUTAS.map((r) => (
              <option key={r}>{r}</option>
            ))}
          </select>
        </div>

        {/* KPIs */}
        <div className="grid grid-cols-2 gap-4">
          <KpiCard
            etiqueta="Visitados (jul)"
            valor={kpisCoberturaEjemplo.visitados.valor}
            subtexto={kpisCoberturaEjemplo.visitados.subtexto}
            tendencia={kpisCoberturaEjemplo.visitados.tendencia}
          />
          <KpiCard
            etiqueta="Pendientes"
            valor={kpisCoberturaEjemplo.pendientes.valor}
            subtexto={kpisCoberturaEjemplo.pendientes.subtexto}
          />
        </div>

        {/* Puntos sin geocodificar — dato real */}
        <div className="bg-gray-50 border border-gray-200 rounded-lg p-4 flex items-start gap-3">
          <AlertCircle className="text-brand-aqua shrink-0 mt-0.5" size={18} />
          <div>
            <h4 className="font-semibold text-sm">{HECHOS_REALES.puntosSinGeocodificar} PDV pendientes de geocodificar</h4>
            <p className="text-xs text-gray-500 mt-1">Sin coordenada confirmada todavía. No se muestran en el mapa.</p>
          </div>
        </div>

        {/* Cumplimiento por ruta */}
        <div>
          <h3 className="font-bold mb-3 brand-font">Cumplimiento por ruta</h3>
          <div className="flex flex-col gap-2">
            {cumplimientoPorRutaEjemplo.map((r) => (
              <div key={r.ruta} className="flex items-center gap-3 text-sm">
                <span className="w-20 font-medium text-gray-700">{r.ruta}</span>
                <div className="flex-1 h-2 bg-gray-100 rounded-full overflow-hidden">
                  <div
                    className={`h-full ${r.porcentaje > 80 ? "bg-brand-green" : r.porcentaje > 60 ? "bg-brand-orange" : "bg-brand-red"}`}
                    style={{ width: `${r.porcentaje}%` }}
                  />
                </div>
                <span className="text-xs text-gray-500 w-16 text-right">{r.detalle}</span>
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* Área del mapa — placeholder honesto, sin foto ni datos falsos */}
      <div className="flex-1 relative bg-brand-warm-grey/40 flex items-center justify-center">
        <div
          className="absolute inset-0 opacity-[0.15]"
          style={{
            backgroundImage:
              "linear-gradient(#3B3B3B 1px, transparent 1px), linear-gradient(90deg, #3B3B3B 1px, transparent 1px)",
            backgroundSize: "32px 32px",
          }}
        />
        <div className="relative bg-white/95 border border-gray-200 rounded-2xl shadow-sm px-8 py-6 text-center max-w-sm">
          <div className="w-12 h-12 mx-auto mb-4 rounded-full bg-brand-aqua/10 flex items-center justify-center">
            <MapPinned className="text-brand-aqua" size={22} />
          </div>
          <h3 className="brand-font font-bold text-lg mb-2">Mapa interactivo — próxima fase</h3>
          <p className="text-sm text-gray-500 leading-relaxed">
            Aquí se integra MapLibre GL JS con clustering, capas y las rutas trazadas sobre los puntos reales de
            Supabase.
          </p>
        </div>
      </div>
    </div>
  );
}
