#!/usr/bin/env python3
"""Geocodifica con Google las tiendas de rutero que siguen sin coordenada, en
todas las regionales (Centro, Antioquia, Costa, Oriente). Escribe un SQL para
revisar; no toca la base.

Por que un script aparte: geocodificar_todo.py se penso solo para CENTRO (caja
Bogota-Boyaca, municipios de Cundinamarca, base local por psql). Aca se
reutiliza su normalizador de direcciones y sus consultas cacheadas, y se le
agrega lo que hace falta fuera de Bogota:

  1. Municipio por zona para cada regional. Si la zona agrupa varios
     municipios se prueban todos; si el campo barrio nombra uno de ellos, se
     usa solo ese.
  2. El resultado tiene que caer en el municipio pedido, segun los
     componentes de la respuesta de Google, no segun el texto formateado. Es el
     filtro que evita el ROOFTOP perfecto en la ciudad equivocada.
  3. Si dos municipios de la misma zona dan un resultado valido en lugares
     distintos, la direccion es ambigua ("CL 50 # 48-05" existe en casi todos
     los pueblos) y se deja sin resolver en vez de elegir uno al azar.
  4. Tipo de via y numero de puerta tienen que coincidir con lo pedido.
  5. Dos tiendas distintas no pueden quedar en el mismo punto: si pasa, se
     descartan las dos (suele ser el centro de una via o de un barrio).

Uso:
    # 1) exportar los pendientes (tiene direcciones: guardarlo FUERA del repo)
    supabase db query --linked -f <consulta_pendientes.sql> > /ruta/fuera/pendientes.json
    # 2) centro y radio de lo ya geocodificado por zona y ruta (sin datos personales)
    supabase db query --linked -f supabase/etl/areas_geocodificadas.sql > /ruta/fuera/areas.json
    # 3) geocodificar
    python3 supabase/etl/geocodificar_pendientes_regionales.py \\
        --entrada /ruta/fuera/pendientes.json --revision /ruta/fuera/revision.json \\
        --areas /ruta/fuera/areas.json

La consulta de pendientes esta en la cabecera del SQL que genera este script.

Requiere GOOGLE_MAPS_API_KEY en app/api/.env. Las respuestas se cachean en
respuestas_geocoding.json (ignorado por git) para no volver a cobrar.
"""

import argparse
import json
import os
import re
import sys
import unicodedata

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
from direccion_colombiana import normalizar  # noqa: E402
from geocodificar_todo import (  # noqa: E402
    CACHE, ZONAS as ZONAS_CENTRO, centro_de_ciudad, consultar, km, leer_llave, tipo_de_via,
)

DESTINO = os.path.join(AQUI, "cargas_incrementales", "20261104_geocodificacion_pendientes_regionales.sql")

# Municipios por zona fuera de CENTRO. Las zonas de Antioquia que son barrios o
# comunas de Medellin (Noroccidental, Moravia, San Benito...) van a Medellin.
ZONAS_REGIONALES = {
    "ANTIOQUIA": {
        "ORIENTE CERCANO": [
            "Rionegro, Antioquia", "Marinilla, Antioquia", "El Carmen de Viboral, Antioquia",
            "La Ceja, Antioquia", "Guarne, Antioquia", "El Santuario, Antioquia",
            "El Retiro, Antioquia", "La Union, Antioquia", "San Vicente, Antioquia",
        ],
        "BELLO, GIRARDOTA, COPACABANA, BARBOSA": [
            "Bello, Antioquia", "Girardota, Antioquia", "Copacabana, Antioquia", "Barbosa, Antioquia",
        ],
        "BELLO": ["Bello, Antioquia"], "BELLO PARQUE": ["Bello, Antioquia"],
        "GIRARDOTA": ["Girardota, Antioquia"],
        "ITAGUI SUR": ["Itagui, Antioquia"], "ITAGUI PRINCIPAL": ["Itagui, Antioquia"],
        "ENVIGADO": ["Envigado, Antioquia"], "SABANETA": ["Sabaneta, Antioquia"],
        "CALDAS": ["Caldas, Antioquia"],
        "MEDELLIN": ["Medellin, Antioquia"], "MEDELLÍN NORTE": ["Medellin, Antioquia"],
        "ZONA NOROCCIDENTAL": ["Medellin, Antioquia"], "ZONA NOROCCIDENTAL II": ["Medellin, Antioquia"],
        "MORAVIA": ["Medellin, Antioquia"], "CENTRO": ["Medellin, Antioquia"],
        "BOLIVAR, SAN BENITO": ["Medellin, Antioquia"], "EXPOCAMACOL": ["Medellin, Antioquia"],
    },
    "COSTA": {
        "CARTAGENA": ["Cartagena, Bolivar"],
        "SANTA MARTA": ["Santa Marta, Magdalena"],
    },
    "ORIENTE": {
        "BUCARAMANGA": ["Bucaramanga, Santander"],
        "PIEDECUESTA": ["Piedecuesta, Santander"],
    },
}
# Radio maximo desde el centro del municipio. Bogota es mas grande.
RADIO_KM = {"Bogota": 25}
RADIO_KM_DEFECTO = 15

