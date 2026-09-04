#!/usr/bin/env python3
"""Contrasta la coordenada guardada de CADA cliente contra lo que dice Google
para su direccion, y reporta las que no coinciden.

Por que: las ~2.680 coordenadas que ya estaban salieron del maestro de PDV
(Excel) y nunca se verificaron contra la direccion. Si una esta mal, el punto
aparece en el mapa igual -- bien puesto y en el lugar equivocado, que es peor
que no tenerlo, porque nadie lo cuestiona.

No corrige nada solo: escribe un reporte y un SQL con las correcciones
propuestas, para revisar antes de aplicar (mismo criterio que el resto del ETL).

Uso:
    python3 supabase/etl/validar_coordenadas.py --limite 20   # prueba
    python3 supabase/etl/validar_coordenadas.py               # todos

Costo: 1 request por cliente. ~2.850 clientes = ~USD 14, dentro de los USD 200
de credito mensual de Google. Comparte cache con geocodificar_clientes.py, asi
que lo ya consultado no se vuelve a cobrar.
"""

import argparse
import json
import math
import os
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from geocodificar_clientes import (  # noqa: E402
    CACHE, CAJA, BD, CALIDAD_OK, TIENE_NUMERO_PUERTA, TIPOS_DEMASIADO_GRUESOS,
    direccion_para_google, geocodificar, leer_llave,
)

# 408 clientes con coordenada no tienen zona, asi que no hay de donde sacar la
# ciudad para preguntarle a Google. Para VALIDAR (no para geocodificar de cero)
# si se puede usar la coordenada guardada como pista de ciudad: 318 de esos 408
# caen dentro de Bogota.
#
# Limitacion, dicha de frente: si un pin esta en la ciudad equivocada, esto lo
# valida contra la ciudad equivocada y puede darlo por bueno. Lo que si detecta
# -- y es el error comun del maestro de PDV -- es el pin lejos de su direccion
# DENTRO de la misma ciudad, o la direccion que no existe ahi (queda sin
# resultado y se reporta, no se da por buena).
CAJA_BOGOTA = {"lat_min": 4.45, "lat_max": 4.84, "lon_min": -74.25, "lon_max": -74.00}


def ciudad_por_coordenada(lat, lon, llave, cache):
    if (CAJA_BOGOTA["lat_min"] <= lat <= CAJA_BOGOTA["lat_max"]
            and CAJA_BOGOTA["lon_min"] <= lon <= CAJA_BOGOTA["lon_max"]):
        return "Bogota"
    clave = f"REV:{lat:.5f},{lon:.5f}"
    if clave in cache:
        datos = cache[clave]
    else:
        import urllib.parse, urllib.request
        url = "https://maps.googleapis.com/maps/api/geocode/json?" + urllib.parse.urlencode(
            {"latlng": f"{lat},{lon}", "result_type": "locality", "language": "es", "key": llave})
        try:
            with urllib.request.urlopen(url, timeout=30) as r:
                datos = json.load(r)
        except Exception:
            return None
        cache[clave] = datos
    if datos.get("status") != "OK" or not datos.get("results"):
        return None
    partes = [c["long_name"] for c in datos["results"][0]["address_components"]
              if "locality" in c["types"] or "administrative_area_level_1" in c["types"]]
    return ", ".join(partes[:2]) if partes else None

# Umbrales de distancia entre la coordenada guardada y la que da Google.
# 250 m: en Bogota eso es ~2 cuadras, dentro del error normal entre el numero
# de puerta exacto y el centro de la manzana.
# 2 km: ya no hay excusa de precision, es otro barrio.
OK_M = 250
REVISAR_M = 2000


def metros(lat1, lon1, lat2, lon2):
    r = 6371000
    f1, f2 = math.radians(lat1), math.radians(lat2)
    df, dl = math.radians(lat2 - lat1), math.radians(lon2 - lon1)
    a = math.sin(df / 2) ** 2 + math.cos(f1) * math.cos(f2) * math.sin(dl / 2) ** 2
    return 2 * r * math.asin(math.sqrt(a))


