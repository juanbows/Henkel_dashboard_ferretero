#!/usr/bin/env python3
"""Usa el rutero para validar y corregir coordenadas de tiendas. Escribe SQL
para revisar; no toca la base.

La idea: un rutero se arma para recorrerlo en el dia, asi que cada tienda tiene
que quedar cerca de las que se visitan antes y despues ese mismo dia. Medido
sobre las 31.000 visitas con coordenada: la mitad queda a menos de 300 m de su
vecina de visita mas cercana, el 90 % a menos de 2,3 km y el 95 % a menos de
4,5 km. De ahi salen los dos umbrales:

  * ENCAJA: a 2,5 km o menos de alguna de las 2 tiendas anteriores o
    siguientes con coordenada, en al menos la mitad de sus dias.
  * SEPARADA: a mas de 5 km de esas vecinas y de la mediana del dia (y a mas
    de 4 veces la dispersion del dia), en la mitad o mas de sus dias. Es la
    senal de una coordenada mal puesta.

Para cada tienda pendiente (sin coordenada) o separada se prueban los
municipios de su zona/barrio/direccion y ademas el municipio donde caen sus
vecinas de visita (geocodificacion inversa). Cada resultado de Google pasa los
filtros de direccion de geocodificar_pendientes_regionales.py (via, cruce,
letra, numero, Sur, calidad, municipio) y ademas tiene que ENCAJAR en el
rutero. Si dos municipios encajan en lugares distintos, queda para revisar a
mano.

Uso:
    python3 supabase/etl/rectificar_por_rutero.py \\
        --visitas /ruta/fuera/visitas.json --clientes /ruta/fuera/clientes.json \\
        --revision /ruta/fuera/revision.json

  visitas.json  = [[codigo_ruta, fecha, orden_visita, cliente_id, lat, lon, duplicado], ...]
  clientes.json = [{cliente_id, zona_id, direccion, barrio, zona, regional, codigo_ruta, tiene_coordenada}, ...]
  (las consultas estan en la cabecera de los SQL que genera; clientes.json
  tiene direcciones: guardarlo FUERA del repo)
"""

import argparse
import collections
import json
import os
import statistics
import sys
import urllib.parse
import urllib.request

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
from direccion_colombiana import normalizar  # noqa: E402
from geocodificar_pendientes_regionales import clave, evaluar, municipios_candidatos, separar_via_pegada  # noqa: E402
from geocodificar_todo import CACHE, centro_de_ciudad, consultar, km, leer_llave  # noqa: E402

ENCAJE_KM = 2.5
SEPARADA_KM = 5.0
MIN_OTRAS = 4        # tiendas con coordenada en el dia, aparte de ella, para que el dia cuente
AMBIGUO_KM = 1.5
MISMO_PUNTO_KM = 0.3
APILADO_M = 15

RELLENOS = os.path.join(AQUI, "cargas_incrementales", "20261104_rectificacion_por_rutero_rellenos.sql")
CORRECCIONES = os.path.join(AQUI, "cargas_incrementales", "20261104_rectificacion_por_rutero_correcciones.sql")


def contextos(visitas):
    """cliente_id -> dias evaluables: vecinas de visita, mediana y dispersion del dia."""
    dias = collections.defaultdict(list)
    for ruta, fecha, orden, cid, lat, lon, _dup in visitas:
        dias[(ruta, fecha)].append((orden, cid, (float(lat), float(lon)) if lat is not None else None))
    por_cliente = collections.defaultdict(list)
    for (ruta, fecha), xs in dias.items():
        xs.sort(key=lambda x: x[0])
        for i, (_o, c, _p) in enumerate(xs):
            otros = [(j, q) for j, (_, cc, q) in enumerate(xs) if q and cc != c]
            if len(otros) < MIN_OTRAS:
                continue
            vecinas = [q for j, q in otros if j < i][-2:] + [q for j, q in otros if j > i][:2]
            med = (statistics.median(q[0] for _, q in otros), statistics.median(q[1] for _, q in otros))
            disp = statistics.median(km(q[0], q[1], med[0], med[1]) for _, q in otros)
            por_cliente[c].append({"ruta": ruta, "fecha": fecha, "vecinas": vecinas, "med": med, "disp": disp})
    return por_cliente


