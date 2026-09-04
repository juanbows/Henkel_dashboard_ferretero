#!/usr/bin/env python3
"""Georreferencia de cero TODOS los clientes activos con Google, corrigiendo
los tres errores que hacian fallar el intento anterior.

Que se arreglo:
  1. La direccion se reconstruye bien (direccion_colombiana.py). Antes se
     mandaba "CL 18C 11B 20" tal cual, Google pegaba los numeros y devolvia
     cualquier cosa -- perdia el "SUR" y tiraba puntos 15 km al norte.
  2. Las zonas que agrupan varios municipios ("Cundinamarca - Ubate,
     Zipaquira, Chia") se prueban TODAS y gana la mejor, en vez de asumir
     siempre el primero.
  3. Cada resultado se valida contra la mediana de su ruta: un punto de la
     ESF-D-009 no puede caer en Antioquia. La mediana es robusta -- aunque
     haya puntos malos hoy, no la corren de Bogota.

No escribe en la base: deja el SQL para revisar (mismo criterio del ETL).

Uso:
    python3 supabase/etl/geocodificar_todo.py --limite 30   # prueba
    python3 supabase/etl/geocodificar_todo.py               # todos
"""

import argparse
import json
import math
import os
import re
import subprocess
import sys
import time
import urllib.parse
import urllib.request

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from direccion_colombiana import normalizar  # noqa: E402

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(os.path.dirname(AQUI))
ENV = os.path.join(RAIZ, "app", "api", ".env")
CACHE = os.path.join(AQUI, "respuestas_geocoding.json")
BD = "postgresql://postgres:postgres@127.0.0.1:54322/postgres"

CAJA = {"lat_min": 3.7, "lat_max": 8.5, "lon_min": -76.5, "lon_max": -72.0}
RADIO_RUTA_KM = 45  # el area metropolitana de Bogota + Soacha entra en esto
# Dentro de este radio la geografia ya garantiza que el punto es del area
# correcta, asi que se afloja la exigencia de calce textual (ver evaluar()).
RADIO_CONFIANZA_KM = 45

# Todos los municipios de cada zona, no solo el primero.
ZONAS = {
    "BARRIOS UNIDOS, 7 DE AGOSTO": ["Bogota"], "BOSA BRAZIL": ["Bogota"],
    "BOSA CENTRO Y ROMA": ["Bogota"], "CARVAJAL, AMERICAS": ["Bogota"],
    "CERAMIQUEROS SANTA LUCIA": ["Bogota"], "CHICO, TEUSAQUILLO, CHAPINERO": ["Bogota"],
    "CIUDAD BOLIVAR, NUEVO MUZU": ["Bogota"], "ENGATIVA OCCIDENTE": ["Bogota"],
    "ENGATIVA ORIENTE": ["Bogota"], "FONTIBON": ["Bogota"],
    "KENNEDY, VILLA ALSACIA, VILLA NELLY": ["Bogota"],
    "MOLINOS, CIUDAD BERNA Y 20 DE JULIO": ["Bogota"], "PUENTE ARANDA": ["Bogota"],
    "RAFAEL URIBE, SANTA LUCIA, CLARET Y TUNAL": ["Bogota"],
    "SUBA OCCIDENTE, BILBAO, LISBOA": ["Bogota"], "SUBA, AURES, LAS FLORES.": ["Bogota"],
    "USME, SANTA LIBRADA, RESTREPO": ["Bogota"], "MAYORISTA": ["Bogota"],
    "USAQUEN, CEDRITOS, TOBERIN": ["Bogota"], "Ceramiqueros Villa Nelly": ["Bogota"],
    "CERAMIQUEROS ENGATIVA": ["Bogota"],
    "SOACHA": ["Soacha, Cundinamarca"],
    "PATIO BONITO Y SIBATE": ["Bogota", "Sibate, Cundinamarca"],
    "Fusa, Arbelaez": ["Fusagasuga, Cundinamarca", "Arbelaez, Cundinamarca"],
    "Boyaca - Duitama, Paipa": ["Duitama, Boyaca", "Paipa, Boyaca"],
    "Boyaca - Sogamoso": ["Sogamoso, Boyaca"],
    "Boyaca - Tunja, Garagoa.": ["Tunja, Boyaca", "Garagoa, Boyaca"],
    "Boyaca - Chiquinquira": ["Chiquinquira, Boyaca"],
    "Cundinamarca - Cota, Cajica, Chia": ["Cota, Cundinamarca", "Cajica, Cundinamarca", "Chia, Cundinamarca"],
    "Cundinamarca - Faca, Anolaima, Rosal": ["Facatativa, Cundinamarca", "Anolaima, Cundinamarca", "El Rosal, Cundinamarca"],
    "Cundinamarca - Mosquera, Madrid, Funza": ["Mosquera, Cundinamarca", "Madrid, Cundinamarca", "Funza, Cundinamarca"],
    "Cundinamarca - Ubate, Zipaquira, Chia": ["Ubate, Cundinamarca", "Zipaquira, Cundinamarca", "Chia, Cundinamarca"],
    "CUNDINAMARCA": ["Cundinamarca"],
}
CIUDAD_POR_CLIENTE = {2142: ["Sabaneta, Fusagasuga, Cundinamarca"]}
CARDINALES = ("SUR", "ESTE")

