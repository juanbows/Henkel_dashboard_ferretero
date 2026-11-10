import { Fragment, useEffect, useRef, useState } from "react";
import { Search, MapPin, AlertTriangle, Flame, Calendar, ShoppingCart, ChevronRight, ChevronDown, Package, Undo2, ExternalLink } from "lucide-react";
import {
  fetchRutas,
  fetchClientes,
  fetchClienteDetalle,
  fetchProductosMesCliente,
  type RutaResumen,
  type ClienteResumen,
  type ClienteDetalle,
  type ProductoCompra,
} from "../api";
import { GraficoVentaMensualCliente } from "./GraficoVentaMensualCliente";
import { GraficoDistribucionCategoria } from "./GraficoDistribucionCategoria";
import { AvisoError, FilasEsqueleto } from "./ui";
import { ResumenVentas } from "./ResumenVentas";
import { etiquetaRegional, ordenarRegionales, referenciaMapaRegional } from "../data/regionales";

const formatoFechaCorta = (iso: string) =>
  new Date(iso + "T00:00:00").toLocaleDateString("es-CO", { day: "numeric", month: "short", year: "numeric" });
const formatoMesAnio = (iso: string) =>
  new Date(iso + "T00:00:00").toLocaleDateString("es-CO", { month: "long", year: "numeric" });
const formatoFechaLarga = (iso: string) =>
  new Date(iso + "T00:00:00").toLocaleDateString("es-CO", { day: "numeric", month: "long", year: "numeric" });
const formatoCOP = (n: number) => `$${Math.round(n).toLocaleString("es-CO")}`;

// Umbrales de las alertas simples -- una tienda entra en, a lo sumo, una de
// las dos (atencion tiene prioridad). Elegidos para que marquen una minoria
// real, no la mayoria: ~13% de las tiendas cae en "visitas sin venta" con 8,
// ~4% en "racha positiva" con 5 (ver conteos reales antes de fijarlos).
const UMBRAL_VISITAS_SIN_VENTA = 8;
const UMBRAL_RACHA_POSITIVA = 5;

// Dentro de cada alerta, la severidad tambien se distingue por color -- no
// toda "visitas sin venta" pesa igual (8 que 55), y agruparlas en un solo
// rojo esconde la urgencia real. Cortes tomados de la distribucion real
// (ver conteos): la mayoria cae en 8-11, un tramo medio en 12-19, y una cola
// larga de 20+ que sí amerita el rojo de marca.
type NivelAlerta = "atencion" | "riesgo" | "critico" | "constante" | "leal" | "excepcional";

const ESTILO_ALERTA: Record<NivelAlerta, string> = {
  // Colores de estado, no el rojo de marca (ese queda para identidad y selección).
  atencion: "bg-warning-bg text-warning ring-1 ring-warning/15",
  riesgo: "bg-orange-50 text-orange-700 ring-1 ring-orange-200",
  critico: "bg-negative-bg text-negative ring-1 ring-negative/20",
  constante: "bg-positive-bg text-positive ring-1 ring-positive/15",
  leal: "bg-emerald-100 text-emerald-800 ring-1 ring-emerald-200",
  excepcional: "bg-brand-green/10 text-brand-green ring-1 ring-brand-green/20",
};

// El rango es identidad del cliente, no una señal de urgencia: va en tonos
// apagados a proposito para no competir con la columna Alerta, que es la que
// pide accion. DIAMANTE y ORO son nivel; RECUPERAR es un estado a trabajar;
// DISTRIBUIDOR es canal, no desempeño, por eso queda en gris neutro.
const ESTILO_RANGO: Record<string, string> = {
  DIAMANTE: "bg-sky-50 text-sky-700 ring-1 ring-sky-200",
  ORO: "bg-amber-50 text-amber-700 ring-1 ring-amber-200",
  RECUPERAR: "bg-rose-50 text-rose-700 ring-1 ring-rose-200",
  DISTRIBUIDOR: "bg-gray-100 text-gray-600 ring-1 ring-gray-200",
};