CALIDAD_OK = {"ROOFTOP", "RANGE_INTERPOLATED", "GEOMETRIC_CENTER"}
DEMASIADO_GRUESO = {"locality", "administrative_area_level_1", "administrative_area_level_2",
                    "political", "country", "postal_code"}
# Separacion minima entre dos municipios candidatos para declarar ambiguedad,
# y distancia bajo la cual dos tiendas distintas cuentan como apiladas.
AMBIGUO_KM = 1.5
APILADO_M = 15


def plano(texto: str) -> str:
    """Minusculas, sin tildes ni puntos."""
    t = unicodedata.normalize("NFKD", texto or "").encode("ascii", "ignore").decode()
    return " ".join(t.lower().replace(".", " ").split())


def clave(texto: str) -> str:
    """'El Carmen de Viboral, Antioquia' -> 'el carmen de viboral'."""
    return plano((texto or "").split(",")[0])


def separar_via_pegada(direccion: str) -> str:
    """'CLL76A SUR 66-30' -> 'CLL 76A SUR 66-30': el normalizador no reconoce
    la via si viene pegada al numero."""
    d = (direccion or "").strip(" -_.")  # "-CR 42B 110B 13-"
    d = re.sub(r"(\d)\s*NO\.?\s+(\d)", r"\1 # \2", d, flags=re.I)  # "CRA 16NO 12-09"
    return re.sub(r"^(CLL|CL|CALLE|KRA|KR|CRA|CR|DG|TV|AK|AC)(\d)", r"\1 \2", d, flags=re.I)


def municipios_candidatos(regional: str, zona: str | None, direccion: str, barrio: str | None):
    if regional == "CENTRO":
        z = (zona or "").strip()
        if not z:
            # Sin zona: todos son de ESF-D-007, que opera en Bogota (mismo
            # criterio que geocodificar_todo.py). Los filtros deciden.
            candidatos = ["Bogota"]
        elif z == "CUNDINAMARCA":
            candidatos = []  # solo si el barrio o la direccion nombran el municipio
        else:
            candidatos = ZONAS_CENTRO.get(z, [])
    else:
        candidatos = ZONAS_REGIONALES.get(regional, {}).get((zona or "").strip(), [])

    # El barrio a veces es el municipio ("Guarne", "Rionegro", "SOGAMOSO").
    todos = {clave(m): m for zonas in ZONAS_REGIONALES.values() for ms in zonas.values() for m in ms}
    todos.update({clave(m): m for ms in ZONAS_CENTRO.values() for m in ms})
    b = clave(barrio or "")
    for k, m in todos.items():
        if b and (b == k or b == k.removeprefix("el ").removeprefix("la ")):
            return [m], "barrio"
    # Si la direccion termina con el municipio (",MEDELLIN"), manda sobre la zona.
    # Solo al final: "BELLO HORIZONTE" es un barrio, no Bello.
    d = plano(direccion)
    for k, m in todos.items():
        if len(k) > 4 and re.search(rf"(^|[\s,-]){re.escape(k)}\s*$", d):
            return [m], "direccion"
    return candidatos, "zona"


def componentes_municipio(resultado) -> set[str]:
    salida = set()
    for c in resultado.get("address_components", []):
        # admin_area_level_1 hace falta para Bogota (D.C. es departamento): en
        # algunos barrios Google no la pone como locality.
        if {"locality", "administrative_area_level_2", "administrative_area_level_1"} & set(c.get("types", [])):
            salida.add(clave(c.get("long_name", "")))
            salida.add(clave(c.get("short_name", "")))
    return salida