def a_vecina(p, dia):
    return min(km(p[0], p[1], q[0], q[1]) for q in dia["vecinas"])


def encaje(p, dias):
    return sum(1 for d in dias if a_vecina(p, d) <= ENCAJE_KM) / len(dias)


def separada(p, dias):
    malos = 0
    for d in dias:
        dmed = km(p[0], p[1], d["med"][0], d["med"][1])
        if a_vecina(p, d) > SEPARADA_KM and dmed > SEPARADA_KM and dmed > 4 * d["disp"]:
            malos += 1
    return malos > 0 and malos / len(dias) >= 0.5


def municipio_de_vecinas(dias, llave, cache):
    """'Itagui, Antioquia' para la mediana de todas sus vecinas de visita."""
    pts = [q for d in dias for q in d["vecinas"]]
    lat, lon = statistics.median(q[0] for q in pts), statistics.median(q[1] for q in pts)
    k = f"REV:{lat:.3f},{lon:.3f}"
    datos = cache.get(k)
    if datos is None:
        url = "https://maps.googleapis.com/maps/api/geocode/json?" + urllib.parse.urlencode(
            {"latlng": f"{lat:.6f},{lon:.6f}", "language": "es", "key": llave})
        try:
            with urllib.request.urlopen(url, timeout=30) as r:
                datos = json.load(r)
        except Exception:
            return None
        if datos.get("status") in ("REQUEST_DENIED", "OVER_QUERY_LIMIT"):
            sys.exit(f"Google: {datos.get('status')} {datos.get('error_message', '')}")
        cache[k] = datos
    for r in datos.get("results", []):
        comp = {t: c["long_name"] for c in r.get("address_components", []) for t in c.get("types", [])}
        muni = comp.get("locality") or comp.get("administrative_area_level_2")
        if muni:
            if clave(muni) == "bogota":
                return "Bogota"
            depto = comp.get("administrative_area_level_1", "")
            return f"{muni}, {depto}" if depto and clave(depto) != clave(muni) else muni
    return None


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--visitas", required=True)
    ap.add_argument("--clientes", required=True)
    ap.add_argument("--revision", required=True, help="JSON de revision con direcciones, FUERA del repo")
    args = ap.parse_args()

    visitas = json.load(open(args.visitas, encoding="utf-8"))
    clientes = {c["cliente_id"]: c for c in json.load(open(args.clientes, encoding="utf-8"))}
    actual = {cid: (float(lat), float(lon)) for _r, _f, _o, cid, lat, lon, _d in visitas if lat is not None}
    ctx = contextos(visitas)
    llave = leer_llave()
    cache = json.load(open(CACHE, encoding="utf-8")) if os.path.exists(CACHE) else {}

    objetivos, sin_contexto = [], 0
    for cid, c in clientes.items():
        dias = ctx.get(cid)
        if cid in actual:
            if dias and separada(actual[cid], dias):
                objetivos.append((cid, "SEPARADA"))
        elif dias:
            objetivos.append((cid, "PENDIENTE"))
        else:
            sin_contexto += 1

    rellenos, correcciones, manuales = [], [], []
    for cid, tipo in sorted(objetivos):
        c, dias = clientes[cid], ctx[cid]
        base = {"cliente_id": cid, "tipo": tipo, "regional": c["regional"], "zona": c["zona"],
                "codigo_ruta": c["codigo_ruta"], "direccion": c["direccion"], "dias": len(dias)}
        if tipo == "SEPARADA":
            base["actual"] = actual[cid]
            base["encaje_actual"] = round(encaje(actual[cid], dias), 2)
        norm = normalizar(separar_via_pegada(c["direccion"] or ""))
        if not norm:
            manuales.append({**base, "motivo": "SIN_DIRECCION_UTIL"})
            continue
        candidatos, _ = municipios_candidatos(c["regional"], c["zona"], c["direccion"] or "", c.get("barrio"))
        vecinas = municipio_de_vecinas(dias, llave, cache)
        base["municipio_vecinas"] = vecinas
        vistos, lista = set(), []
        for m in candidatos + ([vecinas] if vecinas else []):
            m = "Bogota" if clave(m) == "bogota" else m
            if clave(m) not in vistos:
                vistos.add(clave(m))
                lista.append(m)

        validos, motivos = [], []
        for m in lista:
            _, datos = consultar(norm, m, llave, cache)
            ev, motivo = evaluar(datos, norm, m, centro_de_ciudad(m, llave, cache), c["direccion"] or "", None)
            if not ev:
                motivos.append(motivo)
                continue
            p = (ev[1], ev[2])
            validos.append({"municipio": m, "lat": p[0], "lon": p[1], "calidad": ev[3], "formateada": ev[4],
                            "puntaje": ev[0], "encaje": round(encaje(p, dias), 2)})
        encajan = [v for v in validos if v["encaje"] >= 0.5]
        if not encajan:
            motivo = "GOOGLE_NO_ENCAJA_EN_RUTERO" if validos else max(set(motivos), key=motivos.count)
            manuales.append({**base, "consulta": norm, "candidatos": lista, "motivo": motivo,
                             "validos": validos})
            continue
        encajan.sort(key=lambda v: (-v["encaje"], -v["puntaje"]))
        mejor = encajan[0]
        if any(km(v["lat"], v["lon"], mejor["lat"], mejor["lon"]) > AMBIGUO_KM for v in encajan[1:]):
            manuales.append({**base, "consulta": norm, "motivo": "AMBIGUO_ENTRE_MUNICIPIOS", "validos": encajan})
            continue
        res = {**base, "consulta": norm, **mejor}
        if tipo == "PENDIENTE":
            rellenos.append(res)
        elif km(mejor["lat"], mejor["lon"], *actual[cid]) < MISMO_PUNTO_KM:
            manuales.append({**base, "consulta": norm, "motivo": "GOOGLE_DA_EL_MISMO_PUNTO"})
        elif mejor["encaje"] <= base["encaje_actual"]:
            manuales.append({**base, "consulta": norm, "motivo": "NO_MEJORA_EL_ENCAJE", "validos": encajan})
        else:
            correcciones.append(res)

    json.dump(cache, open(CACHE, "w", encoding="utf-8"), ensure_ascii=False)

    # Dos tiendas distintas en el mismo punto nuevo: se descartan las dos.
    nuevos = rellenos + correcciones
    apiladas = set()
    for i, a in enumerate(nuevos):
        for b in nuevos[i + 1:]:
            if a["consulta"] != b["consulta"] and km(a["lat"], a["lon"], b["lat"], b["lon"]) * 1000 < APILADO_M:
                apiladas.update({a["cliente_id"], b["cliente_id"]})
    for r in nuevos:
        if r["cliente_id"] in apiladas:
            manuales.append({**{k: r[k] for k in ("cliente_id", "tipo", "regional", "zona", "codigo_ruta",
                                                   "direccion", "dias", "consulta")}, "motivo": "APILADO"})
    rellenos = [r for r in rellenos if r["cliente_id"] not in apiladas]
    correcciones = [r for r in correcciones if r["cliente_id"] not in apiladas]

    json.dump({"rellenos": rellenos, "correcciones": correcciones, "manuales": manuales},
              open(args.revision, "w", encoding="utf-8"), ensure_ascii=False, indent=2)

    n_pend = sum(1 for _, t in objetivos if t == "PENDIENTE")
    n_sep = len(objetivos) - n_pend
    motivos = collections.Counter((m["tipo"], m["motivo"]) for m in manuales)
    resumen = (
        f"-- {n_pend} tiendas sin coordenada con dias evaluables en el rutero y {n_sep} con\n"
        f"-- coordenada SEPARADA de su rutero ({sin_contexto} sin dias evaluables, no entran).\n"
        f"-- Rellenos: {len(rellenos)}. Correcciones: {len(correcciones)}. A revisar a mano: {len(manuales)}.\n"
        "-- Motivos de las que quedan a mano:\n"
        + "".join(f"--   {t:<10} {m:<28} {n}\n" for (t, m), n in sorted(motivos.items(), key=lambda x: (x[0][0], -x[1])))
    )
    comun = (
        "-- Criterio (supabase/etl/rectificar_por_rutero.py): una tienda ENCAJA en su rutero\n"
        f"-- si queda a {ENCAJE_KM} km o menos de alguna de las 2 tiendas anteriores o siguientes\n"
        "-- con coordenada en el orden de visita, en al menos la mitad de sus dias (con 4+\n"
        "-- tiendas geocodificadas ese dia). Esta SEPARADA si queda a mas de 5 km de esas\n"
        "-- vecinas y de la mediana del dia en la mitad o mas de sus dias. El resultado de\n"
        "-- Google pasa ademas los filtros de direccion de geocodificar_pendientes_regionales.py.\n"
        "-- Municipios probados: los de su zona/barrio/direccion y el de sus vecinas de visita.\n--\n"
        + resumen +
        "--\n-- Sin nombres ni direcciones de clientes (Ley 1581): trazabilidad por cliente_id.\n\n"
    )
    with open(RELLENOS, "w", encoding="utf-8") as s:
        s.write("-- 2026-11-04 · Coordenadas para tiendas sin coordenada, validadas contra su rutero.\n"
                "-- Idempotente: 'and coordenadas is null'.\n--\n" + comun)
        for r in sorted(rellenos, key=lambda r: (r["codigo_ruta"], r["cliente_id"])):
            s.write(f"-- {r['cliente_id']}: {r['calidad']}, {r['municipio'].split(',')[0]} ({r['codigo_ruta']}), "
                    f"encaja {r['encaje']:.0%} de {r['dias']} dias\n"
                    f"update clientes set coordenadas = st_setsrid(st_makepoint({r['lon']}, {r['lat']}), 4326) "
                    f"where cliente_id = {r['cliente_id']} and coordenadas is null;\n")
    with open(CORRECCIONES, "w", encoding="utf-8") as s:
        s.write("-- 2026-11-04 · Corrige coordenadas SEPARADAS de su rutero por la de Google que si encaja.\n"
                "-- Cada update solo aplica si la coordenada sigue siendo la de antes (st_dwithin\n"
                "-- 1e-5 grados, ~1 m); la de antes queda en el comentario para poder revertir.\n--\n" + comun)
        for r in sorted(correcciones, key=lambda r: (r["codigo_ruta"], r["cliente_id"])):
            a = r["actual"]
            movio = km(a[0], a[1], r["lat"], r["lon"])
            s.write(f"-- {r['cliente_id']}: antes ({a[0]}, {a[1]}) encajaba {r['encaje_actual']:.0%}; ahora "
                    f"{r['calidad']}, {r['municipio'].split(',')[0]} ({r['codigo_ruta']}), encaja "
                    f"{r['encaje']:.0%} de {r['dias']} dias; se mueve {movio:.1f} km\n"
                    f"update clientes set coordenadas = st_setsrid(st_makepoint({r['lon']}, {r['lat']}), 4326) "
                    f"where cliente_id = {r['cliente_id']} and st_dwithin(coordenadas, "
                    f"st_setsrid(st_makepoint({a[1]}, {a[0]}), 4326), 0.00001);\n")

    print(resumen.replace("-- ", "").replace("--", ""))


if __name__ == "__main__":
    main()
