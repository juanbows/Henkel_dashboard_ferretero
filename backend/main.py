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


def _sumar_meses(mes: str, delta: int) -> str:
    """"2026-07" + 1 -> "2026-08". "2026-07" - 1 -> "2026-06"."""
    anio, num_mes = (int(p) for p in mes.split("-"))
    total = anio * 12 + (num_mes - 1) + delta
    return f"{total // 12}-{total % 12 + 1:02d}"


@app.get("/api/ventas/por-ruta")
def ventas_por_ruta(mes: str = Query(description="YYYY-MM, ej. 2026-07")):
    """Venta real agregada por ruta para ese mes (v_ventas_ruta_mes + ventas.ruta_id).

    A diferencia del detalle dia a dia por parada, esto no depende del cruce
    por NIT (ventas.ruta_id esta 100% poblado) — es venta real sin salvedades.
    """
    rutas = supabase.table("v_rutas_resumen").select("*").execute().data
    ventas_mes = (
        supabase.table("v_ventas_ruta_mes")
        .select("codigo_ruta,valor_total,clientes_con_venta")
        .eq("mes", f"{mes}-01")
        .execute()
        .data
    )
    ventas_por_codigo = {v["codigo_ruta"]: v for v in ventas_mes}

    return [
        {
            "codigo_ruta": r["codigo_ruta"],
            "pdv_activos": r["pdv_count"],
            "valor_total": ventas_por_codigo.get(r["codigo_ruta"], {}).get("valor_total", 0) or 0,
            "clientes_con_venta": ventas_por_codigo.get(r["codigo_ruta"], {}).get("clientes_con_venta", 0) or 0,
        }
        for r in rutas
    ]


@app.get("/api/ventas/resumen")
def ventas_resumen(mes: str = Query(description="YYYY-MM, ej. 2026-07")):
    """Total del mes, tendencia vs. el mes anterior y serie diaria (v_ventas_diarias)."""
    diarias = (
        supabase.table("v_ventas_diarias")
        .select("fecha,valor_total")
        .gte("fecha", f"{mes}-01")
        .lt("fecha", f"{_sumar_meses(mes, 1)}-01")
        .execute()
        .data
    )
    # agrupar por fecha (v_ventas_diarias viene por ruta, hay que sumar las rutas)
    por_fecha: dict[str, float] = {}
    for fila in diarias:
        por_fecha[fila["fecha"]] = por_fecha.get(fila["fecha"], 0) + (fila["valor_total"] or 0)

    total_mes = sum(por_fecha.values())

    mes_anterior = _sumar_meses(mes, -1)
    total_mes_anterior_rows = (
        supabase.table("v_ventas_ruta_mes")
        .select("valor_total")
        .eq("mes", f"{mes_anterior}-01")
        .execute()
        .data
    )
    total_mes_anterior = sum(r["valor_total"] or 0 for r in total_mes_anterior_rows)
    tendencia_pct = (
        round((total_mes - total_mes_anterior) / total_mes_anterior * 100, 1)
        if total_mes_anterior
        else None
    )

    return {
        "mes": mes,
        "totalMes": total_mes,
        "tendenciaPct": tendencia_pct,
        "serieDiaria": [{"fecha": f, "valor": v} for f, v in sorted(por_fecha.items())],
    }
