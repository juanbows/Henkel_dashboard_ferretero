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

async function obtener<T>(ruta: string): Promise<T> {
  const r = await fetch(`${API_BASE}${ruta}`);
  if (!r.ok) throw new Error(`${ruta} respondió ${r.status} — ¿está corriendo el backend? (cd backend && uvicorn main:app --reload --port 8000)`);
  return r.json();
}

export const fetchRutas = () => obtener<RutaResumen[]>("/api/rutas");
export const fetchResumen = () => obtener<Resumen>("/api/resumen");
export const fetchPuntosVenta = () => obtener<GeoJSON.FeatureCollection>("/api/puntos-venta");
export const fetchRecorrido = (codigoRuta: string) =>
  obtener<Recorrido>(`/api/rutas/${encodeURIComponent(codigoRuta)}/recorrido`);
