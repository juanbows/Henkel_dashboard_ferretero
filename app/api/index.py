"""API minima del dashboard — unico lugar que usa la key service_role.

El navegador nunca ve esta key: llama a esta API, y esta API llama a Supabase.
Lee de vistas SQL (supabase/migrations/*_agrega_vistas_*.sql) en vez de tocar
las tablas directamente, para no repetir joins/casteos en Python.

Vive en app/api/ (no en una carpeta backend/ aparte) porque asi lo espera
Vercel: se despliega como funcion serverless de Python en el MISMO proyecto
que el frontend, con app/vercel.json reescribiendo /api/* hacia esta funcion
-- produccion es mismo origen, sin CORS. Ver app/api/README.md.

Cubre los datos REALES del dashboard: puntos del mapa, rutas, recorrido,
ventas por ruta, y el detalle dia a dia / paradas de cada ruta (ver
_venta_es_promedio mas abajo para la salvedad de ese ultimo grupo). Lo unico
que sigue siendo ejemplo en el frontend es AlertsView.

Desarrollo local:
    cd app/api
    python3 -m venv venv && source venv/bin/activate
    pip install -r requirements.txt
    cp .env.example .env   # y pegar la service_role key (nunca se comitea)
    uvicorn index:app --reload --port 8000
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

# Solo importa en desarrollo local (Vite en 5173, esta API en 8000 aparte).
# En produccion el frontend y esta funcion viven en el mismo dominio de
# Vercel (ver app/vercel.json) asi que el navegador nunca dispara CORS.
# Sigue sin haber capa de auth (ver documento de arquitectura, JWT+roles) —
# cualquiera con la URL publica tiene acceso de lectura via service_role.
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:5173"],
    allow_methods=["GET"],
    allow_headers=["*"],
)


def _fetch_todas_las_filas(fabrica_query, tamano_pagina: int = 1000) -> list:
    """PostgREST (Supabase) limita cada respuesta a 1000 filas por default --
    sin esto, un select() de una tabla con mas de 1000 filas se trunca en
    silencio (paso real: /api/puntos-venta devolvia 1000 de ~2017 puntos,
    cortando justo a los clientes con cliente_id mas alto -- los agregados en
    la ampliacion de 6 meses -- y por eso el trazado de rutas con esos
    clientes quedaba roto). fabrica_query es una funcion que arma un query
    builder nuevo en cada pagina (no se puede reusar uno ya ejecutado).
    """
    filas: list = []
    inicio = 0
    while True:
        resp = fabrica_query().range(inicio, inicio + tamano_pagina - 1).execute()
        filas.extend(resp.data)
        if len(resp.data) < tamano_pagina:
            break
        inicio += tamano_pagina
    return filas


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
    """Puntos de venta reales con coordenada, como GeoJSON (v_puntos_venta).

    Pagina con _fetch_todas_las_filas: son ~2017 filas sin filtro, por encima
    del limite de 1000 de PostgREST.
    """
    def query():
        q = supabase.table("v_puntos_venta").select("*")
        return q.eq("codigo_ruta", ruta) if ruta else q

    filas = _fetch_todas_las_filas(query)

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
def recorrido_de_ruta(
    codigo_ruta: str,
    fecha: str | None = Query(default=None, description="YYYY-MM-DD; si se omite, usa el dia con mas puntos"),
    mes: str | None = Query(default=None, description="YYYY-MM; sin `fecha`, restringe el 'mejor dia' a este mes en vez de toda la historia"),
):
    """Secuencia real de paradas de una ruta en un dia (v_ruta_puntos), ordenada por orden_visita.

    Sin `fecha`: usa el dia con mas puntos para esa ruta. Si ademas se pasa
    `mes`, ese "mejor dia" se busca SOLO dentro de ese mes (via v_rutero_dia)
    -- necesario porque no todos los meses tienen rutero cargado para todas
    las rutas (ej. ESF-D-007/008 no tienen junio, hueco real). Sin `mes`,
    usa el mejor dia de toda la historia (v_mejor_dia_por_ruta).
    """
    if not fecha:
        if mes:
            mejor = (
                supabase.table("v_rutero_dia")
                .select("fecha")
                .eq("codigo_ruta", codigo_ruta)
                .gte("fecha", f"{mes}-01")
                .lt("fecha", f"{_sumar_meses(mes, 1)}-01")
                .order("puntos_programados", desc=True)
                .limit(1)
                .execute()
                .data
            )
            if not mejor:
                raise HTTPException(status_code=404, detail=f"No hay recorrido cargado para {codigo_ruta} en {mes}")
            fecha = mejor[0]["fecha"]
        else:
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


def _venta_es_promedio(codigo_ruta: str, fecha: str) -> bool:
    """True si el valor de venta de ese punto/dia es un PROMEDIO de referencia,
    no la venta real de esa visita puntual.

    Viene de rutas_puntos.sell_out_referencia, que a su vez viene tal cual del
    Excel del rutero -- pero ese Excel tuvo dos formatos incompatibles en el
    historico (ver docs/hallazgos-visitas-sgi.md, "Ruteros ampliado -- 6
    meses"): febrero-mayo 2026 trajo la columna "PROMEDIO $ SELL OUT" (un
    promedio fijo que se repite en cada visita del cliente, verificado en
    vivo), junio en adelante trae "SELL OUT" real. ESF-D-012 (papelero)
    siempre fue formato ampliado, aunque hoy no tiene ningun valor cargado
    (0% de cobertura) asi que en la practica esto no se le nota todavia.
    """
    if codigo_ruta == "ESF-D-012":
        return True
    return fecha < "2026-06-01"


@app.get("/api/rutas/{codigo_ruta}/rutero")
def rutero_de_ruta(codigo_ruta: str):
    """Dia a dia real de la ruta (v_rutero_dia), toda la historia cargada.

    ventaEsPromedio marca los dias donde ventaTotal no es la venta real de
    ese dia sino el promedio de referencia descrito en _venta_es_promedio.
    """
    filas = (
        supabase.table("v_rutero_dia")
        .select("fecha,puntos_programados,puntos_con_venta,venta_total")
        .eq("codigo_ruta", codigo_ruta)
        .order("fecha")
        .execute()
        .data
    )
    return [
        {
            "fecha": f["fecha"],
            "mes": f["fecha"][:7],
            "puntosProgramados": f["puntos_programados"],
            "puntosConVenta": f["puntos_con_venta"],
            "ventaTotal": f["venta_total"],
            "ventaEsPromedio": _venta_es_promedio(codigo_ruta, f["fecha"]),
        }
        for f in filas
    ]


@app.get("/api/rutas/{codigo_ruta}/paradas")
def paradas_de_ruta(codigo_ruta: str, fecha: str = Query(description="YYYY-MM-DD")):
    """Paradas reales de un dia (v_ruta_puntos_historial): para cada punto,
    la fecha y venta de SU ejecucion anterior en esa misma ruta (calculado
    con lag() sobre rutas_puntos, no cruzando contra ventas -- esa tabla solo
    resuelve ~79% de las filas por NIT, esto usa una fuente 100% propia de
    la ruta).

    No incluye distancia/duracion entre paradas: tramos_distancia (la cache
    pensada para eso) esta creada pero vacia todavia -- no hay ese dato real,
    y no se debe inventar.
    """
    filas = (
        supabase.table("v_ruta_puntos_historial")
        .select("orden_visita,cliente_id,nombre,venta,fecha_visita_anterior,venta_visita_anterior")
        .eq("codigo_ruta", codigo_ruta)
        .eq("fecha", fecha)
        .order("orden_visita")
        .execute()
        .data
    )
    if not filas:
        raise HTTPException(status_code=404, detail=f"Sin paradas para {codigo_ruta} en {fecha}")

    return [
        {
            "orden": f["orden_visita"],
            "clienteId": f["cliente_id"],
            "nombre": f["nombre"],
            "venta": f["venta"],
            "ventaEsPromedio": _venta_es_promedio(codigo_ruta, fecha),
            "ultimaVisita": f["fecha_visita_anterior"],
            "ventaUltimaVisita": f["venta_visita_anterior"],
            "ventaUltimaVisitaEsPromedio": (
                _venta_es_promedio(codigo_ruta, f["fecha_visita_anterior"]) if f["fecha_visita_anterior"] else None
            ),
        }
        for f in filas
    ]
