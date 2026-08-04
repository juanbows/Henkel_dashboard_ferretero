import { useMemo, useState } from "react";
import { AlertCircle, Store } from "lucide-react";
import { MapView } from "./MapView";
import { DetalleRutaPanel } from "./DetalleRutaPanel";
import { RUTAS, REGIONES, MESES_DISPONIBLES, PDV_POR_ESF, HECHOS_REALES } from "../data/datosEjemplo";

const TODAS_LAS_RUTAS = "TODAS";

export function CoverageView() {
  const [esf, setEsfState] = useState<string>(TODAS_LAS_RUTAS);
  const [region, setRegion] = useState<string>(REGIONES[0]);
  const [mes, setMes] = useState<string>(MESES_DISPONIBLES[0].valor);
  const [diaSeleccionado, setDiaSeleccionado] = useState<string | null>(null);

  // cambiar de ruta (o cerrar el panel) olvida el dia que se tenia elegido
  const setEsf = (nuevo: string) => {
    setEsfState(nuevo);
    setDiaSeleccionado(null);
  };

  const pdvDelFiltro = useMemo(() => {
    if (esf === TODAS_LAS_RUTAS) return HECHOS_REALES.totalPuntosVenta;
    return PDV_POR_ESF[esf as (typeof RUTAS)[number]] ?? 0;
  }, [esf]);

  return (
    <div className="flex-1 flex relative">
      {/* Panel izquierdo */}
      <div className="w-80 bg-white/90 backdrop-blur-md border-r border-gray-200 p-6 flex flex-col gap-6 z-10 shadow-lg shrink-0 overflow-y-auto">
        <div>
          <h2 className="brand-font text-2xl font-bold mb-1 text-text-body">Cobertura Bogotá</h2>
          <p className="text-sm text-gray-500">
            {HECHOS_REALES.totalPuntosVenta.toLocaleString("es-CO")} puntos de venta totales · {HECHOS_REALES.rutasActivas} rutas activas
          </p>
        </div>

        {/* Filtros */}
        <div className="flex flex-col gap-3">
          <div className="text-xs font-semibold uppercase tracking-wider text-gray-400">Filtros</div>

          <div className="flex flex-col gap-1">
            <label className="text-xs text-gray-500">ESF (ruta)</label>
            <select
              value={esf}
              onChange={(e) => setEsf(e.target.value)}
              className="border border-gray-200 rounded-md p-2 text-sm bg-white outline-none focus:ring-1 focus:ring-brand-aqua"
            >
              <option value={TODAS_LAS_RUTAS}>Todas las rutas ({RUTAS.length})</option>
              {RUTAS.map((r) => (
                <option key={r} value={r}>
                  {r}
                </option>
              ))}
            </select>
          </div>

          <div className="flex flex-col gap-1">
            <label className="text-xs text-gray-500">Región</label>
            <select
              value={region}
              onChange={(e) => setRegion(e.target.value)}
              className="border border-gray-200 rounded-md p-2 text-sm bg-white outline-none focus:ring-1 focus:ring-brand-aqua"
            >
              {REGIONES.map((r) => (
                <option key={r} value={r}>
                  {r}
                </option>
              ))}
            </select>
            {REGIONES.length === 1 && <p className="text-[11px] text-gray-400">Por ahora solo CENTRO está activo.</p>}
          </div>

          <div className="flex flex-col gap-1">
            <label className="text-xs text-gray-500">Mes</label>
            <select
              value={mes}
              onChange={(e) => setMes(e.target.value)}
              className="border border-gray-200 rounded-md p-2 text-sm bg-white outline-none focus:ring-1 focus:ring-brand-aqua capitalize"
            >
              {MESES_DISPONIBLES.map((m) => (
                <option key={m.valor} value={m.valor} className="capitalize">
                  {m.etiqueta}
                </option>
              ))}
            </select>
          </div>

          {/* PDV del ESF filtrado — dato real, consultado contra Supabase */}
          <div className="flex items-center gap-2 bg-brand-aqua/10 border border-brand-aqua/20 rounded-md px-3 py-2 mt-1">
            <Store className="text-brand-aqua shrink-0" size={16} />
            <span className="text-sm text-gray-700">
              <strong className="brand-font">{pdvDelFiltro.toLocaleString("es-CO")}</strong>{" "}
              {esf === TODAS_LAS_RUTAS ? "puntos de venta en total" : `puntos de venta en ${esf}`}
            </span>
          </div>
        </div>

        {/* Puntos sin geocodificar — dato real */}
        <div className="bg-gray-50 border border-gray-200 rounded-lg p-4 flex items-start gap-3">
          <AlertCircle className="text-brand-aqua shrink-0 mt-0.5" size={18} />
          <div>
            <h4 className="font-semibold text-sm">{HECHOS_REALES.puntosSinGeocodificar} PDV pendientes de geocodificar</h4>
            <p className="text-xs text-gray-500 mt-1">Sin coordenada confirmada todavía. No se muestran en el mapa.</p>
          </div>
        </div>
      </div>

      <MapView rutaSeleccionada={esf === TODAS_LAS_RUTAS ? "" : esf} diaSeleccionado={diaSeleccionado} />

      {esf !== TODAS_LAS_RUTAS && (
        <DetalleRutaPanel esf={esf} onCerrar={() => setEsf(TODAS_LAS_RUTAS)} onDiaSeleccionado={setDiaSeleccionado} />
      )}
    </div>
  );
}
