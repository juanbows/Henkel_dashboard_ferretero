#!/usr/bin/env python3
"""Busca el mejor dia de ruta para mostrar en una presentacion: paradas cerca
unas de otras, buena venta y datos completos. Ver docs/caso-ejemplo-presentacion.md.

Solo lee (vistas y tablas via la API de Supabase, con la misma llave de
app/api/.env que usa el backend). No imprime nombres de tiendas (Ley 1581):
las paradas salen por orden de visita y cliente_id.

Uso (con el entorno virtual del backend, que ya trae supabase y dotenv):
    app/api/venv/bin/python scripts/buscar_caso_ejemplo.py
    app/api/venv/bin/python scripts/buscar_caso_ejemplo.py --desde 2026-07-01 --hasta 2026-09-30
"""

import argparse
import csv
import glob
import math
import os
import statistics
from collections import defaultdict

from dotenv import load_dotenv
from supabase import create_client

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# Filtros duros. Un dia que no los cumple no se puntua.
PARADAS_MIN, PARADAS_MAX = 14, 30
RADIO_MAX_KM = 3.5       # toda parada a menos de esto del centro del recorrido
TRAMO_MAX_KM = 4.0       # ningun salto largo entre paradas
RANGO_MIN = 0.8          # al menos 80% de las paradas con rango de la Red maestra

# Puntaje (0 a 1). No se usa "compro el mismo dia de la visita": el sell-out
# queda fechado cuando factura el distribuidor, y casi nunca coincide (mediana
# 0 tiendas por dia, maximo 4 en may-sep 2026).
PESOS = {
    "compran_mes": 0.40,   # paradas que compraron en el mes / paradas
    "clientes_dia": 0.25,  # clientes con venta de la ruta ese dia / paradas (lo que muestra el panel)
    "compacta": 0.20,      # 1 - km por parada (tope 1 km)
    "venta_dia": 0.15,     # venta de la ruta ese dia / $2 millones (tope 1)
}


def km(a, b):
    f1, f2 = math.radians(a[0]), math.radians(b[0])
    dl = math.radians(b[1] - a[1])
    h = math.sin((f2 - f1) / 2) ** 2 + math.cos(f1) * math.cos(f2) * math.sin(dl / 2) ** 2
    return 12742 * math.asin(math.sqrt(h))


def meses_sin_comprar(compra_mes, ultima_antes, mes):
    """Misma regla que el semaforo de DetalleRutaPanel."""
    if compra_mes:
        return 0
    if not ultima_antes:
        return None
    ay, am = map(int, mes.split("-"))
    by, bm = map(int, ultima_antes[:7].split("-"))
    return (ay - by) * 12 + (am - bm)