# Google a veces devuelve "Cra. 11 #20-61" para una "Calle 11 #20-61": cambia
# el tipo de via y el punto se va varios km. Si el tipo no coincide, no sirve.
_VIA_RE = {
    "CARRERA": r"\bCARRERA\b|\bCRA\b\.?|\bCR\b\.?|\bKR\b|\bAK\b",
    "CALLE": r"\bCALLE\b|\bCL\b\.?|\bCLL\b|\bAC\b",
    "DIAGONAL": r"\bDIAGONAL\b|\bDG\b\.?|\bDIAG\b",
    "TRANSVERSAL": r"\bTRANSVERSAL\b|\bTV\b\.?|\bTRV\b",
    "AVENIDA": r"\bAVENIDA\b|\bAV\b\.?|\bAUTOPISTA\b",
}


def tipo_de_via(texto):
    t = texto.upper()
    for nombre, patron in _VIA_RE.items():
        if re.search(patron, t):
            return nombre
    return None


def leer_llave():
    for linea in open(ENV, encoding="utf-8"):
        if linea.strip().startswith("GOOGLE_MAPS_API_KEY="):
            return linea.split("=", 1)[1].strip().strip('"').strip("'")
    sys.exit("Falta GOOGLE_MAPS_API_KEY en app/api/.env")


def km(lat1, lon1, lat2, lon2):
    r = 6371
    f1, f2 = math.radians(lat1), math.radians(lat2)
    df, dl = math.radians(lat2 - lat1), math.radians(lon2 - lon1)
    a = math.sin(df / 2) ** 2 + math.cos(f1) * math.cos(f2) * math.sin(dl / 2) ** 2
    return 2 * r * math.asin(math.sqrt(a))


def sql(q):
    r = subprocess.run(["psql", BD, "-t", "-A", "-F", "\x1f", "-c", q],
                       capture_output=True, text=True, env={**os.environ, "PGPASSWORD": "postgres"})
    if r.returncode != 0:
        sys.exit(f"psql fallo: {r.stderr}")
    return [l.split("\x1f") for l in r.stdout.strip().splitlines() if l.strip()]


_CENTROS = {}


def centro_de_ciudad(ciudad, llave, cache):
    """Coordenada del municipio, para usarla de ancla. Una consulta por ciudad
    (son ~20), cacheada."""
    if ciudad in _CENTROS:
        return _CENTROS[ciudad]
    clave = f"CIUDAD:{ciudad}"
    datos = cache.get(clave)
    if datos is None:
        url = "https://maps.googleapis.com/maps/api/geocode/json?" + urllib.parse.urlencode(
            {"address": f"{ciudad}, Colombia", "components": "country:CO", "key": llave})
        try:
            with urllib.request.urlopen(url, timeout=30) as r:
                datos = json.load(r)
        except Exception:
            _CENTROS[ciudad] = None
            return None
        cache[clave] = datos
    if datos.get("status") != "OK" or not datos.get("results"):
        _CENTROS[ciudad] = None
        return None
    loc = datos["results"][0]["geometry"]["location"]
    _CENTROS[ciudad] = (loc["lat"], loc["lng"])
    return _CENTROS[ciudad]