function RangoTienda({ rango }: { rango: string | null }) {
  // Sin rango = la tienda no tiene ventas, así que no está en la Red maestra.
  // Se dice eso en el title en vez de dejar un "N/A" que no explica nada.
  if (!rango) {
    return (
      <span className="text-gray-300 italic" title="Sin ventas registradas: no aparece en la Red maestra">
        —
      </span>
    );
  }
  const estilo = ESTILO_RANGO[rango] ?? "bg-gray-100 text-gray-500 ring-1 ring-gray-200";
  return (
    <span className={`inline-block ${estilo} text-[11px] font-semibold tracking-wide px-2 py-0.5 rounded-full whitespace-nowrap`}>
      {rango}
    </span>
  );
}

const nivelVisitasSinVenta = (n: number): NivelAlerta => (n >= 20 ? "critico" : n >= 12 ? "riesgo" : "atencion");
const nivelRachaPositiva = (n: number): NivelAlerta => (n >= 15 ? "excepcional" : n >= 8 ? "leal" : "constante");

// Misma barra horizontal de producto (nombre + marca + valor + unidades),
// reusada para "última compra", "sugeridos" y "productos de un mes
// clickeado" -- evita triplicar el markup para el mismo patrón visual.
function ListaProductos({ productos, vacio }: { productos: ProductoCompra[]; vacio: string }) {
  if (productos.length === 0) {
    return <div className="text-xs text-gray-400">{vacio}</div>;
  }
  const maxAbs = Math.max(1, ...productos.map((p) => Math.abs(p.valor ?? 0)));
  return (
    <div className="flex flex-col gap-2">
      {productos.map((p, i) => {
        const esDevolucion = p.valor != null && p.valor < 0;
        return (
          <div key={`${p.producto}-${i}`}>
            <div className="flex justify-between items-baseline text-xs mb-1">
              <span className="text-gray-700 font-medium truncate pr-2 flex items-center gap-1.5">
                {p.producto} {p.marca && <span className="text-gray-400">· {p.marca}</span>}
                {esDevolucion && <EtiquetaDevolucion />}
              </span>
              <span className={`font-semibold shrink-0 ${esDevolucion ? "text-negative" : "text-gray-900"}`}>
                {p.valor != null ? formatoCOP(p.valor) : "N/D"}
              </span>
            </div>
            <div className="h-1.5 bg-gray-100 rounded-full overflow-hidden">
              <div
                className={`h-full rounded-full ${esDevolucion ? "bg-negative" : "bg-brand-aqua"}`}
                style={{ width: `${Math.max(4, (Math.abs(p.valor ?? 0) / maxAbs) * 100)}%` }}
              />
            </div>
            <div className="text-xs text-gray-400 mt-0.5">
              {Math.abs(p.cantidad)} unidades
              {p.vecesComprado != null && (
                <span> · promedio de {p.vecesComprado} {p.vecesComprado === 1 ? "compra" : "compras"}</span>
              )}
            </div>
          </div>
        );
      })}
    </div>
  );
}

// "Compra N de los últimos M meses con historial" -- frecuencia real, sin
// inventar un patrón de "cada X días" que la granularidad mensual de
// v_ventas_cliente_mes no soporta con precisión.
function frecuenciaCompra(serieMensual: { mes: string; valor_total: number }[]) {
  if (serieMensual.length === 0) return null;
  const conCompra = serieMensual.filter((m) => m.valor_total > 0).length;
  const aproxSemanas = conCompra > 0 ? Math.round((serieMensual.length / conCompra) * 4.33) : null;
  return { conCompra, total: serieMensual.length, aproxSemanas };
}