def evaluar(datos, direccion: str, municipio: str, centro, original: str = "", area=None):
    """(puntaje, lat, lon, calidad, formateada) o (None, motivo).

    `original` es la direccion tal como viene (el normalizador a veces pierde
    el SUR) y `area` es (lat, lon, radio_km) de las tiendas ya geocodificadas de
    la misma zona o ruta."""
    if not datos or datos.get("status") != "OK" or not datos.get("results"):
        return None, "SIN_RESULTADO"
    r = datos["results"][0]
    loc = r["geometry"]["location"]
    calidad = r["geometry"].get("location_type", "")
    fmt = r.get("formatted_address", "")
    tipos = set(r.get("types", []))
    if tipos and tipos <= DEMASIADO_GRUESO:
        return None, "CENTROIDE_DE_MUNICIPIO"
    if calidad not in CALIDAD_OK:
        return None, "APROXIMADO"
    rural = bool(re.match(r"VEREDA\b", direccion.upper())) or bool(re.search(r"\bKM\b", direccion.upper()))
    # Centro de via solo sirve en veredas y kilometros: en ciudad es el
    # promedio de una calle entera.
    if calidad == "GEOMETRIC_CENTER" and not rural:
        return None, "CENTRO_DE_VIA"
    # Una vereda tiene que volver como vereda, no como un negocio con ese nombre.
    if direccion.upper().startswith("VEREDA") and "vereda" not in fmt.lower():
        return None, "VEREDA_COMO_NEGOCIO"
    # startswith: Google a veces alarga el nombre ("Cartagena de Indias").
    pedido = clave(municipio)
    if not any(m == pedido or m.startswith(pedido + " ") for m in componentes_municipio(r)):
        return None, "OTRO_MUNICIPIO"
    ciudad = municipio.split(",")[0]
    if centro and km(loc["lat"], loc["lng"], centro[0], centro[1]) > RADIO_KM.get(ciudad, RADIO_KM_DEFECTO):
        return None, "LEJOS_DEL_MUNICIPIO"
    if area and km(loc["lat"], loc["lng"], area[0], area[1]) > area[2]:
        return None, "FUERA_DE_SU_ZONA"
    pide_sur = "SUR" in (direccion + " " + original).upper()
    if ciudad == "Bogota" and "SUR" in fmt.upper() and not pide_sur:
        return None, "SUR_NO_PEDIDO"
    # En el centro de Bogota la Calle 1 (eje norte/sur) esta sobre lat 4.596. La
    # cuadricula esta girada: en Kennedy y Bosa occidental la "Calle 40 Sur" queda
    # sobre 4.64. Por eso la latitud sola no alcanza y solo se rechaza si ademas
    # Google no puso "Sur" en la respuesta.
    if (ciudad == "Bogota" and pide_sur and loc["lat"] > 4.63
            and "SUR" not in fmt.upper()):
        return None, "SUR_EN_EL_NORTE"
    via_pedida, via_dada = tipo_de_via(direccion), tipo_de_via(fmt)
    if via_pedida and via_dada and via_pedida != via_dada:
        return None, "OTRA_VIA"
    nums = re.findall(r"\d+", direccion)
    nums_fmt = re.findall(r"\d+", fmt)
    calzan = sum(1 for n in nums if n in nums_fmt)
    # Google a veces pega cruce y puerta: "Cra. 49 #7055" para "Carrera 49 # 70-55".
    pegado = len(nums) >= 3 and "".join(nums[-2:]) in nums_fmt and nums[0] in nums_fmt
    if not pegado:
        if nums and nums[-1].lstrip("0") not in {n.lstrip("0") for n in nums_fmt}:
            return None, "OTRO_NUMERO"
        if len(nums) >= 2 and calzan < 2:
            return None, "OTRO_NUMERO"
    else:
        calzan = len(nums)
    # El cruce va en la misma posicion: "Calle 74 # 70-11" no es "Cl. 74 # 48A-70".
    if not pegado and len(nums) >= 3 and len(nums_fmt) >= 3 and nums_fmt[1].lstrip("0") != nums[1].lstrip("0"):
        return None, "OTRO_CRUCE"
    # Y con la misma letra: "26C" no es "26E".
    compacto = re.sub(r"[\s.]", "", fmt.upper())
    for token in re.findall(r"\b(\d+[A-Z]{1,2})\b", direccion.upper().replace(" BIS", "")):
        if not re.search(r"(SUR|ESTE)$", token) and token not in compacto:
            return None, "OTRA_LETRA"
    puntaje = {"ROOFTOP": 3, "RANGE_INTERPOLATED": 2, "GEOMETRIC_CENTER": 1}[calidad]
    return (puntaje + calzan / max(1, len(nums)), loc["lat"], loc["lng"], calidad, fmt), None


