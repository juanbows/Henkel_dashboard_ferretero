#!/usr/bin/env python3
"""Geocodifica los clientes que no tienen coordenada, con la Geocoding API de
Google, y ESCRIBE UN SQL -- no toca la base.

Por que asi: es el mismo patron que el resto del ETL del repo (el script
produce un .sql en cargas_incrementales/, ese SQL se revisa y recien despues
se aplica). Ademas deja auditable de donde salio cada coordenada.

Uso:
    # 1) probar con pocos, sin gastar casi nada
    python3 supabase/etl/geocodificar_clientes.py --limite 5

    # 2) corrida real
    python3 supabase/etl/geocodificar_clientes.py

    # solo los que se visitan (tienen rutero) -- son los que faltan en el mapa
    python3 supabase/etl/geocodificar_clientes.py --solo-con-rutero

Requiere GOOGLE_MAPS_API_KEY en app/api/.env (ese archivo esta gitignoreado;
la llave NUNCA va al repo).

Costo: Geocoding cobra USD 5 por cada 1.000 requests, y Google da USD 200 de
credito gratis al mes -- las ~201 direcciones pendientes son ~USD 1, cubierto
de sobra. Igual se cachea cada respuesta en respuestas_geocoding.json para que
reintentar no vuelva a cobrar.
"""

import argparse
import json
import os
import re
import sys
import time
import urllib.parse
import urllib.request

RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
ENV = os.path.join(RAIZ, "app", "api", ".env")
CACHE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "respuestas_geocoding.json")
BD = "postgresql://postgres:postgres@127.0.0.1:54322/postgres"

# Nomenclatura colombiana abreviada -> texto que Google entiende. Sin esto,
# "KR 33 # 49 B SUR - 02" no resuelve: Google no sabe que KR es Carrera.
VIAS = [
    (r"^AK\b", "Avenida Carrera"),
    (r"^AC\b", "Avenida Calle"),
    (r"^(KR|CR|CRA|KRA)\b", "Carrera"),
    (r"^(CL|CLL|CLE)\b", "Calle"),
    (r"^(DG|DIAG)\b", "Diagonal"),
    (r"^(TV|TRANV|TRV)\b", "Transversal"),
    (r"^(AV|AU)\b", "Avenida"),
    (r"^(VE|VDA|VRA)\b", "Vereda"),
]
# Detalle de interior: le estorba al geocodificador (apunta a la fachada, no
# al local), asi que se recorta antes de consultar.
INTERIOR = r"\s+(PI|LC|LOCAL|IN|INT|APTO|APT|BG|BODEGA|OF|OFC|TO|TORRE)\b.*$"

# Caja de Bogota + Cundinamarca + Boyaca. Cualquier resultado fuera de aca es
# un error del geocodificador (pasa cuando solo entiende la ciudad o se va a
# otro pais) y se descarta en vez de guardarse.
CAJA = {"lat_min": 3.7, "lat_max": 6.4, "lon_min": -75.2, "lon_max": -72.6}

# ROOFTOP/RANGE_INTERPOLATED = direccion real. GEOMETRIC_CENTER = centro de la
# via: sirve en veredas y kilometros (ahi no hay numero de puerta), pero es una
# trampa en ciudad -- "AV ROJAS PINILLA # 78-65" y "# 63-24" resolvieron los dos
# al centro de la Av. 70, el mismo punto para dos tiendas a 1,5 km. Por eso se
# rechaza si la direccion SI traia numero de puerta: significa que Google no la
# encontro y devolvio el promedio de la via. APPROXIMATE se rechaza siempre.
CALIDAD_OK = {"ROOFTOP", "RANGE_INTERPOLATED", "GEOMETRIC_CENTER"}
TIENE_NUMERO_PUERTA = re.compile(r"#\s*\d|No\.\s*\d")
# Un resultado a nivel ciudad/region (sin calle) es el centroide del municipio:
# como punto de venta es mentira, aunque venga con calidad aceptable.
TIPOS_DEMASIADO_GRUESOS = {"locality", "administrative_area_level_1", "administrative_area_level_2",
                           "political", "country", "postal_code"}


def leer_llave():
    if not os.path.exists(ENV):
        sys.exit(f"No existe {ENV}. Crealo y pone ahi GOOGLE_MAPS_API_KEY=...")
    for linea in open(ENV, encoding="utf-8"):
        if linea.strip().startswith("GOOGLE_MAPS_API_KEY="):
            return linea.split("=", 1)[1].strip().strip('"').strip("'")
    sys.exit(
        "Falta GOOGLE_MAPS_API_KEY en app/api/.env.\n"
        "Agregala con:  echo 'GOOGLE_MAPS_API_KEY=tu_llave' >> app/api/.env"
    )


