// Cliente del backend (FastAPI) — unico lugar del frontend que sabe la URL
// de la API real. El navegador nunca habla con Supabase directamente.
export const API_BASE = "http://localhost:8000";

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
  // origen feb-may 2026), no la venta real de ese día — ver backend/main.py.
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
  if (!r.ok) throw new Error(`${ruta} respondió ${r.status} — ¿está corriendo el backend? (cd backend && uvicorn main:app --reload --port 8000)`);
  return r.json();
}

export const fetchRutas = () => obtener<RutaResumen[]>("/api/rutas");
export const fetchResumen = () => obtener<Resumen>("/api/resumen");
export const fetchPuntosVenta = () => obtener<GeoJSON.FeatureCollection>("/api/puntos-venta");
export const fetchRecorrido = (codigoRuta: string, fecha?: string) =>
  obtener<Recorrido>(
    `/api/rutas/${encodeURIComponent(codigoRuta)}/recorrido${fecha ? `?fecha=${encodeURIComponent(fecha)}` : ""}`,
  );
export const fetchVentasPorRuta = (mes: string) =>
  obtener<VentaPorRuta[]>(`/api/ventas/por-ruta?mes=${encodeURIComponent(mes)}`);
export const fetchVentasResumen = (mes: string) =>
  obtener<VentasResumen>(`/api/ventas/resumen?mes=${encodeURIComponent(mes)}`);
export const fetchRutero = (codigoRuta: string) =>
  obtener<DiaRutero[]>(`/api/rutas/${encodeURIComponent(codigoRuta)}/rutero`);
export const fetchParadas = (codigoRuta: string, fecha: string) =>
  obtener<ParadaDia[]>(`/api/rutas/${encodeURIComponent(codigoRuta)}/paradas?fecha=${encodeURIComponent(fecha)}`);
