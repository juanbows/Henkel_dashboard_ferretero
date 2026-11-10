import { useEffect, useRef, useState } from "react";
import maplibregl from "maplibre-gl";
import "maplibre-gl/dist/maplibre-gl.css";
import { fetchPuntosVenta, fetchRecorrido, type Recorrido } from "../api";
import { ChevronDown } from "lucide-react";
import { ocultarPantallaCarga, pasoDeCarga } from "../pantallaCarga";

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

const sinMovimiento = () => window.matchMedia?.("(prefers-reduced-motion: reduce)").matches ?? false;

// Flecha de dirección para el recorrido (se dibuja una vez en un canvas, sin
// depender de las fuentes del estilo del mapa).
function imagenFlecha() {
  const lado = 24;
  const lienzo = document.createElement("canvas");
  lienzo.width = lado;
  lienzo.height = lado;
  const g = lienzo.getContext("2d")!;
  g.strokeStyle = HK_DARK_BLUE;
  g.lineWidth = 3.2;
  g.lineCap = "round";
  g.lineJoin = "round";
  g.beginPath();
  g.moveTo(9, 6);
  g.lineTo(16, 12);
  g.lineTo(9, 18);
  g.stroke();
  return g.getImageData(0, 0, lado, lado);
}

type PuntoRutaFeature = GeoJSON.Feature<GeoJSON.Point, { orden_visita: number }>;
const coleccion = (features: GeoJSON.Feature[]): GeoJSON.FeatureCollection => ({ type: "FeatureCollection", features });
const linea = (coords: [number, number][]): GeoJSON.FeatureCollection =>
  coleccion(coords.length >= 2 ? [{ type: "Feature", geometry: { type: "LineString", coordinates: coords }, properties: {} }] : []);

// Encuadra el mapa a los puntos visibles. Desde que hay rutas fuera de
// Bogotá (Costa, Cali, Medellín, Santander), quedarse en el centro fijo de Bogotá al
// elegir una ruta o regional mostraba un mapa vacío.
function encuadrar(mapa: maplibregl.Map, geojson: GeoJSON.FeatureCollection) {
  const coords = geojson.features
    .filter((f) => f.geometry.type === "Point")
    .map((f) => (f.geometry as GeoJSON.Point).coordinates as [number, number]);
  if (!coords.length) return;
  const bounds = coords.reduce((b, c) => b.extend(c), new maplibregl.LngLatBounds(coords[0], coords[0]));
  mapa.fitBounds(bounds, { padding: 60, maxZoom: 14, duration: 600 });
}

