"""API minima del dashboard — unico lugar que usa la key service_role.

El navegador nunca ve esta key: llama a esta API, y esta API llama a Supabase.
Lee de vistas SQL (supabase/migrations/*_agrega_vistas_*.sql) en vez de tocar
las tablas directamente, para no repetir joins/casteos en Python.

Vive en app/api/ (no en una carpeta backend/ aparte) porque asi lo espera
Vercel: se despliega como funcion serverless de Python en el MISMO proyecto
que el frontend, con app/vercel.json reescribiendo /api/* hacia esta funcion
-- produccion es mismo origen, sin CORS. Ver app/api/README.md.

Cubre los datos REALES del dashboard: puntos del mapa, rutas, recorrido,
ventas por ruta, y el detalle dia a dia de cada ruta (el "rutero" combina
programacion real de rutas_puntos con venta real de la tabla ventas -- ver
rutero_de_ruta mas abajo). Lo unico que sigue siendo ejemplo en el frontend
es AlertsView.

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


# Rutas ocultas en la UI por ahora (instruccion del usuario, 2026-09-02).
# ESF-D-012 es la ruta de distribuidores/papelera: 123 mayoristas visitados
# ~29 veces cada uno y CERO venta en todo el historico, porque el archivo de
# sell-out no cubre ese canal. Se veia como 0% de productividad, que es
# enganoso -- no es que no vendan, es que esa venta no se mide aca.
#
# Solo se oculta de la UI: los datos siguen intactos y los endpoints por
# codigo de ruta siguen respondiendo si se los llama directo. Para volver a
# mostrarla, vaciar este set.
RUTAS_OCULTAS = {"ESF-D-012"}


@app.get("/api/rutas")
def listar_rutas():
    """Rutas reales con su conteo de puntos de venta (v_rutas_resumen),
    sin las de RUTAS_OCULTAS."""
    resp = supabase.table("v_rutas_resumen").select("*").execute()
    return [r for r in resp.data if r["codigo_ruta"] not in RUTAS_OCULTAS]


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
def puntos_venta(
    ruta: str | None = Query(default=None, description="Filtra por codigo_ruta, ej. ESF-D-007"),
    mes: str | None = Query(default=None, description="YYYY-MM. Solo tiene efecto si se pasa junto con ruta"),
):
    """Puntos de venta reales con coordenada, como GeoJSON.

    Sin `mes`: v_puntos_venta, que ubica a cada cliente en la ruta de su
    asignacion MAS RECIENTE (toda la historia). Con `ruta` + `mes` juntos:
    v_puntos_venta_ruta_mes, que en cambio usa el rutero real de ese mes
    puntual -- un cliente puede haber estado en esta ruta ese mes aunque su
    asignacion mas reciente (mas adelante en el tiempo) haya sido otra.
    Sin esto, el mapa mostraba puntos que nunca estuvieron en esa ruta ese
    mes (o le faltaban los que si estuvieron pero luego se reasignaron).

    Pagina con _fetch_todas_las_filas: son ~2017 filas sin filtro, por encima
    del limite de 1000 de PostgREST.
    """
    def query():
        if ruta and mes:
            return (
                supabase.table("v_puntos_venta_ruta_mes")
                .select("*")
                .eq("codigo_ruta", ruta)
                .eq("mes", f"{mes}-01")
            )
        q = supabase.table("v_puntos_venta").select("*")
        return q.eq("codigo_ruta", ruta) if ruta else q

    filas = _fetch_todas_las_filas(query)

    # Sin filtro de ruta, v_puntos_venta etiqueta a cada cliente con su
    # asignacion MAS RECIENTE, que puede ser una ruta oculta aunque el
    # cliente tambien pertenezca a una visible (pasa con 1 de los 123 de
    # ESF-D-012). Por eso no alcanza con descartar por codigo_ruta: solo se
    # esconde al cliente si TODAS sus rutas estan ocultas.
    if RUTAS_OCULTAS and not ruta:
        candidatos = [f["cliente_id"] for f in filas if f["codigo_ruta"] in RUTAS_OCULTAS]
        rescatados: dict[int, str] = {}
        if candidatos:
            visibles = _fetch_todas_las_filas(
                lambda: supabase.table("v_ruta_puntos_historial")
                .select("cliente_id,codigo_ruta")
                .in_("cliente_id", candidatos)
            )
            for v in visibles:
                if v["codigo_ruta"] not in RUTAS_OCULTAS:
                    rescatados.setdefault(v["cliente_id"], v["codigo_ruta"])
        filtradas = []
        for f in filas:
            if f["codigo_ruta"] not in RUTAS_OCULTAS:
                filtradas.append(f)
            elif f["cliente_id"] in rescatados:
                # Se queda, pero con su ruta visible: dejarle la etiqueta de
                # la ruta oculta mostraria en el popup una ruta que la UI ya
                # no lista.
                filtradas.append({**f, "codigo_ruta": rescatados[f["cliente_id"]]})
        filas = filtradas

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


@app.get("/api/rutas/{codigo_ruta}/rutero")
def rutero_de_ruta(codigo_ruta: str):
    """Dia a dia de la ruta, toda la historia cargada: cuantos puntos estaban
    programados (real, rutas_puntos) + cuanto vendio realmente ese dia (real,
    tabla ventas por ruta+fecha_pedido).

    Antes ventaTotal/puntosConVenta salian de rutas_puntos.sell_out_referencia
    (la columna "SELL OUT" que trae el propio Excel del rutero). Se
    verifico en vivo (2026-08-06, ver commit) que ese valor NUNCA es la venta
    real de una visita puntual, en NINGUN mes: por cliente es una cifra fija
    que se repite durante semanas/meses (confirmado en 4 rutas distintas) --
    un promedio de referencia que se actualiza cada tanto, no una
    transaccion. La venta real vive en la tabla `ventas` (ruta_id 100%
    poblado, auditada fila por fila contra el Excel fuente real).

    Se devuelve la union de fechas de las 3 fuentes: un dia puede tener
    programacion sin venta ese dia exacto (o viceversa, si una venta real
    cae en una fecha sin rutero) -- se muestra 0 en la que falte, no se
    inventa.

    pedidosGestionados es DISTINTO de ventaTotal: sale de v_pedidos_gestionados_diarios
    (fuente GESTIONADO, VENTAS.xlsx) -- son pedidos, la mayoria todavia sin
    confirmar entrega (ver commit 2026-08-12). Nunca se suma a ventaTotal
    para no mostrar un pedido sin confirmar como si fuera venta real.
    """
    programados = (
        supabase.table("v_rutero_dia")
        .select("fecha,puntos_programados")
        .eq("codigo_ruta", codigo_ruta)
        .execute()
        .data
    )
    ventas_dia = (
        supabase.table("v_ventas_diarias")
        .select("fecha,valor_total,clientes_con_venta")
        .eq("codigo_ruta", codigo_ruta)
        .execute()
        .data
    )
    pedidos_dia = (
        supabase.table("v_pedidos_gestionados_diarios")
        .select("fecha,valor_total")
        .eq("codigo_ruta", codigo_ruta)
        .execute()
        .data
    )

    por_fecha: dict[str, dict] = {}
    for f in programados:
        por_fecha[f["fecha"]] = {"puntosProgramados": f["puntos_programados"], "ventaTotal": 0, "clientesConVenta": 0, "pedidosGestionados": 0}
    for f in ventas_dia:
        entrada = por_fecha.setdefault(f["fecha"], {"puntosProgramados": 0, "ventaTotal": 0, "clientesConVenta": 0, "pedidosGestionados": 0})
        entrada["ventaTotal"] = f["valor_total"] or 0
        entrada["clientesConVenta"] = f["clientes_con_venta"] or 0
    for f in pedidos_dia:
        entrada = por_fecha.setdefault(f["fecha"], {"puntosProgramados": 0, "ventaTotal": 0, "clientesConVenta": 0, "pedidosGestionados": 0})
        entrada["pedidosGestionados"] = f["valor_total"] or 0

    return [
        {"fecha": fecha, "mes": fecha[:7], **datos}
        for fecha, datos in sorted(por_fecha.items())
    ]


@app.get("/api/clientes")
def listar_clientes(
    ruta: str | None = Query(default=None, description="Filtra por codigo_ruta"),
    mes: str | None = Query(default=None, description="YYYY-MM; solo tiene efecto junto con ruta"),
):
    """Lista de clientes (tiendas) con su ultima visita y ultima compra reales
    (v_clientes_resumen), para el drill-down de 'Ventas por ruta'.

    Sin filtro: todos los clientes activos. Con `ruta` + `mes`: solo los que
    tuvieron rutero real en esa ruta+mes (mismo criterio que v_puntos_venta_ruta_mes,
    ver ese endpoint) -- el codigo_ruta de v_clientes_resumen es la asignacion
    MAS RECIENTE de todos los tiempos, no sirve para filtrar por mes puntual.
    """
    if ruta and mes:
        pertenecen = (
            supabase.table("v_puntos_venta_ruta_mes")
            .select("cliente_id")
            .eq("codigo_ruta", ruta)
            .eq("mes", f"{mes}-01")
            .execute()
            .data
        )
        ids = [p["cliente_id"] for p in pertenecen]
        if not ids:
            return []
        filas = _fetch_todas_las_filas(
            lambda: supabase.table("v_clientes_resumen").select("*").in_("cliente_id", ids)
        )
    else:
        def query():
            q = supabase.table("v_clientes_resumen").select("*")
            return q.eq("codigo_ruta", ruta) if ruta else q

        filas = _fetch_todas_las_filas(query)

    return filas


@app.get("/api/clientes/{cliente_id}/detalle")
def detalle_cliente(cliente_id: int):
    """Detalle real de una tienda: ultima visita, ultima compra + monto,
    productos de esa ultima compra, serie mensual de venta (para el grafico
    del panel) y productos sugeridos para la proxima visita.

    cliente_id no resuelve para ~21% de las filas de ventas (cruce por NIT,
    ver docs/hallazgos-visitas-sgi.md) -- para esas tiendas, ultima_compra/
    monto/productos pueden salir vacios aunque la tienda si haya comprado,
    si esa compra puntual no resolvio a este cliente.

    distribucionCategoria: venta historica repartida por categoria de
    producto (v_ventas_cliente_categoria), para el grafico de dona del
    panel. Ojo: hasta 2026-08-31 "Sin categoria" era el bucket mas grande
    de la base por 9 productos mal enlazados (ver migracion
    20260831180000) -- si vuelve a aparecer grande, sospechar del ETL
    antes que del negocio.

    productosSugeridos: productos que este cliente compra recurrentemente
    en su historial real (v_ventas_cliente_producto, todo el tiempo) pero
    que NO llevo en su ultima compra -- no es una prediccion inventada, es
    "esto es lo que suele comprar y no llevo la ultima vez" (decision
    2026-08-31). Se ordena por peso historico total, pero cantidad/valor de
    cada producto son el PROMEDIO por compra (suma / veces comprado,
    ignorando devoluciones) -- no el acumulado de todo el historial, que
    exageraba el numero (decision 2026-09-03).
    """
    resumen = supabase.table("v_clientes_resumen").select("*").eq("cliente_id", cliente_id).execute().data
    if not resumen:
        raise HTTPException(status_code=404, detail="Cliente no encontrado")
    resumen = resumen[0]

    productos = []
    if resumen["ultima_compra"]:
        productos = (
            supabase.table("v_ventas_cliente_producto")
            .select("producto,marca,cantidad,valor")
            .eq("cliente_id", cliente_id)
            .eq("fecha_pedido", resumen["ultima_compra"])
            .order("valor", desc=True)
            .execute()
            .data
        )

    # v_ventas_cliente_producto ya agrupa por (cliente, fecha, producto): cada
    # fila de historial_productos es una compra real distinta de ese producto,
    # asi que contar filas = contar veces comprado, sin necesidad de traer
    # fecha_pedido aparte.
    historial_productos = _fetch_todas_las_filas(
        lambda: supabase.table("v_ventas_cliente_producto")
        .select("producto,marca,cantidad,valor")
        .eq("cliente_id", cliente_id)
    )
    en_ultima_compra = {p["producto"] for p in productos}
    agregado_por_producto: dict[str, dict] = {}
    for p in historial_productos:
        if p["producto"] in en_ultima_compra:
            continue
        valor = p["valor"] or 0
        # Una devolucion (fila negativa) no es "una vez que lo llevo" -- se
        # descarta de la cuenta y de la suma, no solo se neteria (decision
        # 2026-09-03: el sugerido debe reflejar compra real, no un neto que
        # una devolucion grande puede incluso volver negativo).
        if valor <= 0:
            continue
        acc = agregado_por_producto.setdefault(
            p["producto"], {"producto": p["producto"], "marca": p["marca"], "cantidad": 0, "valor": 0, "veces": 0}
        )
        acc["cantidad"] += p["cantidad"] or 0
        acc["valor"] += valor
        acc["veces"] += 1
    # El orden sigue siendo por peso historico total (que tanto le importa
    # este producto a esta tienda), pero lo que se MUESTRA por producto es el
    # promedio real por compra -- lo que suele llevar en una visita típica,
    # segun cuantas veces y cuanto llevo cada vez -- no la suma de todo el
    # historial (eso exageraba el numero: sonaba a "va a comprar un monton").
    productos_sugeridos = [
        {
            "producto": p["producto"],
            "marca": p["marca"],
            "cantidad": round(p["cantidad"] / p["veces"]),
            "valor": round(p["valor"] / p["veces"]),
            "vecesComprado": p["veces"],
        }
        for p in sorted(agregado_por_producto.values(), key=lambda p: p["valor"], reverse=True)
    ][:5]

    serie = (
        supabase.table("v_ventas_cliente_mes")
        .select("mes,valor_total")
        .eq("cliente_id", cliente_id)
        .order("mes")
        .execute()
        .data
    )

    distribucion_categoria = (
        supabase.table("v_ventas_cliente_categoria")
        .select("categoria,valor")
        .eq("cliente_id", cliente_id)
        .order("valor", desc=True)
        .execute()
        .data
    )

    return {
        **resumen,
        "productosUltimaCompra": productos,
        "productosSugeridos": productos_sugeridos,
        "serieMensual": serie,
        "distribucionCategoria": [d for d in distribucion_categoria if (d["valor"] or 0) > 0],
    }


@app.get("/api/clientes/{cliente_id}/productos-mes")
def productos_mes_cliente(cliente_id: int, mes: str = Query(description="YYYY-MM")):
    """Productos que generaron la venta de ESE mes puntual para este cliente
    -- para el clic sobre un punto del gráfico de venta mensual
    (GraficoVentaMensualCliente), que hasta ahora solo mostraba el total.
    Re-agrega v_ventas_cliente_producto (que viene por dia exacto) sobre
    todo el mes.
    """
    mes_inicio = f"{mes}-01"
    mes_fin = _mes_menos(f"{mes}-01", -1)
    filas = _fetch_todas_las_filas(
        lambda: supabase.table("v_ventas_cliente_producto")
        .select("fecha_pedido,producto,marca,cantidad,valor")
        .eq("cliente_id", cliente_id)
        .gte("fecha_pedido", mes_inicio)
        .lt("fecha_pedido", mes_fin)
    )
    acumulado: dict[str, dict] = {}
    for f in filas:
        acc = acumulado.setdefault(f["producto"], {"producto": f["producto"], "marca": f["marca"], "cantidad": 0, "valor": 0})
        acc["cantidad"] += f["cantidad"] or 0
        acc["valor"] += f["valor"] or 0
    return sorted(acumulado.values(), key=lambda p: p["valor"] or 0, reverse=True)


def _mes_menos(mes: str, n: int) -> str:
    """mes es 'YYYY-MM-01'; devuelve el mismo formato n meses antes."""
    anio, mes_num, _ = (int(p) for p in mes.split("-"))
    total = anio * 12 + (mes_num - 1) - n
    return f"{total // 12}-{total % 12 + 1:02d}-01"


@app.get("/api/rutas/{codigo_ruta}/paradas")
def paradas_de_ruta(codigo_ruta: str, fecha: str = Query(description="YYYY-MM-DD")):
    """Paradas reales de un dia (v_ruta_puntos_historial): orden de visita,
    cliente, y su productividad real por venta (v_ventas_cliente_mes,
    fuente SELL_OUT) -- cuanto compro en el mes de `fecha` y cuanto en su
    ultima compra antes de ese mes.

    Tambien devuelve `rendimientoMensual`: la venta combinada de ESTOS
    puntos (no de toda la ruta) en los ultimos 6 meses -- sirve para ver
    tendencia real de este grupo de tiendas y como referencia de meta,
    reemplaza la comparacion anterior contra "ultimas veces de la ruta"
    (decision 2026-08-31, ver DetalleRutaPanel).

    No incluye distancia/duracion entre paradas: tramos_distancia (la cache
    pensada para eso) esta creada pero vacia todavia -- no hay ese dato real,
    y no se debe inventar.

    Ojo: cliente_id no resuelve para ~21% de las filas de ventas (cruce por
    NIT, ver docs/hallazgos-visitas-sgi.md) -- una parada sin compra este mes
    puede tener venta real que simplemente no enlazo a este cliente_id.

    Dias sin rutero agendado pero CON venta real (extra-ruta): en vez de
    devolver vacio (como antes), se usa v_ventas_cliente_dia para mostrar
    quien realmente compro ese dia -- no sale del rutero (no aplica orden de
    visita), sale de la venta real por cliente+dia. `extraRuta: true` en
    cada fila le avisa al frontend que esto no es un listado de paradas
    agendadas (decision 2026-08-31).
    """
    filas = (
        supabase.table("v_ruta_puntos_historial")
        .select("orden_visita,cliente_id,nombre")
        .eq("codigo_ruta", codigo_ruta)
        .eq("fecha", fecha)
        .order("orden_visita")
        .execute()
        .data
    )
    extra_ruta = False
    if not filas:
        ventas_dia = (
            supabase.table("v_ventas_cliente_dia")
            .select("cliente_id,nombre,valor_total")
            .eq("codigo_ruta", codigo_ruta)
            .eq("fecha", fecha)
            .order("valor_total", desc=True)
            .execute()
            .data
        )
        if not ventas_dia:
            raise HTTPException(status_code=404, detail=f"Sin paradas ni venta real para {codigo_ruta} en {fecha}")
        extra_ruta = True
        filas = [
            {"orden_visita": None, "cliente_id": v["cliente_id"], "nombre": v["nombre"]} for v in ventas_dia
        ]

    mes_actual = fecha[:7] + "-01"
    ids = [f["cliente_id"] for f in filas]
    ventas_mes = _fetch_todas_las_filas(
        lambda: supabase.table("v_ventas_cliente_mes").select("cliente_id,mes,valor_total").in_("cliente_id", ids)
    )
    por_cliente: dict[int, list[dict]] = {}
    valor_por_mes: dict[str, float] = {}
    for v in ventas_mes:
        por_cliente.setdefault(v["cliente_id"], []).append(v)
        valor_por_mes[v["mes"]] = valor_por_mes.get(v["mes"], 0) + (v["valor_total"] or 0)

    meses_ventana = [_mes_menos(mes_actual, n) for n in range(5, -1, -1)]
    rendimiento_mensual = [{"mes": m, "valor": valor_por_mes.get(m, 0)} for m in meses_ventana]

    paradas = []
    for f in filas:
        historial_cliente = sorted(por_cliente.get(f["cliente_id"], []), key=lambda v: v["mes"])
        compra_este_mes = next((v["valor_total"] for v in historial_cliente if v["mes"] == mes_actual), None)
        anteriores = [v for v in historial_cliente if v["mes"] < mes_actual and v["valor_total"]]
        ultima_compra_antes = anteriores[-1] if anteriores else None
        paradas.append(
            {
                "orden": f["orden_visita"],
                "clienteId": f["cliente_id"],
                "nombre": f["nombre"],
                "compraEsteMes": compra_este_mes,
                "ultimaCompraAntesMes": ultima_compra_antes["mes"] if ultima_compra_antes else None,
                "ultimaCompraAntesValor": ultima_compra_antes["valor_total"] if ultima_compra_antes else None,
            }
        )
    return {"paradas": paradas, "rendimientoMensual": rendimiento_mensual, "extraRuta": extra_ruta}
