// Cliente del backend (FastAPI) — unico lugar del frontend que sabe la URL
// de la API real. El navegador nunca habla con Supabase directamente.
//
// En produccion (Vercel) el backend vive en el mismo proyecto como funcion
// serverless de Python (app/api/index.py) bajo /api/*, asi que el frontend
// le habla al mismo origen -- API_BASE queda vacio (sin CORS, sin URL
// externa). En desarrollo local, VITE_API_BASE (definido en app/.env.local,
// no comiteado) apunta al uvicorn local.
export const API_BASE = import.meta.env.VITE_API_BASE ?? "";

export type RutaResumen = {
  codigo_ruta: string;
  pdv_count: number;
  regional: string | null;
  distribuidores: string | null; // "CORBETA" / "JS TOOLS"... -- distribuidores con venta SELL_OUT en la ruta
};
export type Resumen = { totalPuntosVenta: number; puntosSinGeocodificar: number };
export type Recorrido = {
  codigo_ruta: string;
  fecha: string;
  puntos: { cliente_id: number; orden_visita: number }[];
};
export type DiaRutero = {
  fecha: string;
  mes: string;
  puntosProgramados: number; // real, de rutas_puntos (agenda)
  ventaTotal: number; // real, de la tabla ventas (fuente SELL_OUT) por ruta+fecha_pedido
  clientesConVenta: number; // real, clientes distintos con venta ese día
  pedidosGestionados: number; // pedidos (fuente GESTIONADO) -- NO es venta confirmada, ver DetalleRutaPanel
};
export type ParadaDia = {
  orden: number | null; // null en dias extra-ruta (ver ParadasDelDia.extraRuta): no hay orden de visita porque no hubo visita agendada
  clienteId: number;
  nombre: string;
  compraEsteMes: number | null;
  ultimaCompraAntesMes: string | null; // "YYYY-MM-DD" (primer dia del mes)
  ultimaCompraAntesValor: number | null;
};
export type RendimientoMes = { mes: string; valor: number }; // mes: "YYYY-MM-DD" (primer dia del mes)
export type ParadasDelDia = {
  paradas: ParadaDia[];
  rendimientoMensual: RendimientoMes[];
  // true: no hubo rutero agendado ese dia -- `paradas` sale de venta real
  // por cliente (v_ventas_cliente_dia), no del rutero.
  extraRuta: boolean;
};
export type ClienteResumen = {
  cliente_id: number;
  nombre: string;
  nit: string | null;
  // Clasificacion comercial (PLAN 2026 de la Red maestra): DIAMANTE, ORO,
  // RECUPERAR o DISTRIBUIDOR. null en las tiendas sin ventas, que no
  // aparecen en esa hoja y por tanto no tienen rango que mostrar.
  rango: string | null;
  direccion: string | null;
  zona: string | null;
  codigo_ruta: string | null;
  primera_visita: string | null;
  ultima_visita: string | null;
  ultima_compra: string | null;
  monto_ultima_compra: number | null;
  visitas_sin_venta: number;
  meses_consecutivos_comprando: number;
  lat: number | null; // null en las ~200 tiendas sin geocodificar todavia
  lon: number | null;
};
export type ProductoCompra = {
  producto: string;
  marca: string | null;
  cantidad: number;
  valor: number | null;
  // Solo viene en productosSugeridos: cuantas veces compro este producto
  // realmente (cantidad/valor ya son el promedio por esas veces, no un
  // acumulado) -- ver GraficoDistribucionCategoria/ListaProductos.
  vecesComprado?: number;
};
export type VentaRutaMes = {
  codigo_ruta: string;
  regional: string | null;
  distribuidores: string | null;
  pdv_rutero: number;
  // false = el consolidado de ese distribuidor todavia no llega hasta este
  // mes (v_ventas_ruta_vigencia) -- "sin datos", no venta cero.
  conDatos: boolean;
  conDatosMesAnterior: boolean;
  ultimaVenta: string | null; // YYYY-MM-DD
  valorMes: number;
  valorMesAnterior: number;
  clientesConVenta: number;
};
export type PanoramaVentas = {
  mes: string;
  regional: string | null;
  totalMes: number;
  tendenciaPct: number | null; // solo sobre rutas con datos en ambos meses
  tiendasConVenta: number;
  ticketPromedio: number | null;
  tiendasRutero: number; // tiendas del rutero del mes en las rutas de la regional
  tiendasRuteroConVenta: number;
  pctTiendasConVenta: number | null; // tiendasRuteroConVenta / tiendasRutero; null sin rutero
  rutasConDatos: number;
  rutasSinDatos: string[];
  serieMensual: { mes: string; valor: number; rutasConDatos: number }[]; // mes: "YYYY-MM"
  rutas: VentaRutaMes[];
};
export type ClienteDetalle = ClienteResumen & {
  productosUltimaCompra: ProductoCompra[];
  productosSugeridos: ProductoCompra[];
  serieMensual: { mes: string; valor_total: number }[];
  distribucionCategoria: { categoria: string; valor: number }[];
};