# Sin decirle la ciudad, Google ubica una "Calle 53 Sur" en cualquier parte:
# hay que mandarle el municipio real, y la zona es lo unico que lo sabe. Se
# clasifican TODAS a mano en vez de inferir por prefijo -- con el prefijo se
# colaba "Fusa, Arbelaez" (Fusagasuga, a 60 km) como si fuera Bogota, y
# resolvia contento a una direccion de Kennedy: un ROOFTOP perfecto en la
# ciudad equivocada, que ningun filtro de calidad detecta.
ZONAS_BOGOTA = {
    "BARRIOS UNIDOS, 7 DE AGOSTO", "BOSA BRAZIL", "BOSA CENTRO Y ROMA",
    "CARVAJAL, AMERICAS", "CERAMIQUEROS SANTA LUCIA", "CHICO, TEUSAQUILLO, CHAPINERO",
    "CIUDAD BOLIVAR, NUEVO MUZU", "ENGATIVA OCCIDENTE", "ENGATIVA ORIENTE",
    "FONTIBON", "KENNEDY, VILLA ALSACIA, VILLA NELLY",
    "MOLINOS, CIUDAD BERNA Y 20 DE JULIO", "PUENTE ARANDA",
    "RAFAEL URIBE, SANTA LUCIA, CLARET Y TUNAL", "SUBA OCCIDENTE, BILBAO, LISBOA",
    "SUBA, AURES, LAS FLORES.", "USME, SANTA LIBRADA, RESTREPO",
    "USAQUEN, CEDRITOS, TOBERIN",
    # Ceramiqueros Villa Nelly y CERAMIQUEROS ENGATIVA son sub-zonas de
    # localidades de Bogota ya presentes arriba (Villa Nelly -> Kennedy,
    # Engativa -> Engativa), solo que agrupadas por el canal ceramiquero en
    # vez de por localidad -- no son un municipio nuevo (2026-09-16).
    "Ceramiqueros Villa Nelly", "CERAMIQUEROS ENGATIVA",
    # MAYORISTA no es un lugar sino un canal, pero sus 16 direcciones son
    # Calles 8-15 con Carreras 16-27: el sector ferretero mayorista de
    # Ricaurte/Los Martires, Bogota.
    "MAYORISTA",
}
ZONAS_MUNICIPIO = {
    "Boyaca - Duitama, Paipa": "Duitama, Boyaca",
    "Boyaca - Sogamoso": "Sogamoso, Boyaca",
    # Mismo criterio que "Fusa, Arbelaez" -> Fusagasuga: zona combina dos
    # municipios, se manda al principal/mas grande de los dos (2026-09-16).
    "Boyaca - Tunja, Garagoa.": "Tunja, Boyaca",
    "Boyaca - Chiquinquira": "Chiquinquira, Boyaca",
    "Cundinamarca - Cota, Cajica, Chia": "Cota, Cundinamarca",
    "Cundinamarca - Faca, Anolaima, Rosal": "Facatativa, Cundinamarca",
    "Cundinamarca - Mosquera, Madrid, Funza": "Mosquera, Cundinamarca",
    "Cundinamarca - Ubate, Zipaquira, Chia": "Villa de San Diego de Ubate, Cundinamarca",
    "Fusa, Arbelaez": "Fusagasuga, Cundinamarca",
    "SOACHA": "Soacha, Cundinamarca",
}
# Zonas que no alcanzan para saber la ciudad. Se geocodifican SOLO si la
# direccion misma nombra el municipio (ej. "KM 5 VIA RICUATE - MELGAR");
# si no, se dejan sin resolver para revisar a mano en vez de inventar un
# punto: "CUNDINAMARCA" + "KR 7 # 11-03" resolveria feliz al centro de
# Bogota, y "PATIO BONITO Y SIBATE" mezcla una localidad de Bogota con un
# municipio distinto.
ZONAS_AMBIGUAS = {"CUNDINAMARCA": "Cundinamarca", "PATIO BONITO Y SIBATE": "Cundinamarca"}
MUNICIPIOS_EN_DIRECCION = (
    "RICAURTE", "MELGAR", "GIRARDOT", "SIBATE", "ANAPOIMA", "TOCAIMA", "AGUA DE DIOS",
    "LA MESA", "ANOLAIMA", "VILLETA", "SASAIMA", "CAQUEZA", "CHOACHI", "UBAQUE",
)