function AlertaTienda({ cliente }: { cliente: ClienteResumen }) {
  if (cliente.visitas_sin_venta >= UMBRAL_VISITAS_SIN_VENTA) {
    const nivel = nivelVisitasSinVenta(cliente.visitas_sin_venta);
    return (
      <span className={`inline-flex items-center gap-1 ${ESTILO_ALERTA[nivel]} text-xs font-medium px-2 py-1 rounded-full whitespace-nowrap`}>
        <AlertTriangle size={11} /> {cliente.visitas_sin_venta} visitas sin venta
      </span>
    );
  }
  if (cliente.meses_consecutivos_comprando >= UMBRAL_RACHA_POSITIVA) {
    const nivel = nivelRachaPositiva(cliente.meses_consecutivos_comprando);
    return (
      <span className={`inline-flex items-center gap-1 ${ESTILO_ALERTA[nivel]} text-xs font-medium px-2 py-1 rounded-full whitespace-nowrap`}>
        <Flame size={11} /> {cliente.meses_consecutivos_comprando} meses seguidos comprando
      </span>
    );
  }
  return <span className="text-gray-300">—</span>;
}

// Monto negativo = devolución / nota crédito real (verificado contra el
// Excel fuente: son reversiones exactas de una compra anterior, mismo
// producto y cantidad en signo contrario) -- no un error de carga. Se marca
// para que no se confunda con una venta normal.
function EtiquetaDevolucion() {
  return (
    <span className="inline-flex items-center gap-1 bg-negative-bg text-negative text-xs font-semibold px-1.5 py-0.5 rounded-full whitespace-nowrap">
      <Undo2 size={10} /> Devolución
    </span>
  );
}

