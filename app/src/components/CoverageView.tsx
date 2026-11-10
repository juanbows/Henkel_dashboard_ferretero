import { useEffect, useMemo, useState } from "react";
import { CheckCircle2, ChevronDown, MapPinOff, Store } from "lucide-react";
import { AvisoError } from "./ui";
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
  // Parada sobre la que está el cursor en el panel de ruta: se resalta en el mapa.
  const [paradaResaltada, setParadaResaltada] = useState<number | null>(null);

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
    setParadaResaltada(null);
  };

  const pdvDelFiltro = esf === TODAS_LAS_RUTAS ? (resumen?.totalPuntosVenta ?? 0) : (pdvRutaMes ?? 0);

  const etiquetaMes = MESES_DISPONIBLES.find((m) => m.valor === mes)?.etiqueta ?? mes;
  const cargandoCifra = !errorApi && (esf === TODAS_LAS_RUTAS ? resumen === null : pdvRutaMes === null);
  // Mientras llegan las rutas, la regional elegida igual tiene que verse en el
  // selector (antes caía a "Todas las regionales" aunque el filtro fuera Centro).
  const opcionesRegional = regionales.length ? regionales : regional ? [regional] : [];

  return (
    <div className="flex-1 flex relative min-w-0">
      {/* Panel izquierdo */}
      <aside className="w-80 bg-white border-r border-gray-200 flex flex-col z-10 shrink-0 overflow-y-auto">
        <div className="px-6 pt-6 pb-5 border-b border-gray-100">
          <p className="text-xs font-semibold uppercase tracking-wider text-gray-400">Cobertura</p>
          <h2 className="brand-font text-xl font-bold text-text-body mt-0.5">{etiquetaRegional(regional)}</h2>

          {/* Cifra clave del filtro. Con ruta elegida es el rutero real de ese
              mes puntual (mismo criterio que usa el mapa), no el histórico. */}
          <div className="mt-4 rounded-xl bg-brand-navy text-white p-4 shadow-[0_8px_20px_-12px_rgba(40,50,90,0.8)]">
            <div className="flex items-center gap-1.5 text-xs text-white/75">
              <Store size={14} />
              {esf === TODAS_LAS_RUTAS ? "Puntos de venta en rutero" : `Puntos de venta de ${esf}`}
            </div>
            {cargandoCifra ? (
              <span className="mt-1.5 block h-8 w-28 rounded-md bg-white/15 motion-safe:animate-pulse" aria-label="Cargando" />
            ) : (
              <div className="brand-font cifra text-3xl font-bold mt-0.5">{pdvDelFiltro.toLocaleString("es-CO")}</div>
            )}
            {/* items-baseline: el número va en letra más grande; sin esto el mes
                quedaba más arriba que "rutas". */}
            <div className="mt-3 pt-3 border-t border-white/15 flex items-baseline gap-5 text-xs text-white/75">
              <span>
                <strong className="cifra text-sm text-white">{rutasRegional.length || "…"}</strong> rutas
              </span>
              <span className="capitalize">{etiquetaMes}</span>
            </div>
          </div>
        </div>

        <div className="p-6 flex flex-col gap-4">
          {errorApi && <AvisoError compacto />}

          <div className="text-xs font-semibold uppercase tracking-wider text-gray-400">Filtros</div>

          <Campo etiqueta="ESF (ruta)">
            <select value={esf} onChange={(e) => setEsf(e.target.value)} className={CLASE_SELECT}>
              <option value={TODAS_LAS_RUTAS}>
                {rutas.length || errorApi ? `Todas las rutas (${rutasRegional.length})` : "Cargando rutas…"}
              </option>
              {rutasRegional.map((r) => (
                <option key={r.codigo_ruta} value={r.codigo_ruta}>
                  {r.codigo_ruta}
                  {!regional && r.regional ? ` · ${etiquetaRegional(r.regional)}` : ""}
                  {r.pdv_count === 0 ? " · sin rutero" : ""}
                </option>
              ))}
            </select>
          </Campo>

          <Campo etiqueta="Regional">
            <select value={regional} onChange={(e) => cambiarRegional(e.target.value)} className={CLASE_SELECT}>
              <option value={TODAS_LAS_REGIONALES}>{etiquetaRegional(TODAS_LAS_REGIONALES)}</option>
              {opcionesRegional.map((r) => (
                <option key={r} value={r}>
                  {etiquetaRegional(r)}
                </option>
              ))}
            </select>
          </Campo>

          <Campo etiqueta="Mes">
            <select value={mes} onChange={(e) => onCambiarMes(e.target.value)} className={`${CLASE_SELECT} capitalize`}>
              {MESES_DISPONIBLES.map((m) => (
                <option key={m.valor} value={m.valor} className="capitalize">
                  {m.etiqueta}
                </option>
              ))}
            </select>
          </Campo>

          {/* Puntos sin coordenada: es algo a resolver, así que va en tono de atención. */}
          {resumen && (
            <div
              className={`rounded-xl border p-4 flex items-start gap-3 animar-aparecer ${
                resumen.puntosSinGeocodificar === 0
                  ? "bg-positive-bg border-positive/20"
                  : "bg-warning-bg border-warning/20"
              }`}
            >
              {resumen.puntosSinGeocodificar === 0 ? (
                <CheckCircle2 className="text-positive shrink-0 mt-0.5" size={18} />
              ) : (
                <MapPinOff className="text-warning shrink-0 mt-0.5" size={18} />
              )}
              <div>
                <h4 className={`font-semibold text-sm ${resumen.puntosSinGeocodificar === 0 ? "text-positive" : "text-warning"}`}>
                  {resumen.puntosSinGeocodificar === 0
                    ? "Todos los puntos están en el mapa"
                    : `${resumen.puntosSinGeocodificar} puntos sin ubicar en el mapa`}
                </h4>
                <p className="text-xs text-gray-600 mt-1 leading-relaxed">
                  {resumen.puntosSinGeocodificar === 0
                    ? "Cada punto del rutero tiene coordenada."
                    : "Están en el rutero, pero todavía no tienen una coordenada confirmada."}
                </p>
              </div>
            </div>
          )}
        </div>
      </aside>

      <MapView
        rutaSeleccionada={esf === TODAS_LAS_RUTAS ? "" : esf}
        regional={regional}
        mes={mes}
        diaSeleccionado={diaSeleccionado}
        paradaResaltada={paradaResaltada}
      />

      {esf !== TODAS_LAS_RUTAS && (
        <DetalleRutaPanel
          key={esf}
          esf={esf}
          mes={mes}
          onCerrar={() => setEsf(TODAS_LAS_RUTAS)}
          onDiaSeleccionado={setDiaSeleccionado}
          onResaltarParada={setParadaResaltada}
        />
      )}
    </div>
  );
}

const CLASE_SELECT =
  "w-full appearance-none rounded-lg border border-gray-300 bg-white pl-3 pr-9 py-2.5 text-sm text-text-body shadow-sm outline-none transition-colors hover:border-gray-400 focus:border-brand-aqua focus:ring-2 focus:ring-brand-aqua/20";

function Campo({ etiqueta, children }: { etiqueta: string; children: React.ReactNode }) {
  return (
    <label className="flex flex-col gap-1.5">
      <span className="text-xs font-medium text-gray-600">{etiqueta}</span>
      <span className="relative block">
        {children}
        <ChevronDown size={16} className="pointer-events-none absolute right-3 top-1/2 -translate-y-1/2 text-gray-400" />
      </span>
    </label>
  );
}