# Correcciones puntuales confirmadas por el usuario, cuando ni la zona ni la
# direccion alcanzan. Van aca y no "adivinadas" en el codigo: cada una es un
# dato que alguien verifico, no una inferencia.
CIUDAD_POR_CLIENTE = {
    2142: "Sabaneta, Fusagasuga, Cundinamarca",
}


def ciudad_de_zona(zona: str | None, direccion: str = "") -> str | None:
    """Municipio a mandarle a Google, o None si no hay forma de saberlo."""
    z = (zona or "").strip()
    if z in ZONAS_BOGOTA:
        return "Bogota"
    if z in ZONAS_MUNICIPIO:
        return ZONAS_MUNICIPIO[z]
    if z in ZONAS_AMBIGUAS:
        texto = (direccion or "").upper()
        if any(m in texto for m in MUNICIPIOS_EN_DIRECCION):
            return ZONAS_AMBIGUAS[z]  # la direccion trae el municipio, alcanza
        return None
    return None


def direccion_para_google(direccion: str, zona: str | None, cliente_id: int | None = None) -> str | None:
    """Consulta lista para Google, o None si no se sabe en que ciudad esta."""
    ciudad = CIUDAD_POR_CLIENTE.get(cliente_id) or ciudad_de_zona(zona, direccion)
    if ciudad is None:
        return None
    d = " ".join((direccion or "").split()).upper()
    d = re.sub(INTERIOR, "", d)
    for patron, reemplazo in VIAS:
        nueva = re.sub(patron, reemplazo, d)
        if nueva != d:
            d = nueva
            break
    d = d.replace("#", "No.")
    return f"{d}, {ciudad}, Colombia"


def pendientes(solo_con_rutero: bool):
    import subprocess

    filtro = (
        "and exists (select 1 from rutas_puntos rp where rp.cliente_id = c.cliente_id)"
        if solo_con_rutero
        else ""
    )
    sql = f"""
        select c.cliente_id, c.razon_social, c.direccion, z.nombre
        from clientes c left join zonas z on z.zona_id = c.zona_id
        where c.estado = 'ACTIVO' and c.coordenadas is null
          and c.direccion is not null and c.direccion <> '' {filtro}
        order by c.cliente_id
    """
    salida = subprocess.run(
        ["psql", BD, "-t", "-A", "-F", "\x1f", "-c", sql],
        capture_output=True, text=True, env={**os.environ, "PGPASSWORD": "postgres"},
    )
    if salida.returncode != 0:
        sys.exit(f"psql fallo: {salida.stderr}")
    filas = []
    for linea in salida.stdout.strip().splitlines():
        if not linea.strip():
            continue
        partes = linea.split("\x1f")
        filas.append({
            "cliente_id": int(partes[0]), "nombre": partes[1],
            "direccion": partes[2], "zona": partes[3] or None,
        })
    return filas


