import { useEffect, useRef, useState } from "react";
import maplibregl from "maplibre-gl";
import "maplibre-gl/dist/maplibre-gl.css";
import { RUTAS } from "../data/datosEjemplo";

// Henkel Brand Hub — henkel-brand-hub.com/brand-design/colors.html
const HK_AQUA = "#005FBE";
const HK_DARK_BLUE = "#28325A";
const HK_RED = "#E1000F";

const ESTILO_MAPA = "https://tiles.openfreemap.org/styles/positron"; // gratis, sin API key
const CENTRO_BOGOTA: [number, number] = [-74.09, 4.65];

type PropiedadesPunto = {
  cliente_id: number;
  nombre: string;
  direccion: string;
  zona: string;
  codigo_ruta: string | null;
};

type RutaDia = Record<string, { fecha: string; puntos: { cliente_id: number; orden_visita: number }[] }>;

const RUTA_VACIA: GeoJSON.FeatureCollection = { type: "FeatureCollection", features: [] };

export function MapView() {
  const contenedorRef = useRef<HTMLDivElement>(null);
  const mapaRef = useRef<maplibregl.Map | null>(null);
  const puntosPorCliente = useRef<Map<number, [number, number]>>(new Map());
  const rutasDiaRef = useRef<RutaDia | null>(null);

  const [mapaListo, setMapaListo] = useState(false);
  const [capasListas, setCapasListas] = useState(false);
  const [totalPuntos, setTotalPuntos] = useState<number | null>(null);
  const [errorCarga, setErrorCarga] = useState<string | null>(null);
  const [capaPuntos, setCapaPuntos] = useState(true);
  const [capaRuta, setCapaRuta] = useState(true);
  const [rutaSeleccionada, setRutaSeleccionada] = useState<string>("");

  // Inicializa el mapa una sola vez.
  useEffect(() => {
    if (!contenedorRef.current) return;

    const mapa = new maplibregl.Map({
      container: contenedorRef.current,
      style: ESTILO_MAPA,
      center: CENTRO_BOGOTA,
      zoom: 10.4,
    });
    mapaRef.current = mapa;
    mapa.addControl(new maplibregl.NavigationControl(), "top-right");

    mapa.on("load", () => setMapaListo(true));

    return () => {
      mapa.remove();
      mapaRef.current = null;
    };
  }, []);

  // Carga los datos reales y arma las fuentes/capas una vez que el mapa está listo.
  useEffect(() => {
    if (!mapaListo) return;
    const mapa = mapaRef.current;
    if (!mapa) return;

    let cancelado = false;

    Promise.all([
      fetch("/data/puntos_venta.geojson").then((r) => {
        if (!r.ok) throw new Error("No se encontró puntos_venta.geojson — corre app/scripts/exportar_mapa.py");
        return r.json();
      }),
      fetch("/data/rutas_dia.json").then((r) => {
        if (!r.ok) throw new Error("No se encontró rutas_dia.json — corre app/scripts/exportar_mapa.py");
        return r.json();
      }),
    ])
      .then(([puntosGeojson, rutasDia]: [GeoJSON.FeatureCollection, RutaDia]) => {
        if (cancelado) return;
        rutasDiaRef.current = rutasDia;

        for (const f of puntosGeojson.features) {
          const props = f.properties as PropiedadesPunto;
          const [lon, lat] = (f.geometry as GeoJSON.Point).coordinates;
          puntosPorCliente.current.set(props.cliente_id, [lon, lat]);
        }
        setTotalPuntos(puntosGeojson.features.length);

        mapa.addSource("puntos-venta", {
          type: "geojson",
          data: puntosGeojson,
          cluster: true,
          clusterRadius: 50,
          clusterMaxZoom: 14,
        });

        mapa.addLayer({
          id: "clusters",
          type: "circle",
          source: "puntos-venta",
          filter: ["has", "point_count"],
          paint: {
            "circle-color": HK_DARK_BLUE,
            "circle-opacity": 0.85,
            "circle-radius": ["step", ["get", "point_count"], 14, 25, 18, 100, 24, 300, 30],
            "circle-stroke-width": 2,
            "circle-stroke-color": "#ffffff",
          },
        });

        mapa.addLayer({
          id: "clusters-conteo",
          type: "symbol",
          source: "puntos-venta",
          filter: ["has", "point_count"],
          layout: {
            "text-field": ["get", "point_count_abbreviated"],
            "text-size": 12,
            "text-font": ["Noto Sans Bold"],
          },
          paint: { "text-color": "#ffffff" },
        });

        mapa.addLayer({
          id: "puntos-individuales",
          type: "circle",
          source: "puntos-venta",
          filter: ["!", ["has", "point_count"]],
          paint: {
            "circle-color": HK_AQUA,
            "circle-radius": 5,
            "circle-stroke-width": 1.5,
            "circle-stroke-color": "#ffffff",
          },
        });

        // Fuentes de la ruta seleccionada — vacías hasta que se elija una.
        mapa.addSource("ruta-linea", { type: "geojson", data: RUTA_VACIA });
        mapa.addLayer({
          id: "ruta-linea",
          type: "line",
          source: "ruta-linea",
          paint: { "line-color": HK_DARK_BLUE, "line-width": 3 },
        });

        mapa.addSource("ruta-puntos", { type: "geojson", data: RUTA_VACIA });
        mapa.addLayer({
          id: "ruta-puntos",
          type: "circle",
          source: "ruta-puntos",
          paint: { "circle-color": HK_RED, "circle-radius": 7, "circle-stroke-width": 2, "circle-stroke-color": "#ffffff" },
        });
        mapa.addLayer({
          id: "ruta-puntos-orden",
          type: "symbol",
          source: "ruta-puntos",
          layout: { "text-field": ["get", "orden_visita"], "text-size": 11, "text-font": ["Noto Sans Bold"] },
          paint: { "text-color": "#ffffff" },
        });

        // Cluster: click para acercar.
        mapa.on("click", "clusters", (e) => {
          const features = mapa.queryRenderedFeatures(e.point, { layers: ["clusters"] });
          const clusterId = features[0]?.properties?.cluster_id;
          const source = mapa.getSource("puntos-venta") as maplibregl.GeoJSONSource;
          if (clusterId === undefined) return;
          source.getClusterExpansionZoom(clusterId).then((zoom) => {
            mapa.easeTo({ center: (features[0].geometry as GeoJSON.Point).coordinates as [number, number], zoom });
          });
        });

        // Punto individual: popup con datos reales.
        mapa.on("click", "puntos-individuales", (e) => {
          const f = e.features?.[0];
          if (!f) return;
          const p = f.properties as PropiedadesPunto;
          new maplibregl.Popup({ offset: 12 })
            .setLngLat((f.geometry as GeoJSON.Point).coordinates as [number, number])
            .setHTML(
              `<strong>${p.nombre}</strong><br/>${p.direccion ?? ""}<br/><span style="color:#6E767C">${p.zona ?? ""} · ${p.codigo_ruta ?? "sin ruta"}</span>`,
            )
            .addTo(mapa);
        });

        mapa.on("mouseenter", "clusters", () => (mapa.getCanvas().style.cursor = "pointer"));
        mapa.on("mouseleave", "clusters", () => (mapa.getCanvas().style.cursor = ""));
        mapa.on("mouseenter", "puntos-individuales", () => (mapa.getCanvas().style.cursor = "pointer"));
        mapa.on("mouseleave", "puntos-individuales", () => (mapa.getCanvas().style.cursor = ""));

        setCapasListas(true);
      })
      .catch((err) => setErrorCarga(err.message));

    return () => {
      cancelado = true;
    };
  }, [mapaListo]);

  // Redibuja la ruta seleccionada cuando cambia.
  useEffect(() => {
    const mapa = mapaRef.current;
    if (!mapa || !capasListas) return;
    const lineaSource = mapa.getSource("ruta-linea") as maplibregl.GeoJSONSource | undefined;
    const puntosSource = mapa.getSource("ruta-puntos") as maplibregl.GeoJSONSource | undefined;
    if (!lineaSource || !puntosSource) return;

    const rutaDia = rutasDiaRef.current?.[rutaSeleccionada];
    if (!rutaSeleccionada || !rutaDia) {
      lineaSource.setData(RUTA_VACIA);
      puntosSource.setData(RUTA_VACIA);
      return;
    }

    const ordenados = [...rutaDia.puntos].sort((a, b) => a.orden_visita - b.orden_visita);
    const coords = ordenados
      .map((p) => puntosPorCliente.current.get(p.cliente_id))
      .filter((c): c is [number, number] => !!c);

    lineaSource.setData({
      type: "FeatureCollection",
      features: [{ type: "Feature", geometry: { type: "LineString", coordinates: coords }, properties: {} }],
    });
    type PuntoRutaFeature = GeoJSON.Feature<GeoJSON.Point, { orden_visita: number }>;
    puntosSource.setData({
      type: "FeatureCollection",
      features: ordenados
        .map((p): PuntoRutaFeature | null => {
          const coord = puntosPorCliente.current.get(p.cliente_id);
          if (!coord) return null;
          return {
            type: "Feature",
            geometry: { type: "Point", coordinates: coord },
            properties: { orden_visita: p.orden_visita },
          };
        })
        .filter((f): f is PuntoRutaFeature => f !== null),
    });

    if (coords.length) {
      const bounds = coords.reduce(
        (b, c) => b.extend(c),
        new maplibregl.LngLatBounds(coords[0], coords[0]),
      );
      mapa.fitBounds(bounds, { padding: 80, maxZoom: 15 });
    }
  }, [rutaSeleccionada, capasListas]);

  // Muestra/oculta capas según los checkboxes.
  useEffect(() => {
    const mapa = mapaRef.current;
    if (!mapa || !capasListas) return;
    const visibilidad = capaPuntos ? "visible" : "none";
    for (const id of ["clusters", "clusters-conteo", "puntos-individuales"]) {
      mapa.setLayoutProperty(id, "visibility", visibilidad);
    }
  }, [capaPuntos, capasListas]);

  useEffect(() => {
    const mapa = mapaRef.current;
    if (!mapa || !capasListas) return;
    const visibilidad = capaRuta ? "visible" : "none";
    for (const id of ["ruta-linea", "ruta-puntos", "ruta-puntos-orden"]) {
      mapa.setLayoutProperty(id, "visibility", visibilidad);
    }
  }, [capaRuta, capasListas]);

  return (
    <div className="flex-1 relative">
      <div ref={contenedorRef} className="w-full h-full" />

      {errorCarga && (
        <div className="absolute inset-0 flex items-center justify-center bg-white/90">
          <div className="text-center max-w-sm px-6">
            <p className="font-semibold text-gray-700 mb-1">No se pudieron cargar los puntos</p>
            <p className="text-sm text-gray-500">{errorCarga}</p>
          </div>
        </div>
      )}

      {/* Panel de capas y rutas */}
      <div className="absolute top-3 left-3 bg-white/95 backdrop-blur rounded-lg shadow-sm border border-gray-200 p-3 flex flex-col gap-2 text-sm w-56">
        <div className="text-xs font-semibold uppercase tracking-wider text-gray-400">Capas</div>
        <label className="flex items-center gap-2">
          <input type="checkbox" checked={capaPuntos} onChange={(e) => setCapaPuntos(e.target.checked)} />
          Puntos de venta {totalPuntos !== null && <span className="text-gray-400">({totalPuntos.toLocaleString("es-CO")})</span>}
        </label>
        <label className="flex items-center gap-2">
          <input type="checkbox" checked={capaRuta} onChange={(e) => setCapaRuta(e.target.checked)} />
          Ruta trazada
        </label>

        <div className="text-xs font-semibold uppercase tracking-wider text-gray-400 mt-2">Ruta a trazar</div>
        <select
          value={rutaSeleccionada}
          onChange={(e) => setRutaSeleccionada(e.target.value)}
          className="border border-gray-200 rounded-md p-1.5 text-sm bg-white outline-none focus:ring-1 focus:ring-brand-aqua"
        >
          <option value="">Ninguna</option>
          {RUTAS.map((r) => (
            <option key={r} value={r}>
              {r}
            </option>
          ))}
        </select>
      </div>

      {/* Leyenda */}
      <div className="absolute bottom-3 right-3 bg-white/95 backdrop-blur rounded-lg shadow-sm border border-gray-200 p-3 flex flex-col gap-1.5 text-xs text-gray-600">
        <div className="flex items-center gap-2">
          <span className="w-2.5 h-2.5 rounded-full inline-block" style={{ background: HK_DARK_BLUE }} />
          Agrupación de puntos
        </div>
        <div className="flex items-center gap-2">
          <span className="w-2.5 h-2.5 rounded-full inline-block" style={{ background: HK_AQUA }} />
          Punto de venta
        </div>
        <div className="flex items-center gap-2">
          <span className="w-2.5 h-2.5 rounded-full inline-block" style={{ background: HK_RED }} />
          Parada de la ruta trazada
        </div>
      </div>
    </div>
  );
}
