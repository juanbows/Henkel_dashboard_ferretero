// Cliente del backend (FastAPI) — unico lugar del frontend que sabe la URL
// de la API real. El navegador nunca habla con Supabase directamente.
//
// En produccion (Vercel) el backend vive en el mismo proyecto como funcion
// serverless de Python (app/api/index.py) bajo /api/*, asi que el frontend
// le habla al mismo origen -- API_BASE queda vacio (sin CORS, sin URL
// externa). En desarrollo local, VITE_API_BASE (definido en app/.env.local,
// no comiteado) apunta al uvicorn local.
export const API_BASE = import.meta.env.VITE_API_BASE ?? "";

export type RutaResumen = { codigo_ruta: string; pdv_count: number };
export type Resumen = { totalPuntosVenta: number; puntosSinGeocodificar: number };
export type Recorrido = {
  codigo_ruta: string;
  fecha: string;
  puntos: { cliente_id: number; orden_visita: number }[];
};
export type VentaPorRuta = {
  codigo_ruta: string;
  pdv_activos: number;
  valor_total: number;
  clientes_con_venta: number;
};
export type VentasResumen = {
  mes: string;
  totalMes: number;
  tendenciaPct: number | null;
  serieDiaria: { fecha: string; valor: number }[];
};
export type DiaRutero = {
  fecha: string;
  mes: string;
  puntosProgramados: number; // real, de rutas_puntos (agenda)
  ventaTotal: number; // real, de la tabla ventas por ruta+fecha_pedido
  clientesConVenta: number; // real, clientes distintos con venta ese día
};
export type ParadaDia = {
  orden: number;
  clienteId: number;
  nombre: string;
  ultimaVisita: string | null;
};
export type ClienteResumen = {
  cliente_id: number;
  nombre: string;
  direccion: string | null;
  zona: string | null;
  codigo_ruta: string | null;
  ultima_visita: string | null;
  ultima_compra: string | null;
  monto_ultima_compra: number | null;
};
export type ProductoCompra = { producto: string; marca: string | null; cantidad: number; valor: number | null };
export type ClienteDetalle = ClienteResumen & {
  productosUltimaCompra: ProductoCompra[];
  serieMensual: { mes: string; valor_total: number }[];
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
export const fetchResumen = () => obtener<Resumen>("/api/resumen");
export const fetchPuntosVenta = (ruta?: string, mes?: string) => {
  const params = new URLSearchParams();
  if (ruta) params.set("ruta", ruta);
  if (ruta && mes) params.set("mes", mes);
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
export const fetchVentasPorRuta = (mes: string) =>
  obtener<VentaPorRuta[]>(`/api/ventas/por-ruta?mes=${encodeURIComponent(mes)}`);
export const fetchVentasResumen = (mes: string) =>
  obtener<VentasResumen>(`/api/ventas/resumen?mes=${encodeURIComponent(mes)}`);
export const fetchRutero = (codigoRuta: string) =>
  obtener<DiaRutero[]>(`/api/rutas/${encodeURIComponent(codigoRuta)}/rutero`);
export const fetchParadas = (codigoRuta: string, fecha: string) =>
  obtener<ParadaDia[]>(`/api/rutas/${encodeURIComponent(codigoRuta)}/paradas?fecha=${encodeURIComponent(fecha)}`);
export const fetchClientes = (ruta: string, mes: string) =>
  obtener<ClienteResumen[]>(`/api/clientes?ruta=${encodeURIComponent(ruta)}&mes=${encodeURIComponent(mes)}`);
export const fetchClienteDetalle = (clienteId: number) =>
  obtener<ClienteDetalle>(`/api/clientes/${clienteId}/detalle`);