def semaforo(meses):
    if meses is None or meses > 6:
        return "rojo"
    return "amarillo" if meses > 3 else "verde"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--desde", default="2026-05-01")
    ap.add_argument("--hasta", default="2026-09-30")
    ap.add_argument("--rutas", default="ESF-D-005,ESF-D-006,ESF-D-007,ESF-D-008,ESF-D-009,ESF-D-010,ESF-D-011")
    ap.add_argument("--env", default=os.path.join(RAIZ, "app", "api", ".env"))
    ap.add_argument("--sgi", default=os.path.join(RAIZ, "sgi (con coordenadas)"),
                    help="carpeta con los VISITAS_*.csv del SGI (local, no se comitea)")
    ap.add_argument("--top", type=int, default=10)
    args = ap.parse_args()
    rutas_pedidas = args.rutas.split(",")

    load_dotenv(args.env)
    sb = create_client(os.environ["SUPABASE_URL"], os.environ["SUPABASE_SERVICE_ROLE_KEY"])

    def todo(consulta):
        filas, i = [], 0
        while True:
            lote = consulta().range(i, i + 999).execute().data
            filas += lote
            if len(lote) < 1000:
                return filas
            i += 1000

    rutas = {r["ruta_id"]: r["codigo_ruta"] for r in
             sb.table("rutas").select("ruta_id,codigo_ruta").in_("codigo_ruta", rutas_pedidas).execute().data}
    paradas = todo(lambda: sb.table("rutas_puntos")
                   .select("ruta_id,fecha_ejecucion,orden_visita,cliente_id,duplicado_sospechoso")
                   .in_("ruta_id", list(rutas)).gte("fecha_ejecucion", args.desde)
                   .lte("fecha_ejecucion", args.hasta).order("ruta_punto_id"))
    ids = sorted({p["cliente_id"] for p in paradas})
    clientes, ventas_mes = {}, defaultdict(float)
    for i in range(0, len(ids), 300):
        bloque = ids[i:i + 300]
        for c in sb.table("clientes").select("cliente_id,id_punto_sgi,rango,zona_id,coordenadas") \
                .in_("cliente_id", bloque).execute().data:
            coords = (c["coordenadas"] or {}).get("coordinates")
            clientes[c["cliente_id"]] = {**c, "pt": (coords[1], coords[0]) if coords else None}
        for v in todo(lambda: sb.table("v_ventas_cliente_mes").select("cliente_id,mes,valor_total")
                      .in_("cliente_id", bloque).gte("mes", args.desde[:8] + "01")
                      .lte("mes", args.hasta[:8] + "01").order("cliente_id")):
            ventas_mes[(v["cliente_id"], v["mes"][:7])] += v["valor_total"] or 0
    tramos = defaultdict(list)
    for t in todo(lambda: sb.table("v_ruta_tramos")
                  .select("codigo_ruta,fecha_ejecucion,distancia_metros,duracion_segundos")
                  .in_("codigo_ruta", rutas_pedidas).gte("fecha_ejecucion", args.desde)
                  .lte("fecha_ejecucion", args.hasta).order("codigo_ruta")):
        tramos[(t["codigo_ruta"], t["fecha_ejecucion"])].append(t)
    venta_ruta_dia = defaultdict(lambda: [set(), 0.0])
    for v in todo(lambda: sb.table("v_ventas_cliente_dia").select("cliente_id,codigo_ruta,fecha,valor_total")
                  .in_("codigo_ruta", rutas_pedidas).gte("fecha", args.desde)
                  .lte("fecha", args.hasta).order("fecha")):
        x = venta_ruta_dia[(v["codigo_ruta"], v["fecha"])]
        if (v["valor_total"] or 0) > 0:
            x[0].add(v["cliente_id"])
        x[1] += v["valor_total"] or 0

    # Visitas reales del SGI (opcional: el export local llega hasta julio de 2026).
    visitas_sgi = set()
    for f in glob.glob(os.path.join(args.sgi, "VISITAS_*.csv")):
        with open(f, encoding="latin-1", newline="") as fh:
            for r in csv.DictReader(fh, delimiter=";"):
                fecha = (r.get("FECHA INICIAL") or "")[:10]
                if args.desde <= fecha <= args.hasta and (r.get("ID PV") or "").strip():
                    visitas_sgi.add((r["ID PV"].strip(), fecha))

    por_dia = defaultdict(list)
    for p in paradas:
        por_dia[(rutas[p["ruta_id"]], p["fecha_ejecucion"])].append(p)

    descartes, candidatos = defaultdict(int), []
    for (ruta, fecha), ps in por_dia.items():
        n, mes = len(ps), fecha[:7]
        if not PARADAS_MIN <= n <= PARADAS_MAX:
            descartes["fuera de 14-30 paradas"] += 1
            continue
        pts = [clientes[p["cliente_id"]]["pt"] for p in ps]
        ds = [t["distancia_metros"] for t in tramos[(ruta, fecha)] if t["distancia_metros"] is not None]
        if not all(pts):
            descartes["parada sin coordenada"] += 1
            continue
        if any(p["duplicado_sospechoso"] for p in ps):
            descartes["orden de visita reconstruido (duplicado_sospechoso)"] += 1
            continue
        if len(ds) != n - 1:
            descartes["tramos sin calcular"] += 1
            continue
        centro = (statistics.mean(p[0] for p in pts), statistics.mean(p[1] for p in pts))
        radio = max(km(centro, p) for p in pts)
        con_rango = sum(1 for p in ps if clientes[p["cliente_id"]]["rango"]) / n
        if radio > RADIO_MAX_KM or max(ds) / 1000 > TRAMO_MAX_KM:
            descartes["paradas dispersas o salto largo"] += 1
            continue
        if con_rango < RANGO_MIN:
            descartes["menos de 80% con rango"] += 1
            continue
        compran = sum(1 for p in ps if ventas_mes[(p["cliente_id"], mes)] > 0)
        clientes_dia, venta_dia = venta_ruta_dia[(ruta, fecha)]
        total_km = sum(ds) / 1000
        c = {
            "ruta": ruta, "fecha": fecha, "paradas": n, "km": total_km,
            "min": sum(t["duracion_segundos"] for t in tramos[(ruta, fecha)]) / 60,
            "tramo_med_m": statistics.median(ds), "tramo_max_km": max(ds) / 1000, "radio_km": radio,
            "compran_mes": compran,
            "venta_mes_paradas": sum(ventas_mes[(p["cliente_id"], mes)] for p in ps),
            "clientes_dia": len(clientes_dia), "venta_dia": venta_dia, "con_rango": con_rango,
            "visitadas_sgi": sum(1 for p in ps if clientes[p["cliente_id"]]["id_punto_sgi"]
                                 and (str(clientes[p["cliente_id"]]["id_punto_sgi"]), fecha) in visitas_sgi),
            "ids": [p["cliente_id"] for p in sorted(ps, key=lambda x: x["orden_visita"])],
        }
        c["puntaje"] = (PESOS["compran_mes"] * compran / n
                        + PESOS["clientes_dia"] * min(len(clientes_dia) / n, 1)
                        + PESOS["compacta"] * (1 - min(total_km / n, 1))
                        + PESOS["venta_dia"] * min(venta_dia / 2e6, 1))
        candidatos.append(c)

    candidatos.sort(key=lambda c: -c["puntaje"])
    print(f"Dias de ruta revisados: {len(por_dia)} | descartados: {dict(descartes)} | candidatos: {len(candidatos)}\n")
    print(f"{'ruta':<10}{'fecha':<11}{'par':>4}{'km':>6}{'min':>5}{'tramoMed':>9}{'tramoMax':>9}{'radio':>6}"
          f"{'compran mes':>12}{'venta mes paradas':>18}{'cli día':>8}{'venta día':>12}{'rango':>6}{'SGI':>5}{'pts':>6}")
    for c in candidatos[:args.top]:
        print(f"{c['ruta']:<10}{c['fecha']:<11}{c['paradas']:>4}{c['km']:>6.1f}{c['min']:>5.0f}{c['tramo_med_m']:>8.0f}m"
              f"{c['tramo_max_km']:>8.1f}k{c['radio_km']:>6.1f}{c['compran_mes']:>8}/{c['paradas']:<3}"
              f"{c['venta_mes_paradas']:>18,.0f}{c['clientes_dia']:>8}{c['venta_dia']:>12,.0f}"
              f"{c['con_rango']:>6.0%}{c['visitadas_sgi']:>5}{c['puntaje']:>6.2f}")
    if not candidatos:
        return

    # Detalle del primero: lo mismo que muestra el panel del dia, sin nombres.
    mejor = candidatos[0]
    ruta, fecha, mes = mejor["ruta"], mejor["fecha"], mejor["fecha"][:7]
    zonas = {z["zona_id"]: z["nombre"] for z in sb.table("zonas").select("zona_id,nombre").execute().data}
    detalle = sb.table("v_ruta_puntos_historial").select("orden_visita,cliente_id") \
        .eq("codigo_ruta", ruta).eq("fecha", fecha).order("orden_visita").execute().data
    distancia = {t["cliente_destino_id"]: t["distancia_metros"] for t in
                 sb.table("v_ruta_tramos").select("cliente_destino_id,distancia_metros")
                 .eq("codigo_ruta", ruta).eq("fecha_ejecucion", fecha).execute().data}
    historia = defaultdict(dict)
    for v in sb.table("v_ventas_cliente_mes").select("cliente_id,mes,valor_total") \
            .in_("cliente_id", mejor["ids"]).execute().data:
        historia[v["cliente_id"]][v["mes"][:7]] = v["valor_total"] or 0
    print(f"\nDetalle de {ruta} el {fecha}:")
    print(f"{'orden':>5}{'cliente_id':>11}{'compra mes':>12}{'última antes':>14}{'semáforo':>10}{'desde anterior':>15}  rango / zona")
    for p in detalle:
        cid = p["cliente_id"]
        compra = historia[cid].get(mes) or 0
        antes = sorted(m for m, v in historia[cid].items() if m < mes and v)
        ultima = antes[-1] if antes else None
        tramo = distancia.get(cid)
        print(f"{p['orden_visita']:>5}{cid:>11}{compra:>12,.0f}{ultima or '—':>14}"
              f"{semaforo(meses_sin_comprar(compra, ultima, mes)):>10}"
              f"{(f'{tramo:,.0f} m' if tramo else '—'):>15}  {clientes[cid]['rango']} / {zonas.get(clientes[cid]['zona_id'], '—')}")


if __name__ == "__main__":
    main()
