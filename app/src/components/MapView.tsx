import { useEffect, useRef, useState } from "react";
import maplibregl from "maplibre-gl";
import "maplibre-gl/dist/maplibre-gl.css";
import { fetchPuntosVenta, fetchRecorrido, type Recorrido } from "../api";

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

const RUTA_VACIA: GeoJSON.FeatureCollection = { type: "FeatureCollection", features: [] };

const formatoFechaCorta = (iso: string) => {
  const f = new Date(iso + "T00:00:00");
  return f.toLocaleDateString("es-CO", { day: "numeric", month: "short" });
};

export function MapView({
  rutaSeleccionada,
  diaSeleccionado,
}: {
  rutaSeleccionada: string;
  diaSeleccionado: string | null;
}) {
  const contenedorRef = useRef<HTMLDivElement>(null);
  const mapaRef = useRef<maplibregl.Map | null>(null);
  const puntosPorCliente = useRef<Map<number, [number, number]>>(new Map());
  const puntosGeojsonRef = useRef<GeoJSON.FeatureCollection | null>(null);
  const recorridoCacheRef = useRef<Map<string, Recorrido | null>>(new Map());

  const [mapaListo, setMapaListo] = useState(false);
  const [capasListas, setCapasListas] = useState(false);
  const [errorCarga, setErrorCarga] = useState<string | null>(null);
  const [diaSinDatosReales, setDiaSinDatosReales] = useState<{ fechaPedida: string; fechaReal: string } | null>(null);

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

    fetchPuntosVenta()
      .then((puntosGeojson) => {
        if (cancelado) return;
        puntosGeojsonRef.current = puntosGeojson;

        for (const f of puntosGeojson.features) {
          const props = f.properties as PropiedadesPunto;
          const [lon, lat] = (f.geometry as GeoJSON.Point).coordinates;
          puntosPorCliente.current.set(props.cliente_id, [lon, lat]);
        }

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

  // Filtra que puntos de venta se muestran (y por lo tanto como agrupan) segun el ESF elegido.
  useEffect(() => {
    const mapa = mapaRef.current;
    const geojson = puntosGeojsonRef.current;
    if (!mapa || !capasListas || !geojson) return;
    const puntosVentaSource = mapa.getSource("puntos-venta") as maplibregl.GeoJSONSource | undefined;
    if (!puntosVentaSource) return;

    if (!rutaSeleccionada) {
      puntosVentaSource.setData(geojson);
    } else {
      puntosVentaSource.setData({
        type: "FeatureCollection",
        features: geojson.features.filter((f) => f.properties?.codigo_ruta === rutaSeleccionada),
      });
    }
  }, [rutaSeleccionada, capasListas]);

  // Redibuja la ruta trazada cuando cambia el ESF filtrado (viene del panel izquierdo).
  // El recorrido real se pide al backend por ruta, bajo demanda, y se cachea en memoria.
  useEffect(() => {
    const mapa = mapaRef.current;
    if (!mapa || !capasListas) return;
    const lineaSource = mapa.getSource("ruta-linea") as maplibregl.GeoJSONSource | undefined;
    const puntosSource = mapa.getSource("ruta-puntos") as maplibregl.GeoJSONSource | undefined;
    if (!lineaSource || !puntosSource) return;

    if (!rutaSeleccionada) {
      lineaSource.setData(RUTA_VACIA);
      puntosSource.setData(RUTA_VACIA);
      setDiaSinDatosReales(null);
      return;
    }

    let cancelado = false;

    const dibujar = (rutaDia: Recorrido | null) => {
      if (cancelado) return;

      if (!rutaDia) {
        lineaSource.setData(RUTA_VACIA);
        puntosSource.setData(RUTA_VACIA);
        setDiaSinDatosReales(null);
        return;
      }

      // Solo tenemos el trazado real de UN dia por ruta (el "mejor dia", el
      // de mas puntos); el resto del rutero mensual en el panel es de
      // ejemplo y no tiene cliente_id real para ubicar en el mapa. Si el dia
      // elegido no es ese, se avisa en vez de inventar un trazado.
      if (diaSeleccionado && diaSeleccionado !== rutaDia.fecha) {
        lineaSource.setData(RUTA_VACIA);
        puntosSource.setData(RUTA_VACIA);
        setDiaSinDatosReales({ fechaPedida: diaSeleccionado, fechaReal: rutaDia.fecha });
        return;
      }
      setDiaSinDatosReales(null);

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
    };

    const cacheada = recorridoCacheRef.current.get(rutaSeleccionada);
    if (cacheada !== undefined) {
      dibujar(cacheada);
      return;
    }

    fetchRecorrido(rutaSeleccionada)
      .then((r) => {
        recorridoCacheRef.current.set(rutaSeleccionada, r);
        dibujar(r);
      })
      .catch(() => {
        // 404 (ruta sin recorrido cargado) u otro error de red — no hay trazado, no se inventa.
        recorridoCacheRef.current.set(rutaSeleccionada, null);
        dibujar(null);
      });

    return () => {
      cancelado = true;
    };
  }, [rutaSeleccionada, diaSeleccionado, capasListas]);

  // El mapa reacciona a cambios de tamaño del contenedor (ej. al abrir el panel de detalle).
  useEffect(() => {
    const mapa = mapaRef.current;
    if (!mapa || !contenedorRef.current) return;
    const observador = new ResizeObserver(() => mapa.resize());
    observador.observe(contenedorRef.current);
    return () => observador.disconnect();
  }, []);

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

      {diaSinDatosReales && (
        <div className="absolute top-3 left-1/2 -translate-x-1/2 bg-white shadow-md border border-gray-200 rounded-lg px-4 py-2 text-xs text-gray-600 max-w-sm text-center">
          Todavía no hay puntos reales para <strong>{formatoFechaCorta(diaSinDatosReales.fechaPedida)}</strong> — el
          único día con recorrido real cargado para {rutaSeleccionada} es{" "}
          <strong>{formatoFechaCorta(diaSinDatosReales.fechaReal)}</strong>.
        </div>
      )}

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
        {rutaSeleccionada && (
          <div className="flex items-center gap-2">
            <span className="w-2.5 h-2.5 rounded-full inline-block" style={{ background: HK_RED }} />
            Parada de {rutaSeleccionada}
          </div>
        )}
      </div>
    </div>
  );
}
