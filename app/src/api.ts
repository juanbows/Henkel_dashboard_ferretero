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
  puntosProgramados: number;
  puntosConVenta: number;
  ventaTotal: number;
  // true si ventaTotal es un promedio de referencia del rutero (formato de
  // origen feb-may 2026), no la venta real de ese día — ver app/api/index.py.
  ventaEsPromedio: boolean;
};
export type ParadaDia = {
  orden: number;
  clienteId: number;
  nombre: string;
  venta: number;
  ventaEsPromedio: boolean;
  ultimaVisita: string | null;
  ventaUltimaVisita: number | null;
  ventaUltimaVisitaEsPromedio: boolean | null;
};

async function obtener<T>(ruta: string): Promise<T> {
  const r = await fetch(`${API_BASE}${ruta}`);
  if (!r.ok) throw new Error(`${ruta} respondió ${r.status} — ¿está corriendo el backend? (cd app/api && uvicorn index:app --reload --port 8000)`);
  return r.json();
}

export const fetchRutas = () => obtener<RutaResumen[]>("/api/rutas");
export const fetchResumen = () => obtener<Resumen>("/api/resumen");
export const fetchPuntosVenta = () => obtener<GeoJSON.FeatureCollection>("/api/puntos-venta");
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