def geocodificar(consulta: str, llave: str, cache: dict) -> dict | None:
    if consulta in cache:
        return cache[consulta]
    url = "https://maps.googleapis.com/maps/api/geocode/json?" + urllib.parse.urlencode({
        "address": consulta,
        "components": "country:CO",
        "language": "es",
        "key": llave,
    })
    for intento in range(3):
        try:
            with urllib.request.urlopen(url, timeout=30) as r:
                datos = json.load(r)
            break
        except Exception as e:
            if intento == 2:
                print(f"    error de red: {e}")
                return None
            time.sleep(2 * (intento + 1))
    estado = datos.get("status")
    if estado in ("REQUEST_DENIED", "OVER_QUERY_LIMIT", "INVALID_REQUEST"):
        # No seguir quemando requests si la llave esta mal o se acabo la cuota.
        sys.exit(f"\nGoogle respondio {estado}: {datos.get('error_message', '')}\n")
    cache[consulta] = datos
    return datos


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--limite", type=int, default=0, help="geocodificar solo N (prueba)")
    ap.add_argument("--solo-con-rutero", action="store_true",
                    help="solo los que alguna ruta visita (los que faltan en el mapa)")
    args = ap.parse_args()

    llave = leer_llave()
    cache = json.load(open(CACHE, encoding="utf-8")) if os.path.exists(CACHE) else {}
    filas = pendientes(args.solo_con_rutero)
    if args.limite:
        filas = filas[: args.limite]
    print(f"  {len(filas)} clientes a geocodificar\n")

    resueltos, rechazados = [], []
    for i, f in enumerate(filas, 1):
        consulta = direccion_para_google(f["direccion"], f["zona"], f["cliente_id"])
        if consulta is None:
            rechazados.append({**f, "consulta": None, "motivo": "ZONA_SIN_CIUDAD"})
            print(f"  {i}/{len(filas)}  SIN CIUDAD (revisar a mano)  {f['cliente_id']}  "
                  f"{f['direccion'][:34]}  [zona: {f['zona']}]")
            continue
        datos = geocodificar(consulta, llave, cache)
        if not datos or datos.get("status") != "OK" or not datos.get("results"):
            rechazados.append({**f, "consulta": consulta, "motivo": datos.get("status") if datos else "SIN_RESPUESTA"})
            print(f"  {i}/{len(filas)}  SIN RESULTADO  {f['cliente_id']}  {consulta}")
            continue
        r = datos["results"][0]
        loc = r["geometry"]["location"]
        calidad = r["geometry"].get("location_type", "")
        fuera = not (CAJA["lat_min"] <= loc["lat"] <= CAJA["lat_max"]
                     and CAJA["lon_min"] <= loc["lng"] <= CAJA["lon_max"])
        tipos = set(r.get("types", []))
        solo_ciudad = bool(tipos) and tipos.issubset(TIPOS_DEMASIADO_GRUESOS)
        centro_de_via = calidad == "GEOMETRIC_CENTER" and bool(TIENE_NUMERO_PUERTA.search(consulta))
        if calidad not in CALIDAD_OK or fuera or solo_ciudad or centro_de_via:
            motivo = ("FUERA_DE_CAJA" if fuera else "SOLO_CIUDAD" if solo_ciudad
                      else "CENTRO_DE_VIA" if centro_de_via else f"CALIDAD_{calidad}")
            rechazados.append({**f, "consulta": consulta, "motivo": motivo,
                               "lat": loc["lat"], "lon": loc["lng"]})
            print(f"  {i}/{len(filas)}  RECHAZADO ({motivo})  {f['cliente_id']}  {consulta}")
            continue
        resueltos.append({**f, "consulta": consulta, "lat": loc["lat"], "lon": loc["lng"],
                          "calidad": calidad, "formateada": r.get("formatted_address", "")})
        print(f"  {i}/{len(filas)}  ok {calidad:<20} {f['cliente_id']}  {r.get('formatted_address','')[:52]}")
        json.dump(cache, open(CACHE, "w", encoding="utf-8"), ensure_ascii=False)
        time.sleep(0.06)

    json.dump(cache, open(CACHE, "w", encoding="utf-8"), ensure_ascii=False)

    if resueltos:
        destino = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                               "cargas_incrementales", "geocodificacion_google.sql")
        with open(destino, "w", encoding="utf-8") as s:
            s.write(
                "-- Coordenadas de la Geocoding API de Google para los clientes que no\n"
                "-- tenian ninguna (generado por supabase/etl/geocodificar_clientes.py).\n"
                "--\n"
                "-- Solo entran resultados ROOFTOP / RANGE_INTERPOLATED / GEOMETRIC_CENTER\n"
                "-- y dentro de la caja Bogota-Cundinamarca-Boyaca: un APPROXIMATE suele ser\n"
                "-- el centroide del municipio, que como punto de venta es una mentira.\n"
                "--\n"
                "-- Idempotente: el 'and coordenadas is null' evita pisar una coordenada\n"
                "-- que ya exista (del maestro de PDV o de una correccion manual).\n"
                f"-- {len(resueltos)} clientes resueltos, {len(rechazados)} sin resolver.\n\n"
            )
            for r in resueltos:
                s.write(
                    f"-- {r['cliente_id']} {r['nombre'][:44]} | {r['direccion'][:40]} -> "
                    f"{r['formateada'][:50]} ({r['calidad']})\n"
                    f"update clientes set coordenadas = st_setsrid(st_makepoint({r['lon']}, {r['lat']}), 4326) "
                    f"where cliente_id = {r['cliente_id']} and coordenadas is null;\n"
                )
        print(f"\n  SQL escrito: {destino}")

    if rechazados:
        destino_r = os.path.join(os.path.dirname(os.path.abspath(__file__)), "geocoding_sin_resolver.json")
        json.dump(rechazados, open(destino_r, "w", encoding="utf-8"), ensure_ascii=False, indent=2)
        print(f"  Sin resolver ({len(rechazados)}): {destino_r}")

    print(f"\n  RESUMEN: {len(resueltos)} resueltos / {len(rechazados)} sin resolver")


if __name__ == "__main__":
    main()
