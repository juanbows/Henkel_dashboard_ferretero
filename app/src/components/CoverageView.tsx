import { useEffect, useMemo, useState } from "react";
import { AlertCircle, Store } from "lucide-react";
import { MapView } from "./MapView";
import { DetalleRutaPanel } from "./DetalleRutaPanel";
import { MESES_DISPONIBLES } from "../data/datosEjemplo";
import { TODAS_LAS_REGIONALES, etiquetaRegional, ordenarRegionales } from "../data/regionales";
import { fetchRutas, fetchResumen, fetchPuntosVenta, type RutaResumen, type Resumen } from "../api";

const TODAS_LAS_RUTAS = "TODAS";

export function CoverageView({
  mes,
  onCambiarMes,
  regional,
  onCambiarRegional,
}: {
  mes: string;
  onCambiarMes: (mes: string) => void;
  regional: string;
  onCambiarRegional: (regional: string) => void;
}) {
  const [esf, setEsfState] = useState<string>(TODAS_LAS_RUTAS);
  const [diaSeleccionado, setDiaSeleccionado] = useState<string | null>(null);

  // Rutas y conteos reales, del backend — no más constantes fijas en el frontend.
  const [rutas, setRutas] = useState<RutaResumen[]>([]);
  const [resumen, setResumen] = useState<Resumen | null>(null);
  const [errorApi, setErrorApi] = useState<string | null>(null);
  // PDV de la ruta filtrada, EN ESE MES puntual (no el total histórico de la
  // ruta) — mismo criterio real que usa el mapa (v_puntos_venta_ruta_mes).
  const [pdvRutaMes, setPdvRutaMes] = useState<number | null>(null);

  useEffect(() => {
    fetchRutas()
      .then(setRutas)
      .catch((err) => setErrorApi(err.message));
  }, []);

  // Conteos (PDV en rutero / sin coordenada) de la regional elegida.
  useEffect(() => {
    let cancelado = false;
    setResumen(null);
    fetchResumen(regional || undefined)
      .then((res) => {
        if (!cancelado) setResumen(res);
      })
      .catch((err) => {
        if (!cancelado) setErrorApi(err.message);
      });
    return () => {
      cancelado = true;
    };
  }, [regional]);

  const regionales = useMemo(() => ordenarRegionales(rutas.map((r) => r.regional).filter((r): r is string => !!r)), [rutas]);
  const rutasRegional = useMemo(
    () => (regional ? rutas.filter((r) => r.regional === regional) : rutas),
    [rutas, regional],
  );

  // Cambiar de regional suelta la ruta elegida si ya no pertenece a ella.
  const cambiarRegional = (nueva: string) => {
    onCambiarRegional(nueva);
    if (esf !== TODAS_LAS_RUTAS && nueva && rutas.find((r) => r.codigo_ruta === esf)?.regional !== nueva) {
      setEsf(TODAS_LAS_RUTAS);
    }
  };

  useEffect(() => {
    if (esf === TODAS_LAS_RUTAS) {
      setPdvRutaMes(null);
      return;
    }
    let cancelado = false;
    setPdvRutaMes(null);
    fetchPuntosVenta(esf, mes)
      .then((geojson) => {
        if (!cancelado) setPdvRutaMes(geojson.features.length);
      })
      .catch(() => {
        if (!cancelado) setPdvRutaMes(0);
      });
    return () => {
      cancelado = true;
    };
  }, [esf, mes]);

  // cambiar de ruta (o cerrar el panel) olvida el dia que se tenia elegido
  const setEsf = (nuevo: string) => {
    setEsfState(nuevo);
    setDiaSeleccionado(null);
  };

  const pdvDelFiltro = esf === TODAS_LAS_RUTAS ? (resumen?.totalPuntosVenta ?? 0) : (pdvRutaMes ?? 0);

  return (
    <div className="flex-1 flex relative">
      {/* Panel izquierdo */}
      <div className="w-80 bg-white/90 backdrop-blur-md border-r border-gray-200 p-6 flex flex-col gap-6 z-10 shadow-lg shrink-0 overflow-y-auto">
        <div>
          <h2 className="brand-font text-2xl font-bold mb-1 text-text-body">Cobertura {etiquetaRegional(regional)}</h2>
          <p className="text-sm text-gray-500">
            {resumen ? resumen.totalPuntosVenta.toLocaleString("es-CO") : "…"} puntos de venta en rutero · {rutasRegional.length || "…"} rutas
          </p>
        </div>

        {errorApi && (
          <div className="bg-brand-red/5 border border-brand-red/20 rounded-lg p-3 text-xs text-brand-red">
            No se pudo conectar con el backend ({errorApi}). Corré <code>cd app/api && uvicorn index:app --reload --port 8000</code>.
          </div>
        )}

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
              <option value={TODAS_LAS_RUTAS}>Todas las rutas ({rutasRegional.length})</option>
              {rutasRegional.map((r) => (
                <option key={r.codigo_ruta} value={r.codigo_ruta}>
                  {r.codigo_ruta}
                  {!regional && r.regional ? ` · ${etiquetaRegional(r.regional)}` : ""}
                  {r.pdv_count === 0 ? " · sin rutero" : ""}
                </option>
              ))}
            </select>
          </div>

          <div className="flex flex-col gap-1">
            <label className="text-xs text-gray-500">Regional</label>
            <select
              value={regional}
              onChange={(e) => cambiarRegional(e.target.value)}
              className="border border-gray-200 rounded-md p-2 text-sm bg-white outline-none focus:ring-1 focus:ring-brand-aqua"
            >
              <option value={TODAS_LAS_REGIONALES}>{etiquetaRegional(TODAS_LAS_REGIONALES)}</option>
              {regionales.map((r) => (
                <option key={r} value={r}>
                  {etiquetaRegional(r)}
                </option>
              ))}
            </select>
          </div>

          <div className="flex flex-col gap-1">
            <label className="text-xs text-gray-500">Mes</label>
            <select
              value={mes}
              onChange={(e) => onCambiarMes(e.target.value)}
              className="border border-gray-200 rounded-md p-2 text-sm bg-white outline-none focus:ring-1 focus:ring-brand-aqua capitalize"
            >
              {MESES_DISPONIBLES.map((m) => (
                <option key={m.valor} value={m.valor} className="capitalize">
                  {m.etiqueta}
                </option>
              ))}
            </select>
          </div>

          {/* PDV del ESF filtrado — dato real, vía el backend. Con ruta
              elegida, es el rutero real de ese mes puntual (mismo criterio
              que usa el mapa), no el histórico total de la ruta. */}
          <div className="flex items-center gap-2 bg-brand-aqua/10 border border-brand-aqua/20 rounded-md px-3 py-2 mt-1">
            <Store className="text-brand-aqua shrink-0" size={16} />
            <span className="text-sm text-gray-700">
              <strong className="brand-font">{pdvDelFiltro.toLocaleString("es-CO")}</strong>{" "}
              {esf === TODAS_LAS_RUTAS ? "puntos de venta en rutero" : `puntos de venta en ${esf} ese mes`}
            </span>
          </div>
        </div>

        {/* Puntos sin geocodificar — dato real */}
        {resumen && (
          <div className="bg-gray-50 border border-gray-200 rounded-lg p-4 flex items-start gap-3">
            <AlertCircle className="text-brand-aqua shrink-0 mt-0.5" size={18} />
            <div>
              <h4 className="font-semibold text-sm">
                {resumen.puntosSinGeocodificar === 0
                  ? "100% de los puntos tienen coordenada"
                  : `${resumen.puntosSinGeocodificar} PDV pendientes de geocodificar`}
              </h4>
              <p className="text-xs text-gray-500 mt-1">
                {resumen.puntosSinGeocodificar === 0
                  ? "Todos los puntos activos se muestran en el mapa."
                  : "Están en el rutero pero sin coordenada confirmada todavía. No se muestran en el mapa."}
              </p>
            </div>
          </div>
        )}
      </div>

      <MapView
        rutaSeleccionada={esf === TODAS_LAS_RUTAS ? "" : esf}
        regional={regional}
        mes={mes}
        diaSeleccionado={diaSeleccionado}
      />

      {esf !== TODAS_LAS_RUTAS && (
        <DetalleRutaPanel esf={esf} mes={mes} onCerrar={() => setEsf(TODAS_LAS_RUTAS)} onDiaSeleccionado={setDiaSeleccionado} />
      )}
    </div>
  );
}