export function SalesView({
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
  const detalleTiendasRef = useRef<HTMLElement>(null);
  const [rutas, setRutas] = useState<RutaResumen[]>([]);
  const [ruta, setRuta] = useState("");
  const [clientes, setClientes] = useState<ClienteResumen[]>([]);
  const [cargando, setCargando] = useState(false);
  const [errorApi, setErrorApi] = useState<string | null>(null);
  const [busqueda, setBusqueda] = useState("");

  const [expandido, setExpandido] = useState<number | null>(null);
  const [detalle, setDetalle] = useState<ClienteDetalle | null>(null);
  const [detalleCargando, setDetalleCargando] = useState(false);
  const detalleCacheRef = useRef<Map<number, ClienteDetalle>>(new Map());

  // Productos del mes que se clickeó en el gráfico de venta mensual (no
  // necesariamente el mes de la última compra) -- cache aparte por
  // cliente+mes para no repetir el fetch al ir y volver entre meses.
  const [mesProductos, setMesProductos] = useState<string | null>(null);
  const [productosMes, setProductosMes] = useState<ProductoCompra[] | null>(null);
  const [productosMesCargando, setProductosMesCargando] = useState(false);
  const productosMesCacheRef = useRef<Map<string, ProductoCompra[]>>(new Map());

  const verProductosDeMes = (clienteId: number, mesCompleto: string) => {
    // mesCompleto llega como "YYYY-MM-DD" (primer día del mes, desde el
    // gráfico) -- se guarda así para formatear la fecha, pero el endpoint
    // espera "YYYY-MM".
    setMesProductos(mesCompleto);
    const mes = mesCompleto.slice(0, 7);
    const llave = `${clienteId}-${mes}`;
    const cacheado = productosMesCacheRef.current.get(llave);
    if (cacheado) {
      setProductosMes(cacheado);
      return;
    }
    setProductosMes(null);
    setProductosMesCargando(true);
    fetchProductosMesCliente(clienteId, mes)
      .then((p) => {
        productosMesCacheRef.current.set(llave, p);
        setProductosMes(p);
      })
      .finally(() => setProductosMesCargando(false));
  };

  useEffect(() => {
    fetchRutas().then(setRutas).catch(() => {});
  }, []);

  // Rutas del selector de tiendas: las de la regional elegida arriba (todas
  // si no hay regional), agrupadas por regional.
  const rutasPorRegional = ordenarRegionales(
    rutas.filter((r) => !regional || r.regional === regional).map((r) => r.regional ?? "SIN REGIONAL"),
  ).map((reg) => ({ regional: reg, rutas: rutas.filter((r) => (r.regional ?? "SIN REGIONAL") === reg) }));

  // Cambiar de regional suelta la ruta de tiendas si ya no es de esa regional.
  useEffect(() => {
    if (ruta && regional && rutas.find((r) => r.codigo_ruta === ruta)?.regional !== regional) setRuta("");
  }, [regional, ruta, rutas]);

  const elegirRutaDesdeResumen = (codigo: string) => {
    setRuta(codigo);
    setBusqueda("");
    detalleTiendasRef.current?.scrollIntoView({ behavior: "smooth", block: "start" });
  };

  const regionalDeCliente = (c: ClienteResumen) =>
    rutas.find((r) => r.codigo_ruta === (c.codigo_ruta ?? ruta))?.regional ?? regional;

  useEffect(() => {
    // Sin ruta: trae TODOS los clientes activos, para que la busqueda por
    // nombre/NIT funcione de entrada sin tener que elegir un ESF primero
    // (decision 2026-09-03). Con ruta: mismo filtro de siempre por rutero
    // real del mes.
    let cancelado = false;
    setCargando(true);
    setErrorApi(null);
    setExpandido(null);
    fetchClientes(ruta || undefined, ruta ? mes : undefined)
      .then((c) => {
        if (!cancelado) setClientes(c);
      })
      .catch((err) => {
        if (!cancelado) setErrorApi(err.message);
      })
      .finally(() => {
        if (!cancelado) setCargando(false);
      });
    return () => {
      cancelado = true;
    };
  }, [ruta, mes]);

  const toggleExpandir = (clienteId: number) => {
    setMesProductos(null);
    setProductosMes(null);
    if (expandido === clienteId) {
      setExpandido(null);
      return;
    }
    setExpandido(clienteId);
    const cacheado = detalleCacheRef.current.get(clienteId);
    if (cacheado) {
      setDetalle(cacheado);
      return;
    }
    setDetalle(null);
    setDetalleCargando(true);
    fetchClienteDetalle(clienteId)
      .then((d) => {
        detalleCacheRef.current.set(clienteId, d);
        setDetalle(d);
      })
      .finally(() => setDetalleCargando(false));
  };

  // Sin ruta y sin busqueda no se lista nada: 2.881 filas de golpe no son un
  // punto de partida util, y ademas arrancaban por los clientes de la ruta
  // oculta (papeleria), que salen sin venta atribuida y dan una primera
  // impresion equivocada. La busqueda global sigue funcionando sin elegir ruta.
  const sinCriterio = !ruta && busqueda.trim() === "";
  const clientesFiltrados = clientes.filter((c) => {
    const q = busqueda.trim().toLowerCase();
    if (!q) return true;
    return c.nombre.toLowerCase().includes(q) || (c.nit ?? "").toLowerCase().includes(q);
  });

  return (
    <div className="flex-1 p-10 overflow-y-auto bg-surface">
      <div className="max-w-7xl mx-auto space-y-6">
        <ResumenVentas
          mes={mes}
          onCambiarMes={onCambiarMes}
          regional={regional}
          onCambiarRegional={onCambiarRegional}
          rutas={rutas}
          onElegirRuta={elegirRutaDesdeResumen}
        />

        <section ref={detalleTiendasRef} className="space-y-6 scroll-mt-6 pt-4">
        <header className="border-b border-gray-200 pb-5">
          <h2 className="brand-font text-xl font-bold text-text-body">Detalle por tienda</h2>
          <p className="text-sm text-gray-500 mt-1">
            Última visita, última compra y alertas reales por punto de venta. Con una ruta elegida se listan las tiendas de su
            rutero del mes y las que compraron por esa ruta ese mes.
          </p>
        </header>

        <div className="flex gap-3">
          <select
            value={ruta}
            onChange={(e) => setRuta(e.target.value)}
            className="select-hk rounded-lg border border-gray-300 pl-3 pr-9 py-2.5 text-sm text-text-body bg-white outline-none shadow-sm transition-colors hover:border-gray-400 focus:border-brand-aqua focus:ring-2 focus:ring-brand-aqua/20"
          >
            <option value="">Elige una ruta…</option>
            {rutasPorRegional.map((g) => (
              <optgroup key={g.regional} label={etiquetaRegional(g.regional)}>
                {g.rutas.map((r) => (
                  <option key={r.codigo_ruta} value={r.codigo_ruta}>
                    {r.codigo_ruta}
                    {r.distribuidores ? ` · ${r.distribuidores}` : ""}
                  </option>
                ))}
              </optgroup>
            ))}
          </select>
          <div className="relative flex-1 max-w-sm">
            <Search size={15} className="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400" />
            <input
              value={busqueda}
              onChange={(e) => setBusqueda(e.target.value)}
              placeholder="Buscar tienda por nombre o NIT…"
              className="w-full rounded-lg border border-gray-300 pl-9 pr-3 py-2.5 text-sm text-text-body bg-white outline-none shadow-sm transition-colors placeholder:text-gray-400 hover:border-gray-400 focus:border-brand-aqua focus:ring-2 focus:ring-brand-aqua/20"
            />
          </div>
          {!sinCriterio && (
            <span className="text-xs text-gray-400 self-center ml-auto">
              {clientesFiltrados.length} de {clientes.length} tiendas
            </span>
          )}
        </div>

        <div className="bg-white border border-gray-200 rounded-2xl overflow-clip shadow-sm">
          {errorApi && (
            <div className="p-4">
              <AvisoError compacto />
            </div>
          )}
          {cargando && <FilasEsqueleto filas={8} columnas={6} />}
          {!cargando && !errorApi && sinCriterio && (
            <div className="p-12 text-center">
              <Search size={22} className="mx-auto text-gray-300 mb-3" />
              <p className="text-sm text-gray-500">Busca una tienda por nombre o NIT, o elige una ruta.</p>
              <p className="text-xs text-gray-400 mt-1">
                Hay {clientes.length.toLocaleString("es-CO")} tiendas activas; se listan al filtrar.
              </p>
            </div>
          )}
          {!cargando && !errorApi && !sinCriterio && clientesFiltrados.length === 0 && (
            <div className="p-12 text-sm text-gray-400 text-center">
              {clientes.length === 0
                ? ruta
                  ? `Sin rutero real cargado para ${ruta} en este mes.`
                  : "Sin tiendas activas."
                : "Sin resultados para esa búsqueda."}
            </div>
          )}
          {!cargando && !sinCriterio && clientesFiltrados.length > 0 && (
            <div className="overflow-x-clip">
              <table className="w-full text-left text-sm">
                {/* Encabezado fijo al hacer scroll por cientos de tiendas. */}
                <thead className="sticky -top-10 z-10 bg-gray-50 text-gray-500 shadow-[0_1px_0_0_#E5E7EB]">
                  <tr>
                    <th className="pl-4 pr-2 py-3 w-6"></th>
                    <th className="px-2 py-3 font-semibold uppercase tracking-wider text-xs">Tienda</th>
                    <th className="px-2 py-3 font-semibold uppercase tracking-wider text-xs">Rango</th>
                    <th className="px-2 py-3 font-semibold uppercase tracking-wider text-xs">1ª visita</th>
                    <th className="px-2 py-3 font-semibold uppercase tracking-wider text-xs">Últ. visita</th>
                    <th className="px-2 py-3 font-semibold uppercase tracking-wider text-xs">Últ. compra</th>
                    <th className="px-2 py-3 font-semibold uppercase tracking-wider text-xs text-right">Monto</th>
                    <th className="px-2 py-3 pr-4 font-semibold uppercase tracking-wider text-xs">Alerta</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-gray-50">
                  {clientesFiltrados.map((c) => {
                    const abierto = expandido === c.cliente_id;
                    return (
                      <Fragment key={c.cliente_id}>
                        <tr
                          onClick={() => toggleExpandir(c.cliente_id)}
                          onKeyDown={(e) => {
                            if (e.key === "Enter" || e.key === " ") {
                              e.preventDefault();
                              toggleExpandir(c.cliente_id);
                            }
                          }}
                          tabIndex={0}
                          aria-expanded={abierto}
                          className={`cursor-pointer transition-colors ${
                            abierto ? "bg-brand-red/[0.04] shadow-[inset_3px_0_0_0_var(--color-brand-red)]" : "hover:bg-gray-50"
                          }`}
                        >
                          <td className="pl-4 pr-2 py-3 text-gray-400">
                            {abierto ? <ChevronDown size={13} /> : <ChevronRight size={13} />}
                          </td>
                          <td className="px-2 py-3 text-gray-800 font-medium truncate max-w-[16rem]">{c.nombre}</td>
                          <td className="px-2 py-3"><RangoTienda rango={c.rango} /></td>
                          <td className="px-2 py-3 text-gray-500 whitespace-nowrap">
                            {c.primera_visita ? formatoFechaCorta(c.primera_visita) : <span className="text-gray-300">—</span>}
                          </td>
                          <td className="px-2 py-3 text-gray-500 whitespace-nowrap">
                            {c.ultima_visita ? formatoFechaCorta(c.ultima_visita) : <span className="text-gray-400">nunca</span>}
                          </td>
                          <td className="px-2 py-3 text-gray-500 whitespace-nowrap">
                            {c.ultima_compra ? formatoFechaCorta(c.ultima_compra) : <span className="text-gray-400">sin atribuir</span>}
                          </td>
                          <td className="px-2 py-3 text-right whitespace-nowrap">
                            {c.monto_ultima_compra != null ? (
                              <div className="flex items-center justify-end gap-1.5">
                                {c.monto_ultima_compra < 0 && <EtiquetaDevolucion />}
                                <span className={`font-semibold ${c.monto_ultima_compra < 0 ? "text-negative" : "text-gray-800"}`}>
                                  {formatoCOP(c.monto_ultima_compra)}
                                </span>
                              </div>
                            ) : (
                              <span className="font-semibold text-gray-800">—</span>
                            )}
                          </td>
                          <td className="px-2 py-3 pr-4">
                            <AlertaTienda cliente={c} />
                          </td>
                        </tr>
                        {abierto && (
                          <tr>
                            <td colSpan={8} className="bg-gray-50/70 px-6 py-4">
                              {detalleCargando && !detalle && <div className="text-xs text-gray-400 py-4">Cargando detalle…</div>}
                              {detalle && detalle.cliente_id === c.cliente_id && (() => {
                                const frec = frecuenciaCompra(detalle.serieMensual);
                                // Meses con venta neta positiva -- si un mes quedo en $0 o negativo
                                // (una devolucion pesada), no cuenta como "mes de venta" para el
                                // promedio, igual que ya no cuenta para "Frecuencia de compra".
                                const mesesConVenta = Math.max(1, frec?.conCompra ?? 1);
                                const distribucionPromedio = detalle.distribucionCategoria.map((d) => ({
                                  ...d,
                                  valor: d.valor / mesesConVenta,
                                }));
                                return (
                                <div className="grid grid-cols-12 gap-6">
                                  <div className="col-span-12 lg:col-span-5">
                                    {c.direccion && (
                                      <div className="flex items-start justify-between gap-2 mb-3">
                                        <p className="text-xs text-gray-500 flex items-center gap-1 min-w-0">
                                          <MapPin size={11} className="shrink-0" />
                                          <span className="truncate">
                                            {c.direccion}
                                            {c.zona ? ` · ${c.zona}` : ""}
                                          </span>
                                        </p>
                                        {/* Con coordenada real se abre el punto exacto; si la tienda es una de
                                            las ~200 sin geocodificar, se cae a búsqueda por texto de dirección,
                                            que puede venir mal formateada -- por eso se avisa en el title. */}
                                        <a
                                          href={
                                            detalle.lat != null && detalle.lon != null
                                              ? `https://www.google.com/maps/search/?api=1&query=${detalle.lat},${detalle.lon}`
                                              : `https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(
                                                  [c.direccion, c.zona, referenciaMapaRegional(regionalDeCliente(c)), "Colombia"]
                                                    .filter(Boolean)
                                                    .join(", "),
                                                )}`
                                          }
                                          target="_blank"
                                          rel="noopener noreferrer"
                                          onClick={(e) => e.stopPropagation()}
                                          title={
                                            detalle.lat != null && detalle.lon != null
                                              ? "Abrir la ubicación exacta de la tienda en Google Maps"
                                              : "Esta tienda no tiene coordenada confirmada — se busca por dirección, la ubicación puede ser aproximada"
                                          }
                                          className="shrink-0 inline-flex items-center gap-1 text-xs font-medium text-brand-aqua hover:underline"
                                        >
                                          <ExternalLink size={11} />
                                          {detalle.lat != null && detalle.lon != null ? "Abrir en Maps" : "Buscar en Maps"}
                                        </a>
                                      </div>
                                    )}
                                    <div className="grid grid-cols-3 gap-2 mb-3">
                                      <div className="bg-white rounded-lg border border-gray-100 p-2.5">
                                        <div className="text-xs uppercase text-gray-400 font-semibold flex items-center gap-1">
                                          <Calendar size={11} /> Última visita
                                        </div>
                                        <div className="text-sm font-semibold text-gray-800 mt-0.5">
                                          {detalle.ultima_visita ? formatoFechaLarga(detalle.ultima_visita) : "Sin visita"}
                                        </div>
                                      </div>
                                      <div className="bg-white rounded-lg border border-gray-100 p-2.5">
                                        <div className="text-xs uppercase text-gray-400 font-semibold flex items-center gap-1">
                                          <ShoppingCart size={11} /> Última compra
                                        </div>
                                        <div className="text-sm font-semibold text-gray-800 mt-0.5">
                                          {detalle.ultima_compra ? formatoFechaLarga(detalle.ultima_compra) : "Sin compra atribuible"}
                                        </div>
                                        {detalle.ultima_compra && (
                                          <div className="flex items-center gap-1.5 mt-0.5">
                                            <span
                                              className={`text-xs font-medium ${
                                                detalle.monto_ultima_compra != null && detalle.monto_ultima_compra < 0
                                                  ? "text-negative"
                                                  : "text-brand-aqua"
                                              }`}
                                            >
                                              {detalle.monto_ultima_compra != null ? formatoCOP(detalle.monto_ultima_compra) : "Monto no disponible"}
                                            </span>
                                            {detalle.monto_ultima_compra != null && detalle.monto_ultima_compra < 0 && <EtiquetaDevolucion />}
                                          </div>
                                        )}
                                      </div>
                                      <div className="bg-white rounded-lg border border-gray-100 p-2.5">
                                        <div className="text-xs uppercase text-gray-400 font-semibold flex items-center gap-1">
                                          <Calendar size={11} /> Frecuencia de compra
                                        </div>
                                        {(() => {
                                          if (!frec || frec.conCompra === 0) {
                                            return <div className="text-sm font-semibold text-gray-400 mt-0.5">Sin historial</div>;
                                          }
                                          return (
                                            <>
                                              <div className="text-sm font-semibold text-gray-800 mt-0.5">
                                                {frec.conCompra} de {frec.total} meses
                                              </div>
                                              {frec.aproxSemanas && (
                                                <div className="text-xs text-gray-400 mt-0.5">~cada {frec.aproxSemanas} semanas</div>
                                              )}
                                            </>
                                          );
                                        })()}
                                      </div>
                                    </div>
                                    <div className="text-[13px] font-bold uppercase tracking-wider text-gray-600 mb-2 flex items-center gap-1.5">
                                      <Package size={14} /> Productos de la última compra
                                    </div>
                                    <ListaProductos
                                      productos={detalle.productosUltimaCompra}
                                      vacio="Sin productos atribuibles a esta tienda."
                                    />

                                    <div className="border-t border-gray-200 mt-4 pt-4">
                                      <div className="text-[13px] font-bold uppercase tracking-wider text-gray-600 mb-1 flex items-center gap-1.5">
                                        <Package size={14} /> Sugeridos para la próxima visita
                                      </div>
                                    </div>
                                    <p className="text-xs text-gray-500 mb-2 leading-relaxed">
                                      {detalle.ultima_compra ? (
                                        <>
                                          Productos que esta tienda ya compró antes y <span className="font-medium">no llevó
                                          el {formatoFechaCorta(detalle.ultima_compra)}</span>, su última compra.
                                        </>
                                      ) : (
                                        <>Productos que esta tienda ya compró antes. No tiene una última compra atribuida para descontar.</>
                                      )}
                                    </p>
                                    <ListaProductos
                                      productos={detalle.productosSugeridos}
                                      vacio="Sin productos recurrentes que no haya llevado la última vez."
                                    />
                                    <p className="text-xs text-gray-400 mt-1.5 leading-relaxed">
                                      Van ordenados por lo que más le compró históricamente, así arriba queda lo que
                                      más peso tiene para esta tienda. <span className="font-medium">El monto y las
                                      unidades son el promedio real por compra (cuánto lleva cada vez que lo pide,
                                      ignorando devoluciones) — no la suma de todo el historial ni una cantidad a
                                      pedir.</span> Nada de esto es una predicción: sale de sus propias compras.
                                    </p>
                                  </div>
                                  <div className="col-span-12 lg:col-span-7">
                                    <div className="text-xs font-semibold uppercase tracking-wider text-gray-400 mb-2">Venta mensual real</div>
                                    <div className="bg-white rounded-lg border border-gray-100 p-2">
                                      <GraficoVentaMensualCliente
                                        serie={detalle.serieMensual}
                                        onClickMes={(mes) => verProductosDeMes(c.cliente_id, mes)}
                                      />
                                    </div>
                                    <div className="text-xs font-semibold uppercase tracking-wider text-gray-400 mb-2 mt-4">
                                      Distribución por categoría — promedio mensual
                                    </div>
                                    <div className="bg-white rounded-lg border border-gray-100 p-3">
                                      <GraficoDistribucionCategoria
                                        distribucion={distribucionPromedio}
                                        etiquetaCentro="promedio mensual"
                                      />
                                    </div>

                                    {mesProductos && (
                                      <div className="bg-white rounded-lg border border-gray-100 p-2.5 mt-2">
                                        <div className="text-xs font-semibold uppercase tracking-wider text-gray-400 mb-2 flex items-center gap-1.5">
                                          <Package size={12} /> Productos de {formatoMesAnio(mesProductos)}
                                        </div>
                                        {productosMesCargando && <div className="text-xs text-gray-400 py-2">Cargando…</div>}
                                        {!productosMesCargando && productosMes && (
                                          <ListaProductos
                                            productos={productosMes}
                                            vacio="Sin productos atribuibles a este mes."
                                          />
                                        )}
                                      </div>
                                    )}
                                  </div>
                                </div>
                                );
                              })()}
                            </td>
                          </tr>
                        )}
                      </Fragment>
                    );
                  })}
                </tbody>
              </table>
            </div>
          )}
        </div>

        <p className="text-xs text-gray-400 leading-relaxed px-1">
          Casi toda la venta queda atribuida a una tienda: solo las ventas a “consumidor final” o “cliente por mostrador” de
          los distribuidores ($6,9M) no tienen tienda. Lo que no resuelve del todo es el producto: el 1,3% del valor ($79M)
          llega sin código del catálogo y solo con descripción libre. "Alerta" es una señal simple: visitas sin venta detrás
          (≥{UMBRAL_VISITAS_SIN_VENTA}) o meses seguidos comprando (≥{UMBRAL_RACHA_POSITIVA}); ninguna de las dos no
          significa que todo esté bien, solo que no hay nada llamativo para mostrar.
        </p>
        </section>
      </div>
    </div>
  );
}