def area_de(f, areas):
    """(lat, lon, radio_km) donde deberia caer la tienda: su zona si tiene
    suficientes tiendas geocodificadas, si no su ruta. El radio es el p95 de
    las existentes mas 1 km de holgura (minimo 3 km)."""
    for fuente, llave in (("zonas", str(f.get("zona_id"))), ("rutas", f.get("codigo_ruta"))):
        a = (areas.get(fuente) or {}).get(llave)
        if a and a["n"] >= 8:
            return a["lat"], a["lon"], max(3.0, a["r95"] + 1.0)
    return None


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--entrada", required=True, help="JSON de pendientes (salida de db query)")
    ap.add_argument("--revision", required=True, help="JSON de revision con direcciones, FUERA del repo")
    ap.add_argument("--areas", required=True,
                    help="JSON con centro y radio p95 de las tiendas ya geocodificadas por zona_id y por ruta")
    args = ap.parse_args()
    texto_areas = open(args.areas, encoding="utf-8").read()
    areas = json.loads(texto_areas[texto_areas.index("{"): texto_areas.rindex("}") + 1])
    areas = areas["rows"][0] if "rows" in areas else areas

    texto = open(args.entrada, encoding="utf-8").read()
    try:
        datos = json.loads(texto)
    except json.JSONDecodeError:  # salida cruda del CLI, con lineas antes del JSON
        datos = json.loads(texto[texto.index("{"): texto.rindex("}") + 1])
    filas = datos["rows"] if isinstance(datos, dict) else datos
    llave = leer_llave()
    cache = json.load(open(CACHE, encoding="utf-8")) if os.path.exists(CACHE) else {}

    resueltos, sin_resolver = [], []
    for f in filas:
        base = {"cliente_id": f["cliente_id"], "regional": f["regional"], "zona": f["zona"],
                "codigo_ruta": f["codigo_ruta"], "direccion": f["direccion"]}
        norm = normalizar(separar_via_pegada(f["direccion"] or ""))
        if not norm:
            motivo = "SIN_DIRECCION" if not (f["direccion"] or "").strip() else "DIRECCION_NO_INTERPRETABLE"
            sin_resolver.append({**base, "motivo": motivo})
            continue
        candidatos, fuente = municipios_candidatos(f["regional"], f["zona"], f["direccion"] or "", f.get("barrio"))
        if not candidatos:
            sin_resolver.append({**base, "consulta": norm, "motivo": "SIN_MUNICIPIO"})
            continue
        validos, motivos = [], []
        for municipio in candidatos:
            centro = centro_de_ciudad(municipio, llave, cache)
            _, datos = consultar(norm, municipio, llave, cache)
            # El area de la zona solo aplica si la zona es de un solo municipio y
            # de ahi salio: "BELLO, GIRARDOTA..." tiene casi todo en Bello, y un
            # barrio "SOGAMOSO" en zona CUNDINAMARCA no tiene por que caer cerca.
            area = area_de(f, areas) if fuente == "zona" and len(candidatos) == 1 else None
            ev, motivo = evaluar(datos, norm, municipio, centro, f["direccion"] or "", area)
            if ev:
                validos.append((ev, municipio))
            else:
                motivos.append(motivo)
        if not validos:
            # El motivo mas informativo: el de un candidato unico, o el mas comun.
            sin_resolver.append({**base, "consulta": norm, "candidatos": candidatos,
                                 "motivo": max(set(motivos), key=motivos.count)})
            continue
        validos.sort(key=lambda v: -v[0][0])
        separados = [v for v in validos[1:] if km(v[0][1], v[0][2], validos[0][0][1], validos[0][0][2]) > AMBIGUO_KM]
        if separados:
            sin_resolver.append({**base, "consulta": norm, "motivo": "AMBIGUO_ENTRE_MUNICIPIOS",
                                 "municipios": [v[1] for v in validos]})
            continue
        (puntaje, lat, lon, calidad, fmt), municipio = validos[0]
        resueltos.append({**base, "consulta": norm, "municipio": municipio, "fuente_municipio": fuente,
                          "lat": lat, "lon": lon, "calidad": calidad, "formateada": fmt})

    json.dump(cache, open(CACHE, "w", encoding="utf-8"), ensure_ascii=False)

    # Apilados: tiendas distintas en el mismo punto se descartan todas.
    apiladas = set()
    for i, a in enumerate(resueltos):
        for b in resueltos[i + 1:]:
            if km(a["lat"], a["lon"], b["lat"], b["lon"]) * 1000 < APILADO_M and a["consulta"] != b["consulta"]:
                apiladas.update({a["cliente_id"], b["cliente_id"]})
    for r in [r for r in resueltos if r["cliente_id"] in apiladas]:
        sin_resolver.append({k: r[k] for k in ("cliente_id", "regional", "zona", "codigo_ruta", "direccion", "consulta")}
                            | {"motivo": "APILADO"})
    resueltos = [r for r in resueltos if r["cliente_id"] not in apiladas]

    json.dump({"resueltos": resueltos, "sin_resolver": sin_resolver},
              open(args.revision, "w", encoding="utf-8"), ensure_ascii=False, indent=2)

    por_regional = {}
    for r in resueltos:
        por_regional.setdefault(r["regional"], [0, 0])[0] += 1
    for r in sin_resolver:
        por_regional.setdefault(r["regional"], [0, 0])[1] += 1
    motivos = {}
    for r in sin_resolver:
        motivos[r["motivo"]] = motivos.get(r["motivo"], 0) + 1

    with open(DESTINO, "w", encoding="utf-8") as s:
        s.write(
            "-- 2026-11-04 · Coordenadas de Google para tiendas de rutero sin coordenada\n"
            "-- (supabase/etl/geocodificar_pendientes_regionales.py), todas las regionales.\n--\n"
            "-- Filtros: municipio de la zona (o del barrio si lo nombra), resultado de Google\n"
            "-- dentro de ese municipio, calidad ROOFTOP/RANGE_INTERPOLATED (GEOMETRIC_CENTER\n"
            "-- solo en veredas y kilometros), misma via, mismo cruce, misma letra y mismo\n"
            "-- numero de puerta, Sur solo si se pidio, dentro del area de las tiendas ya\n"
            "-- geocodificadas de su zona (p95 + 1 km), sin ambiguedad entre municipios y\n"
            "-- sin dos tiendas en el mismo punto.\n--\n"
            f"-- {len(filas)} pendientes: {len(resueltos)} resueltos, {len(sin_resolver)} sin resolver.\n"
            "-- Por regional (resueltos / sin resolver):\n"
        )
        for reg, (ok, no) in sorted(por_regional.items()):
            s.write(f"--   {reg:<10} {ok:>4} / {no}\n")
        s.write("-- Motivos sin resolver:\n")
        for m, n in sorted(motivos.items(), key=lambda x: -x[1]):
            s.write(f"--   {m:<28} {n}\n")
        s.write(
            "--\n-- Sin nombres ni direcciones de clientes (Ley 1581): trazabilidad por cliente_id.\n"
            "-- Idempotente: 'and coordenadas is null' no pisa coordenadas existentes.\n--\n"
            "-- Pendientes = clientes ACTIVO sin coordenada con al menos una visita de rutero:\n"
            "--   select distinct on (c.cliente_id) c.cliente_id, c.zona_id, c.direccion, c.barrio,\n"
            "--          z.nombre zona, g.nombre regional, r.codigo_ruta\n"
            "--   from clientes c join rutas_puntos p using (cliente_id) join rutas r using (ruta_id)\n"
            "--   left join regionales g on g.regional_id = r.regional_id\n"
            "--   left join zonas z on z.zona_id = c.zona_id\n"
            "--   where c.coordenadas is null and c.estado = 'ACTIVO'\n"
            "--   order by c.cliente_id, p.fecha_ejecucion desc;\n\n"
        )
        for r in sorted(resueltos, key=lambda r: (r["regional"], r["cliente_id"])):
            s.write(f"-- {r['cliente_id']}: {r['calidad']}, {r['municipio'].split(',')[0]} ({r['codigo_ruta']})\n"
                    f"update clientes set coordenadas = st_setsrid(st_makepoint({r['lon']}, {r['lat']}), 4326) "
                    f"where cliente_id = {r['cliente_id']} and coordenadas is null;\n")

    print(f"{len(resueltos)} resueltos, {len(sin_resolver)} sin resolver")
    for reg, (ok, no) in sorted(por_regional.items()):
        print(f"  {reg:<10} {ok:>4} / {no}")
    for m, n in sorted(motivos.items(), key=lambda x: -x[1]):
        print(f"  {m:<28} {n}")


if __name__ == "__main__":
    main()