def clientes_con_coordenada():
    sql = """
        select c.cliente_id, c.razon_social, c.direccion, z.nombre,
               st_y(c.coordenadas), st_x(c.coordenadas),
               exists (select 1 from rutas_puntos rp where rp.cliente_id = c.cliente_id)
        from clientes c left join zonas z on z.zona_id = c.zona_id
        where c.estado = 'ACTIVO' and c.coordenadas is not null
          and c.direccion is not null and c.direccion <> ''
        order by c.cliente_id
    """
    r = subprocess.run(["psql", BD, "-t", "-A", "-F", "\x1f", "-c", sql],
                       capture_output=True, text=True, env={**os.environ, "PGPASSWORD": "postgres"})
    if r.returncode != 0:
        sys.exit(f"psql fallo: {r.stderr}")
    filas = []
    for linea in r.stdout.strip().splitlines():
        if not linea.strip():
            continue
        p = linea.split("\x1f")
        filas.append({"cliente_id": int(p[0]), "nombre": p[1], "direccion": p[2],
                      "zona": p[3] or None, "lat": float(p[4]), "lon": float(p[5]),
                      "en_ruta": p[6] == "t"})
    return filas


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--limite", type=int, default=0)
    args = ap.parse_args()

    llave = leer_llave()
    cache = json.load(open(CACHE, encoding="utf-8")) if os.path.exists(CACHE) else {}
    filas = clientes_con_coordenada()
    if args.limite:
        filas = filas[: args.limite]
    print(f"  validando {len(filas)} coordenadas ya guardadas\n")

    ok, revisar, mal, sin_comparar = [], [], [], []
    for i, f in enumerate(filas, 1):
        consulta = direccion_para_google(f["direccion"], f["zona"], f["cliente_id"])
        if consulta is None:
            ciudad = ciudad_por_coordenada(f["lat"], f["lon"], llave, cache)
            if ciudad is None:
                sin_comparar.append({**f, "motivo": "SIN_CIUDAD_NI_PISTA"})
                continue
            import re as _re
            d_ = " ".join(f["direccion"].split()).upper()
            from geocodificar_clientes import INTERIOR, VIAS
            d_ = _re.sub(INTERIOR, "", d_)
            for pat, rep in VIAS:
                nueva = _re.sub(pat, rep, d_)
                if nueva != d_:
                    d_ = nueva
                    break
            consulta = f"{d_.replace('#', 'No.')}, {ciudad}, Colombia"
        datos = geocodificar(consulta, llave, cache)
        if not datos or datos.get("status") != "OK" or not datos.get("results"):
            sin_comparar.append({**f, "motivo": (datos or {}).get("status", "SIN_RESPUESTA")})
            continue
        r = datos["results"][0]
        loc, calidad = r["geometry"]["location"], r["geometry"].get("location_type", "")
        tipos = set(r.get("types", []))
        # Si el resultado de Google no es confiable, no sirve como juez: se
        # deja sin comparar en vez de acusar a la coordenada guardada.
        if (calidad not in CALIDAD_OK
                or (bool(tipos) and tipos.issubset(TIPOS_DEMASIADO_GRUESOS))
                or (calidad == "GEOMETRIC_CENTER" and TIENE_NUMERO_PUERTA.search(consulta))
                or not (CAJA["lat_min"] <= loc["lat"] <= CAJA["lat_max"]
                        and CAJA["lon_min"] <= loc["lng"] <= CAJA["lon_max"])):
            sin_comparar.append({**f, "motivo": f"GOOGLE_NO_CONFIABLE_{calidad}"})
            continue
        d = metros(f["lat"], f["lon"], loc["lat"], loc["lng"])
        reg = {**f, "consulta": consulta, "lat_google": loc["lat"], "lon_google": loc["lng"],
               "calidad": calidad, "formateada": r.get("formatted_address", ""), "distancia_m": round(d)}
        (ok if d <= OK_M else revisar if d <= REVISAR_M else mal).append(reg)
        if i % 200 == 0:
            print(f"    {i}/{len(filas)}", flush=True)
            json.dump(cache, open(CACHE, "w", encoding="utf-8"), ensure_ascii=False)

    json.dump(cache, open(CACHE, "w", encoding="utf-8"), ensure_ascii=False)
    aqui = os.path.dirname(os.path.abspath(__file__))
    json.dump({"coinciden": ok, "revisar": revisar, "mal_ubicadas": mal, "sin_comparar": sin_comparar},
              open(os.path.join(aqui, "validacion_coordenadas.json"), "w", encoding="utf-8"),
              ensure_ascii=False, indent=2)

    if mal:
        destino = os.path.join(aqui, "cargas_incrementales", "correccion_coordenadas_google.sql")
        with open(destino, "w", encoding="utf-8") as s:
            s.write(
                "-- Coordenadas que NO corresponden a la direccion del cliente: la guardada\n"
                f"-- y la que da Google difieren en mas de {REVISAR_M} m (generado por\n"
                "-- supabase/etl/validar_coordenadas.py). Solo entran casos donde el\n"
                "-- resultado de Google es confiable (direccion exacta, dentro de la caja),\n"
                "-- para no reemplazar una coordenada buena por una peor.\n"
                "--\n"
                "-- REVISAR UNA POR UNA ANTES DE APLICAR: una diferencia grande puede ser\n"
                "-- una coordenada mala guardada, pero tambien una direccion mal escrita en\n"
                "-- el maestro. Aca se asume lo primero.\n"
                f"-- {len(mal)} casos.\n\n"
            )
            for m in sorted(mal, key=lambda x: -x["distancia_m"]):
                s.write(
                    f"-- {m['cliente_id']} {m['nombre'][:40]} | {m['direccion'][:38]}\n"
                    f"--   guardada: {m['lat']},{m['lon']}  ->  google: {m['lat_google']},{m['lon_google']}"
                    f"  ({m['distancia_m']} m, {m['calidad']}, {'EN RUTA' if m['en_ruta'] else 'sin ruta'})\n"
                    f"--   google dice: {m['formateada'][:70]}\n"
                    f"update clientes set coordenadas = st_setsrid(st_makepoint({m['lon_google']}, {m['lat_google']}), 4326) "
                    f"where cliente_id = {m['cliente_id']};\n\n"
                )
        print(f"\n  SQL de correccion propuesto: {destino}")

    tot = len(ok) + len(revisar) + len(mal)
    print(f"\n  RESUMEN sobre {tot} comparables:")
    print(f"    coinciden (<{OK_M} m):        {len(ok)}")
    print(f"    revisar ({OK_M}-{REVISAR_M} m):      {len(revisar)}")
    print(f"    mal ubicadas (>{REVISAR_M} m):  {len(mal)}   <- {sum(1 for m in mal if m['en_ruta'])} en ruta")
    print(f"    sin comparar:              {len(sin_comparar)}")


if __name__ == "__main__":
    main()