// Un 404 significa "esta consulta puntual no tiene datos" (ej. un día real
// sin rutero programado) — no que el backend esté caído. Los llamadores que
// esperan huecos reales (paradas, recorrido) distinguen esto de una falla de
// conexión real con instanceof SinDatosError, para no mostrar el banner de
// "¿está corriendo el backend?" ante algo que es un estado válido.
export class SinDatosError extends Error {}

async function obtener<T>(ruta: string): Promise<T> {
  const r = await fetch(`${API_BASE}${ruta}`);
  if (r.status === 404) throw new SinDatosError(`${ruta} respondió 404`);
  if (!r.ok) throw new Error(`${ruta} respondió ${r.status} — ¿está corriendo el backend? (cd app/api && uvicorn index:app --reload --port 8000)`);
  return r.json();
}

export const fetchRutas = () => obtener<RutaResumen[]>("/api/rutas");
export const fetchResumen = (regional?: string) =>
  obtener<Resumen>(`/api/resumen${regional ? `?regional=${encodeURIComponent(regional)}` : ""}`);
export const fetchPuntosVenta = (ruta?: string, mes?: string, regional?: string) => {
  const params = new URLSearchParams();
  if (ruta) params.set("ruta", ruta);
  if (ruta && mes) params.set("mes", mes);
  if (!ruta && regional) params.set("regional", regional);
  const query = params.toString();
  return obtener<GeoJSON.FeatureCollection>(`/api/puntos-venta${query ? `?${query}` : ""}`);
};
export const fetchRecorrido = (codigoRuta: string, fecha?: string, mes?: string) => {
  const query = fecha
    ? `?fecha=${encodeURIComponent(fecha)}`
    : mes
      ? `?mes=${encodeURIComponent(mes)}`
      : "";
  return obtener<Recorrido>(`/api/rutas/${encodeURIComponent(codigoRuta)}/recorrido${query}`);
};
export const fetchRutero = (codigoRuta: string) =>
  obtener<DiaRutero[]>(`/api/rutas/${encodeURIComponent(codigoRuta)}/rutero`);
export const fetchParadas = (codigoRuta: string, fecha: string) =>
  obtener<ParadasDelDia>(`/api/rutas/${encodeURIComponent(codigoRuta)}/paradas?fecha=${encodeURIComponent(fecha)}`);
// Sin ruta: todos los clientes activos (habilita la busqueda global por
// nombre/NIT sin tener que elegir un ESF primero). El backend ya soporta
// esto -- `ruta` y `mes` son opcionales en /api/clientes.
export const fetchClientes = (ruta?: string, mes?: string) => {
  const params = new URLSearchParams();
  if (ruta) params.set("ruta", ruta);
  if (ruta && mes) params.set("mes", mes);
  const query = params.toString();
  return obtener<ClienteResumen[]>(`/api/clientes${query ? `?${query}` : ""}`);
};
export const fetchPanoramaVentas = (mes: string, regional?: string) => {
  const params = new URLSearchParams({ mes });
  if (regional) params.set("regional", regional);
  return obtener<PanoramaVentas>(`/api/ventas/panorama?${params}`);
};
export const fetchClienteDetalle = (clienteId: number) =>
  obtener<ClienteDetalle>(`/api/clientes/${clienteId}/detalle`);
export const fetchProductosMesCliente = (clienteId: number, mes: string) =>
  obtener<ProductoCompra[]>(`/api/clientes/${clienteId}/productos-mes?mes=${encodeURIComponent(mes)}`);
