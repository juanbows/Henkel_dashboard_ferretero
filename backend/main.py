"""Backend minimo del dashboard — unico lugar que usa la key service_role.

El navegador nunca ve esta key: llama a esta API, y esta API llama a Supabase.
Lee de las vistas creadas en supabase/migrations/20260805093726_agrega_vistas_api.sql
(v_puntos_venta, v_rutas_resumen, v_ruta_puntos, v_mejor_dia_por_ruta) en vez de
tocar las tablas con SQL propio, para no repetir esa logica en dos lados.

Alcance de este backend por ahora: los datos REALES que ya estaban bloqueados
por no tener como leer Supabase desde el navegador (puntos del mapa, rutas,
recorrido). El detalle dia a dia / paradas / comparador del panel de rutas
sigue siendo la data de ejemplo del frontend — esa es una tarea aparte
(cruce ventas-visitas, con una decision de negocio pendiente todavia).

Desarrollo:
    python3 -m venv venv && source venv/bin/activate
    pip install -r requirements.txt
    cp .env.example .env   # y pegar la service_role key (nunca se comitea)
    uvicorn main:app --reload --port 8000
"""

import os

from dotenv import load_dotenv
from fastapi import FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware
from supabase import create_client, Client

load_dotenv()

SUPABASE_URL = os.environ["SUPABASE_URL"]
SUPABASE_SERVICE_ROLE_KEY = os.environ["SUPABASE_SERVICE_ROLE_KEY"]

supabase: Client = create_client(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY)

app = FastAPI(title="Dashboard rutas ferretero — API")

# Solo para desarrollo local. Si esto se despliega alguna vez, restringir a
# los dominios reales del frontend y agregar autenticacion — hoy cualquiera
# que le pegue a esta API con red hacia ella puede leer estos endpoints,
# porque todavia no hay capa de auth (ver documento de arquitectura, JWT+roles).
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:5173"],
    allow_methods=["GET"],
    allow_headers=["*"],
)


@app.get("/api/health")
def health():
    return {"status": "ok"}


@app.get("/api/rutas")
def listar_rutas():
    """Rutas reales con su conteo de puntos de venta (v_rutas_resumen)."""
    resp = supabase.table("v_rutas_resumen").select("*").execute()
    return resp.data


@app.get("/api/resumen")
def resumen():
    """Conteos reales de clientes, para reemplazar las constantes fijas del frontend."""
    total = supabase.table("clientes").select("cliente_id", count="exact").eq("estado", "ACTIVO").execute()
    sin_coordenada = (
        supabase.table("clientes")
        .select("cliente_id", count="exact")
        .eq("estado", "ACTIVO")
        .is_("coordenadas", "null")
        .execute()
    )
    return {
        "totalPuntosVenta": total.count,
        "puntosSinGeocodificar": sin_coordenada.count,
    }


@app.get("/api/puntos-venta")
def puntos_venta(ruta: str | None = Query(default=None, description="Filtra por codigo_ruta, ej. ESF-D-007")):
    """Puntos de venta reales con coordenada, como GeoJSON (v_puntos_venta)."""
    query = supabase.table("v_puntos_venta").select("*")
    if ruta:
        query = query.eq("codigo_ruta", ruta)
    filas = query.execute().data

    features = [
        {
            "type": "Feature",
            "geometry": {"type": "Point", "coordinates": [f["lon"], f["lat"]]},
            "properties": {
                "cliente_id": f["cliente_id"],
                "nombre": f["nombre"],
                "direccion": f["direccion"],
                "zona": f["zona"],
                "codigo_ruta": f["codigo_ruta"],
            },
        }
        for f in filas
        if f["lon"] is not None and f["lat"] is not None
    ]
    return {"type": "FeatureCollection", "features": features}


@app.get("/api/rutas/{codigo_ruta}/recorrido")
def recorrido_de_ruta(codigo_ruta: str, fecha: str | None = Query(default=None, description="YYYY-MM-DD; si se omite, usa el dia con mas puntos")):
    """Secuencia real de paradas de una ruta en un dia (v_ruta_puntos), ordenada por orden_visita.

    Si no se pasa `fecha`, usa el dia con mas puntos para esa ruta
    (v_mejor_dia_por_ruta) — el resto del historico tiene el mismo dato
    disponible, solo hay que pasar la fecha explicita.
    """
    if not fecha:
        mejor = (
            supabase.table("v_mejor_dia_por_ruta")
            .select("fecha_ejecucion")
            .eq("codigo_ruta", codigo_ruta)
            .execute()
            .data
        )
        if not mejor:
            raise HTTPException(status_code=404, detail=f"No hay recorrido cargado para {codigo_ruta}")
        fecha = mejor[0]["fecha_ejecucion"]

    filas = (
        supabase.table("v_ruta_puntos")
        .select("cliente_id,orden_visita,nombre,lon,lat")
        .eq("codigo_ruta", codigo_ruta)
        .eq("fecha_ejecucion", fecha)
        .order("orden_visita")
        .execute()
        .data
    )
    if not filas:
        raise HTTPException(status_code=404, detail=f"Sin puntos para {codigo_ruta} en {fecha}")

    return {
        "codigo_ruta": codigo_ruta,
        "fecha": fecha,
        "puntos": [{"cliente_id": f["cliente_id"], "orden_visita": f["orden_visita"]} for f in filas],
    }