export function MapView({
  rutaSeleccionada,
  regional,
  mes,
  diaSeleccionado,
  paradaResaltada = null,
}: {
  rutaSeleccionada: string;
  /** "" = todas las regionales */
  regional: string;
  mes: string;
  diaSeleccionado: string | null;
  /** cliente_id sobre el que está el cursor en el panel de ruta */
  paradaResaltada?: number | null;
}) {
  const contenedorRef = useRef<HTMLDivElement>(null);
  const mapaRef = useRef<maplibregl.Map | null>(null);
  const puntosPorCliente = useRef<Map<number, [number, number]>>(new Map());
  const puntosGeojsonRef = useRef<GeoJSON.FeatureCollection | null>(null);
  const recorridoCacheRef = useRef<Map<string, Recorrido | null>>(new Map());

  const [mapaListo, setMapaListo] = useState(false);
  const [capasListas, setCapasListas] = useState(false);
  const [errorCarga, setErrorCarga] = useState<string | null>(null);
  const [errorRecorrido, setErrorRecorrido] = useState(false);
  // Pidiendo los puntos de otra ruta, regional o mes: con más de 1 MB en el
  // listado completo, el mapa quedaba quieto unos segundos sin dar señal.
  const [cargandoPuntos, setCargandoPuntos] = useState(false);
  const [leyendaAbierta, setLeyendaAbierta] = useState(true);
  const animacionRef = useRef<number | null>(null);

  // Inicializa el mapa una sola vez.
  useEffect(() => {
    if (!contenedorRef.current) return;

    const mapa = new maplibregl.Map({
      container: contenedorRef.current,
      style: ESTILO_MAPA,
      center: CENTRO_BOGOTA,
      zoom: 10.4,
      // Créditos plegados en un botón (i): la barra completa tapaba la leyenda.
      attributionControl: { compact: true },
    });
    mapaRef.current = mapa;
    mapa.addControl(new maplibregl.NavigationControl(), "top-right");

    mapa.on("load", () => {
      // Los créditos arrancan desplegados aun en modo compacto; se pliegan al
      // botón (i) para no tapar la leyenda cuando el mapa queda angosto.
      mapa.getContainer().querySelector(".maplibregl-ctrl-attrib")?.classList.remove("maplibregl-compact-show");
      pasoDeCarga("Cargando los puntos de venta…");
      setMapaListo(true);
    });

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
        pasoDeCarga("Ubicando los puntos en el mapa…");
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
            // Más oscuro cuanto más grande: se lee la densidad de un vistazo.
            "circle-color": ["step", ["get", "point_count"], "#5A6796", 25, "#3D4979", 100, HK_DARK_BLUE],
            "circle-opacity": 0.9,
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
        // Recorrido del día: línea fina con borde blanco (se lee sobre cualquier
        // calle), flechas de dirección y paradas numeradas en rojo de marca.
        mapa.addSource("ruta-linea", { type: "geojson", data: RUTA_VACIA });
        mapa.addLayer({
          id: "ruta-linea-borde",
          type: "line",
          source: "ruta-linea",
          layout: { "line-cap": "round", "line-join": "round" },
          paint: { "line-color": "#ffffff", "line-width": 6, "line-opacity": 0.9 },
        });
        mapa.addLayer({
          id: "ruta-linea",
          type: "line",
          source: "ruta-linea",
          layout: { "line-cap": "round", "line-join": "round" },
          paint: { "line-color": HK_DARK_BLUE, "line-width": 2.5, "line-opacity": 0.8 },
        });
        if (!mapa.hasImage("flecha-ruta")) mapa.addImage("flecha-ruta", imagenFlecha(), { pixelRatio: 2 });
        mapa.addLayer({
          id: "ruta-flechas",
          type: "symbol",
          source: "ruta-linea",
          layout: {
            "symbol-placement": "line",
            "symbol-spacing": 80,
            "icon-image": "flecha-ruta",
            "icon-allow-overlap": true,
            "icon-rotation-alignment": "map",
          },
        });

        mapa.addSource("ruta-resaltada", { type: "geojson", data: RUTA_VACIA });
        mapa.addLayer({
          id: "ruta-resaltada",
          type: "circle",
          source: "ruta-resaltada",
          paint: {
            "circle-color": HK_RED,
            "circle-opacity": 0.18,
            "circle-radius": 18,
            "circle-stroke-width": 2,
            "circle-stroke-color": HK_RED,
          },
        });

        mapa.addSource("ruta-puntos", { type: "geojson", data: RUTA_VACIA });
        mapa.addLayer({
          id: "ruta-puntos",
          type: "circle",
          source: "ruta-puntos",
          paint: { "circle-color": HK_RED, "circle-radius": 9, "circle-stroke-width": 2, "circle-stroke-color": "#ffffff" },
        });
        mapa.addLayer({
          id: "ruta-puntos-orden",
          type: "symbol",
          source: "ruta-puntos",
          layout: {
            "text-field": ["get", "orden_visita"],
            "text-size": 11,
            "text-font": ["Noto Sans Bold"],
            "text-allow-overlap": true,
          },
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

        // Punto individual: popup con datos reales + link a Google Maps con
        // la coordenada exacta del punto (mas confiable que buscar por texto
        // de direccion, que puede venir mal formateado).
        mapa.on("click", "puntos-individuales", (e) => {
          const f = e.features?.[0];
          if (!f) return;
          const p = f.properties as PropiedadesPunto;
          const [lon, lat] = (f.geometry as GeoJSON.Point).coordinates as [number, number];
          const urlMaps = `https://www.google.com/maps/search/?api=1&query=${lat},${lon}`;
          new maplibregl.Popup({ offset: 12 })
            .setLngLat([lon, lat])
            .setHTML(
              `<strong>${p.nombre}</strong><br/>${p.direccion ?? ""}<br/><span style="color:#6E767C">${p.zona ?? ""} · ${p.codigo_ruta ?? "sin ruta"}</span>` +
                `<br/><a href="${urlMaps}" target="_blank" rel="noopener noreferrer" style="color:#005FBE;font-weight:600">Abrir en Google Maps →</a>`,
            )
            .addTo(mapa);
        });

        mapa.on("mouseenter", "clusters", () => (mapa.getCanvas().style.cursor = "pointer"));
        mapa.on("mouseleave", "clusters", () => (mapa.getCanvas().style.cursor = ""));
        mapa.on("mouseenter", "puntos-individuales", () => (mapa.getCanvas().style.cursor = "pointer"));
        mapa.on("mouseleave", "puntos-individuales", () => (mapa.getCanvas().style.cursor = ""));

        setCapasListas(true);
      })
      .catch((err) => {
        setErrorCarga(err.message);
        ocultarPantallaCarga();
      });

    return () => {
      cancelado = true;
    };
  }, [mapaListo]);

  // Que puntos de venta se muestran segun el ESF + mes elegidos, y si hay un
  // dia puntual abierto en el panel. Con un dia abierto, el trazado rojo
  // (ruta-linea/ruta-puntos, mas abajo) ya muestra exactamente los puntos de
  // ESE dia -- mostrar ademas el mes completo aca mezclaba visualmente
  // puntos de otros dias (a veces de zonas bien distintas de Bogota, si la
  // ruta cubre distintas zonas segun el dia) con el recorrido puntual que se
  // esta mirando. Sin dia abierto, se ve el mes completo (union de todos
  // los dias reales, v_puntos_venta_ruta_mes) o el set entero sin ruta.
  useEffect(() => {
    const mapa = mapaRef.current;
    const geojson = puntosGeojsonRef.current;
    if (!mapa || !capasListas || !geojson) return;
    const puntosVentaSource = mapa.getSource("puntos-venta") as maplibregl.GeoJSONSource | undefined;
    if (!puntosVentaSource) return;

    if (diaSeleccionado) {
      puntosVentaSource.setData(RUTA_VACIA);
      setCargandoPuntos(false);
      ocultarPantallaCarga();
      return;
    }

    let cancelado = false;

    // Sin ruta ni regional: el set completo que ya se cargo. Con regional:
    // solo los puntos cuya ruta es de esa regional (filtro del backend). Con
    // ruta: los de esa ruta en el mes (v_puntos_venta_ruta_mes).
    const pedido = rutaSeleccionada
      ? fetchPuntosVenta(rutaSeleccionada, mes)
      : regional
        ? fetchPuntosVenta(undefined, undefined, regional)
        : Promise.resolve(geojson);
    setCargandoPuntos(!!(rutaSeleccionada || regional));

    pedido
      .then((g) => {
        if (cancelado) return;
        puntosVentaSource.setData(g);
        encuadrar(mapa, g);
      })
      .catch(() => {
        // sin datos reales para esa ruta+mes -- no se inventa, se vacia.
        if (!cancelado) puntosVentaSource.setData(RUTA_VACIA);
      })
      .finally(() => {
        if (cancelado) return;
        setCargandoPuntos(false);
        // Primera vez que el mapa muestra lo que corresponde al filtro: se
        // retira la pantalla de carga inicial (las siguientes no hacen nada).
        ocultarPantallaCarga();
      });
    return () => {
      cancelado = true;
    };
  }, [rutaSeleccionada, regional, mes, diaSeleccionado, capasListas]);

  // Redibuja la ruta trazada SOLO cuando hay un día puntual elegido en el
  // panel (DetalleRutaPanel). Con ruta+mes pero sin día, el efecto de arriba
  // ya muestra los puntos de venta del mes (sin trazado) — dibujar además el
  // "mejor día" del mes acá hacía parecer que ESE día era lo que se estaba
  // filtrando, cuando el usuario solo eligió ruta+mes. El recorrido real se
  // pide al backend por ruta+fecha, bajo demanda, y se cachea en memoria por
  // esa combinación — cada día del rutero mensual tiene datos reales propios
  // (rutas_puntos), no solo "el mejor día".
  useEffect(() => {
    const mapa = mapaRef.current;
    if (!mapa || !capasListas) return;
    const lineaSource = mapa.getSource("ruta-linea") as maplibregl.GeoJSONSource | undefined;
    const puntosSource = mapa.getSource("ruta-puntos") as maplibregl.GeoJSONSource | undefined;
    if (!lineaSource || !puntosSource) return;

    if (!rutaSeleccionada || !diaSeleccionado) {
      lineaSource.setData(RUTA_VACIA);
      puntosSource.setData(RUTA_VACIA);
      setErrorRecorrido(false);
      return;
    }

    let cancelado = false;

    const dibujar = (rutaDia: Recorrido | null) => {
      if (cancelado) return;

      if (!rutaDia) {
        lineaSource.setData(RUTA_VACIA);
        puntosSource.setData(RUTA_VACIA);
        setErrorRecorrido(true);
        return;
      }
      setErrorRecorrido(false);

      const ordenados = [...rutaDia.puntos].sort((a, b) => a.orden_visita - b.orden_visita);
      const paradas = ordenados
        .map((p): PuntoRutaFeature | null => {
          const coord = puntosPorCliente.current.get(p.cliente_id);
          if (!coord) return null;
          return { type: "Feature", geometry: { type: "Point", coordinates: coord }, properties: { orden_visita: p.orden_visita } };
        })
        .filter((f): f is PuntoRutaFeature => f !== null);
      const coords = paradas.map((f) => f.geometry.coordinates as [number, number]);

      if (coords.length) {
        const bounds = coords.reduce((b, c) => b.extend(c), new maplibregl.LngLatBounds(coords[0], coords[0]));
        mapa.fitBounds(bounds, { padding: 80, maxZoom: 15, duration: 600 });
      }

      // El recorrido se traza en orden de visita y cada parada aparece cuando
      // la línea llega a ella: así se lee la secuencia del día y no una maraña.
      if (animacionRef.current) cancelAnimationFrame(animacionRef.current);
      if (sinMovimiento() || coords.length < 2) {
        lineaSource.setData(linea(coords));
        puntosSource.setData(coleccion(paradas));
        return;
      }
      const tramos = coords.slice(1).map((c, i) => Math.hypot(c[0] - coords[i][0], c[1] - coords[i][1]));
      const acumulado = tramos.reduce<number[]>((a, d) => [...a, (a.at(-1) ?? 0) + d], [0]);
      const total = acumulado.at(-1) || 1;
      const duracion = Math.min(1800, 600 + 45 * coords.length);
      const inicio = performance.now();
      const cuadro = (ahora: number) => {
        if (cancelado) return;
        const t = Math.min(1, (ahora - inicio) / duracion);
        const avance = (1 - Math.pow(1 - t, 2)) * total; // desacelera al final
        let i = 0;
        while (i < tramos.length && acumulado[i + 1] <= avance) i++;
        const parcial = coords.slice(0, i + 1);
        if (i < tramos.length && tramos[i] > 0) {
          const f = (avance - acumulado[i]) / tramos[i];
          const [a, b] = [coords[i], coords[i + 1]];
          parcial.push([a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f]);
        }
        lineaSource.setData(linea(parcial));
        puntosSource.setData(coleccion(paradas.slice(0, i + 1)));
        if (t < 1) animacionRef.current = requestAnimationFrame(cuadro);
        else animacionRef.current = null;
      };
      animacionRef.current = requestAnimationFrame(cuadro);
    };

    const claveCache = `${rutaSeleccionada}|${diaSeleccionado}`;
    const cacheada = recorridoCacheRef.current.get(claveCache);
    if (cacheada !== undefined) {
      dibujar(cacheada);
      return;
    }

    fetchRecorrido(rutaSeleccionada, diaSeleccionado)
      .then((r) => {
        recorridoCacheRef.current.set(claveCache, r);
        dibujar(r);
      })
      .catch(() => {
        // 404 (mes/dia sin recorrido cargado, hueco real) u otro error de red — no hay trazado, no se inventa.
        recorridoCacheRef.current.set(claveCache, null);
        dibujar(null);
      });

    return () => {
      cancelado = true;
      if (animacionRef.current) cancelAnimationFrame(animacionRef.current);
    };
  }, [rutaSeleccionada, diaSeleccionado, capasListas]);

  // Halo sobre la parada que se está mirando en el panel de ruta.
  useEffect(() => {
    const mapa = mapaRef.current;
    if (!mapa || !capasListas) return;
    const fuente = mapa.getSource("ruta-resaltada") as maplibregl.GeoJSONSource | undefined;
    const coord = paradaResaltada !== null ? puntosPorCliente.current.get(paradaResaltada) : undefined;
    fuente?.setData(
      coord && diaSeleccionado
        ? coleccion([{ type: "Feature", geometry: { type: "Point", coordinates: coord }, properties: {} }])
        : RUTA_VACIA,
    );
  }, [paradaResaltada, diaSeleccionado, capasListas]);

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

      {cargandoPuntos && !errorCarga && (
        <div
          role="status"
          className="absolute top-3 left-1/2 -translate-x-1/2 bg-white/95 backdrop-blur shadow-md border border-gray-200 rounded-full pl-3 pr-4 py-1.5 text-xs text-gray-600 flex items-center gap-2"
        >
          <span className="w-3.5 h-3.5 rounded-full border-2 border-gray-200 border-t-brand-red animate-spin" aria-hidden="true" />
          Cargando puntos de venta…
        </div>
      )}

      {errorRecorrido && (
        <div className="absolute top-3 left-1/2 -translate-x-1/2 bg-white shadow-md border border-gray-200 rounded-lg px-4 py-2 text-xs text-gray-600 max-w-sm text-center">
          {`No se pudo cargar el recorrido de ${rutaSeleccionada} para este día.`}
        </div>
      )}

      {/* Leyenda: abajo a la izquierda (los créditos del mapa van a la derecha) y plegable. */}
      <div className="absolute bottom-3 left-3 bg-white/95 backdrop-blur rounded-xl shadow-md border border-gray-200 text-xs text-gray-600 overflow-hidden">
        <button
          type="button"
          onClick={() => setLeyendaAbierta((v) => !v)}
          aria-expanded={leyendaAbierta}
          className="w-full flex items-center justify-between gap-6 px-3 py-2 font-semibold text-gray-700 hover:bg-gray-50"
        >
          Leyenda
          <ChevronDown size={14} className={`transition-transform ${leyendaAbierta ? "" : "-rotate-90"}`} />
        </button>
        {leyendaAbierta && (
          <div className="px-3 pb-2.5 flex flex-col gap-1.5">
            <div className="flex items-center gap-2">
              <span className="w-3 h-3 rounded-full inline-block" style={{ background: HK_DARK_BLUE }} />
              Agrupación de puntos
            </div>
            <div className="flex items-center gap-2">
              <span className="w-3 h-3 rounded-full inline-block border-2 border-white shadow" style={{ background: HK_AQUA }} />
              Punto de venta
            </div>
            {rutaSeleccionada && (
              <div className="flex items-center gap-2">
                <span className="w-3 h-3 rounded-full inline-block border-2 border-white shadow" style={{ background: HK_RED }} />
                Parada de {rutaSeleccionada}
              </div>
            )}
          </div>
        )}
      </div>
    </div>
  );
}