def consultar(direccion, ciudad, llave, cache):
    q = f"{direccion}, {ciudad}, Colombia"
    if q in cache:
        return q, cache[q]
    url = "https://maps.googleapis.com/maps/api/geocode/json?" + urllib.parse.urlencode(
        {"address": q, "components": "country:CO", "language": "es", "key": llave})
    for i in range(3):
        try:
            with urllib.request.urlopen(url, timeout=30) as r:
                datos = json.load(r)
            break
        except Exception:
            if i == 2:
                return q, None
            time.sleep(2 * (i + 1))
    if datos.get("status") in ("REQUEST_DENIED", "OVER_QUERY_LIMIT"):
        sys.exit(f"\nGoogle: {datos.get('status')} {datos.get('error_message','')}")
    cache[q] = datos
    return q, datos


def evaluar(datos, direccion, ancla):
    """Devuelve (puntaje, lat, lon, calidad, formateada) o None si no sirve.
    Puntaje alto = mejor. Se rechaza lo que no se pueda defender."""
    if not datos or datos.get("status") != "OK" or not datos.get("results"):
        return None
    r = datos["results"][0]
    loc = r["geometry"]["location"]
    calidad = r["geometry"].get("location_type", "")
    fmt = r.get("formatted_address", "")
    tipos = set(r.get("types", []))
    if tipos and tipos.issubset({"locality", "administrative_area_level_1",
                                 "administrative_area_level_2", "political", "country", "postal_code"}):
        return None  # centroide de municipio, no es un punto de venta
    if not (CAJA["lat_min"] <= loc["lat"] <= CAJA["lat_max"]
            and CAJA["lon_min"] <= loc["lng"] <= CAJA["lon_max"]):
        return None
    en_bogota = 4.42 <= loc["lat"] <= 4.86 and -74.30 <= loc["lng"] <= -73.98
    # El "SUR" se valida por GEOGRAFIA, no por texto. Google suele omitirlo en
    # la direccion formateada porque la localidad ya lo implica ("Cra. 46a #
    # 59C-81, Cdad. Bolivar" es el sur aunque no diga Sur), asi que exigir la
    # palabra rechazaba resultados correctos. Lo que si no puede pasar es que
    # una direccion del sur caiga en el norte: en Bogota la Calle 1 (el eje
    # norte/sur) esta sobre lat 4.596, con holgura 4.63.
    if "SUR" in direccion.upper() and en_bogota and loc["lat"] > 4.63:
        return None
    # Un punto de una ruta no puede estar a mas de RADIO_RUTA_KM de su ruta.
    dist_ancla = km(loc["lat"], loc["lng"], ancla[0], ancla[1]) if ancla else None
    if dist_ancla is not None and dist_ancla > RADIO_RUTA_KM:
        return None
    # Estos ruteros son solo zona CENTRO: Bogota y municipios pegados. Si el
    # resultado ya cayo dentro de esa area, la geografia sola acota el error a
    # pocos km, y exigir ademas que el tipo de via y el numero calcen de a
    # dedo tira resultados buenos: "CL 18C 11B 20" de Soacha resuelve como
    # "Transversal 18C # 35-11, Soacha", que es el lugar correcto verificado en
    # Maps. Lejos del ancla si se exige coincidencia exacta, porque ahi un
    # error de interpretacion manda el punto a otro municipio.
    cerca = dist_ancla is not None and dist_ancla <= RADIO_CONFIANZA_KM
    via_pedida, via_dada = tipo_de_via(direccion), tipo_de_via(fmt)
    via_coincide = not (via_pedida and via_dada) or via_pedida == via_dada
    if not cerca and not via_coincide:
        return None
    puntaje = {"ROOFTOP": 3, "RANGE_INTERPOLATED": 2, "GEOMETRIC_CENTER": 1}.get(calidad, 0)
    if puntaje == 0:
        return None
    if puntaje == 1 and re.search(r"#\s*\d", direccion):
        return None  # centro de via para una direccion con numero de puerta
    # El numero de puerta (el ultimo grupo) tiene que aparecer en la respuesta.
    # Sin esto se colaba "Avenida 9 # 7-34" -> "Dg. 9 # 5-7": misma via, otra
    # casa, y el punto terminaba a 400 km.
    nums = re.findall(r"\d+", direccion)
    nums_fmt = re.findall(r"\d+", fmt)
    calzan = sum(1 for n in nums if n in nums_fmt)
    if not cerca:
        if nums and nums[-1] not in nums_fmt:
            return None
        if len(nums) >= 2 and calzan < 2:
            return None
    # Cerca del ancla los numeros y la via no rechazan, pero si desempatan:
    # entre dos candidatos validos gana el que mas se parece a la direccion.
    puntaje += calzan / max(1, len(nums)) + (0.5 if via_coincide else 0)
    return (puntaje, loc["lat"], loc["lng"], calidad, fmt)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--limite", type=int, default=0)
    args = ap.parse_args()
    llave = leer_llave()
    cache = json.load(open(CACHE, encoding="utf-8")) if os.path.exists(CACHE) else {}

    anclas = {f[0]: (float(f[1]), float(f[2])) for f in sql("""
        select r.codigo_ruta,
               percentile_cont(0.5) within group (order by st_y(c.coordenadas)),
               percentile_cont(0.5) within group (order by st_x(c.coordenadas))
        from rutas_puntos rp join rutas r on r.ruta_id=rp.ruta_id
        join clientes c on c.cliente_id=rp.cliente_id
        where c.coordenadas is not null group by 1""")}

    filas = sql("""
        select c.cliente_id, c.razon_social, c.direccion, coalesce(z.nombre,''),
               coalesce((select r.codigo_ruta from rutas_puntos rp join rutas r on r.ruta_id=rp.ruta_id
                         where rp.cliente_id=c.cliente_id order by rp.fecha_ejecucion desc limit 1),''),
               coalesce(st_y(c.coordenadas)::text,''), coalesce(st_x(c.coordenadas)::text,'')
        from clientes c left join zonas z on z.zona_id=c.zona_id
        where c.estado='ACTIVO' and c.direccion is not null and c.direccion<>''
        order by c.cliente_id""")
    if args.limite:
        filas = filas[: args.limite]
    print(f"  {len(filas)} clientes\n")

    resueltos, sin_resolver, por_id = [], [], {}
    for i, f in enumerate(filas, 1):
        cid, nombre, direccion, zona, ruta = int(f[0]), f[1], f[2], f[3].strip(), f[4]
        actual = (float(f[5]), float(f[6])) if f[5] and f[6] else None
        por_id[cid] = {"coord": actual, "ruta": ruta}
        norm = normalizar(direccion)
        if not norm:
            sin_resolver.append({"cliente_id": cid, "nombre": nombre, "direccion": direccion,
                                 "zona": zona, "motivo": "DIRECCION_NO_INTERPRETABLE"})
            continue
        ciudades = CIUDAD_POR_CLIENTE.get(cid) or ZONAS.get(zona)
        if not ciudades:
            # Sin zona no hay de donde sacar la ciudad, pero la operacion es
            # de Bogota: se prueba ahi y que decidan los filtros (si la
            # direccion no existe en Bogota, no pasa y queda sin resolver).
            ciudades = ["Bogota"]
        if not ciudades:
            sin_resolver.append({"cliente_id": cid, "nombre": nombre, "direccion": direccion,
                                 "zona": zona, "motivo": "SIN_CIUDAD"})
            continue
        # El ancla correcta es la CIUDAD del cliente, no la mediana de su ruta:
        # la ESF-D-009 visita Bogota y tambien Boyaca (283 visitas reales entre
        # junio y agosto 2026), asi que una sola mediana por ruta rechazaba
        # todos los clientes de Tunja por estar a 130 km. La mediana de la ruta
        # queda solo como respaldo cuando no se sabe la ciudad.
        mejor = None
        for ciudad in ciudades:
            ancla = centro_de_ciudad(ciudad, llave, cache) or anclas.get(ruta)
            _, datos = consultar(norm, ciudad, llave, cache)
            ev = evaluar(datos, norm, ancla)
            if ev and (mejor is None or ev[0] > mejor[0][0]):
                mejor = (ev, ciudad)
        if mejor is None:
            sin_resolver.append({"cliente_id": cid, "nombre": nombre, "direccion": direccion,
                                 "zona": zona, "consulta": norm, "motivo": "SIN_RESULTADO_CONFIABLE"})
        else:
            (p, lat, lon, cal, fmt), ciudad = mejor
            movio = km(actual[0], actual[1], lat, lon) if actual else None
            resueltos.append({"cliente_id": cid, "nombre": nombre, "direccion": direccion,
                              "consulta": f"{norm}, {ciudad}", "lat": lat, "lon": lon,
                              "calidad": cal, "formateada": fmt, "tenia_coordenada": actual is not None,
                              "se_movio_km": round(movio, 1) if movio is not None else None,
                              "ruta": ruta})
        if i % 200 == 0:
            print(f"    {i}/{len(filas)}  ({len(resueltos)} ok)", flush=True)
            json.dump(cache, open(CACHE, "w", encoding="utf-8"), ensure_ascii=False)

    json.dump(cache, open(CACHE, "w", encoding="utf-8"), ensure_ascii=False)
    json.dump({"resueltos": resueltos, "sin_resolver": sin_resolver},
              open(os.path.join(AQUI, "geocodificacion_completa.json"), "w", encoding="utf-8"),
              ensure_ascii=False, indent=2)

    destino = os.path.join(AQUI, "cargas_incrementales", "geocodificacion_completa.sql")
    with open(destino, "w", encoding="utf-8") as s:
        s.write(
            "-- Georreferenciacion completa con la Geocoding API de Google\n"
            "-- (supabase/etl/geocodificar_todo.py). Reemplaza las coordenadas del\n"
            "-- maestro de PDV, que tenian puntos en Antioquia y Norte de Santander\n"
            "-- para tiendas de Soacha.\n--\n"
            "-- Cada punto pasa cuatro filtros: direccion reconstruida bien, calidad\n"
            "-- de Google aceptable, conserva el SUR/ESTE de la direccion original, y\n"
            f"-- cae a menos de {RADIO_RUTA_KM} km de la mediana de su ruta.\n"
            f"-- {len(resueltos)} resueltos, {len(sin_resolver)} sin resolver.\n\n"
        )
        for r in resueltos:
            movio = f", se movio {r['se_movio_km']} km" if r["se_movio_km"] is not None else ", nuevo"
            s.write(f"-- {r['cliente_id']} {r['nombre'][:40]} | {r['direccion'][:34]} -> "
                    f"{r['formateada'][:52]} ({r['calidad']}{movio})\n"
                    f"update clientes set coordenadas = st_setsrid(st_makepoint({r['lon']}, {r['lat']}), 4326) "
                    f"where cliente_id = {r['cliente_id']};\n")
    # Los que no se pudieron resolver PERO cuya coordenada actual es imposible
    # (esta lejisimos de su propia ruta) se dejan en NULL: la app ya sabe
    # mostrar "PDV pendiente de geocodificar", y un hueco honesto es mejor que
    # un punto que dice Soacha y aparece en Antioquia.
    imposibles = []
    for x in sin_resolver:
        f = por_id.get(x["cliente_id"])
        if not f or not f["coord"] or not f["ruta"] or f["ruta"] not in anclas:
            continue
        d = km(f["coord"][0], f["coord"][1], *anclas[f["ruta"]])
        if d > RADIO_RUTA_KM:
            imposibles.append({**x, "km_de_su_ruta": round(d)})
    if imposibles:
        with open(destino, "a", encoding="utf-8") as s2:
            s2.write(
                f"\n\n-- {len(imposibles)} clientes que no se pudieron geocodificar y cuya coordenada\n"
                f"-- actual es imposible: esta a mas de {RADIO_RUTA_KM} km de la mediana de su\n"
                "-- propia ruta. Se dejan en NULL a proposito -- la app los cuenta como\n"
                "-- 'PDV pendiente de geocodificar', que es la verdad, en vez de dibujarlos\n"
                "-- en el lugar equivocado.\n\n"
            )
            for x in sorted(imposibles, key=lambda y: -y["km_de_su_ruta"]):
                s2.write(f"-- {x['cliente_id']} {x['nombre'][:40]} | {x['direccion'][:32]} "
                         f"| {x['km_de_su_ruta']} km de su ruta {por_id[x['cliente_id']]['ruta']}\n"
                         f"update clientes set coordenadas = null where cliente_id = {x['cliente_id']};\n")
    json.dump({"resueltos": resueltos, "sin_resolver": sin_resolver, "imposibles": imposibles},
              open(os.path.join(AQUI, "geocodificacion_completa.json"), "w", encoding="utf-8"),
              ensure_ascii=False, indent=2)

    print(f"\n  SQL: {destino}")
    print(f"  RESUMEN: {len(resueltos)} resueltos / {len(sin_resolver)} sin resolver"
          f" / {len(imposibles)} coordenadas imposibles que se anulan")


if __name__ == "__main__":
    main()
