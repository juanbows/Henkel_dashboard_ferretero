#!/usr/bin/env python3
"""Segunda pasada para las tiendas de rutero sin coordenada (2026-11-10).

La primera (rectificar_por_rutero.py, 2026-11-04) solo aceptaba la direccion
exacta que devuelve Google. Esta suma otros candidatos y a TODOS les exige lo
mismo: encajar en el rutero, es decir, quedar a 2,5 km o menos de alguna de sus
vecinas de visita en al menos la mitad de sus dias evaluables.

  DIRECCION   La geocodificacion de siempre, con los filtros de
              geocodificar_pendientes_regionales.evaluar (via, cruce, letra,
              numero, Sur, calidad, municipio).
  DIRECCION_ZONA  La misma direccion, pero pidiendole a Google que prefiera la
              zona donde estan sus vecinas de visita (parametro bounds). Rescata
              las que la zona del maestro mandaba a otro municipio. Pasa los
              mismos filtros que DIRECCION, con el municipio que da Google.
  MISMA_CUADRA  Google acerto la via, su numero y el cruce, y solo cambio el
              numero de puerta. El punto queda en la misma cuadra.
  CRUCE       La esquina de la via con su cruce ("Carrera 10 & Calle 21"). En la
              nomenclatura colombiana eso es justo lo que dice "Carrera 10 #
              21-03": la puerta esta sobre la Carrera 10, a pocos metros de la
              Calle 21. Tambien sirve para direcciones escritas como cruce
              ("CR 15 CL 7").
  ARCHIVO     Coordenada que trae un archivo local (rutero de noviembre de Costa).

Orden de preferencia: DIRECCION > DIRECCION_ZONA > MISMA_CUADRA > CRUCE > ARCHIVO. Si dos
candidatos que encajan quedan a mas de 1,5 km entre si, la tienda queda para
revisar a mano. Tambien queda a mano si cae a menos de 15 m de otra tienda de
otra cuadra (apilada); dos tiendas de la misma cuadra si pueden quedar pegadas.

Google Places (buscar el negocio por su nombre) sigue sin habilitar en la llave.

Uso:
    python3 supabase/etl/geocodificar_por_cruce_y_rutero.py \\
        --pendientes /fuera/pendientes.json --visitas /fuera/visitas.json \\
        --locales /fuera/cand_locales.json --existentes /fuera/clientes.json \\
        --rutas /fuera/cat.json --sql salida.sql --revision /fuera/revision.json

  pendientes.json  [{id, dir, barrio, zona, reg, codigo_ruta}, ...]  (tiene direcciones: FUERA del repo)
  visitas.json     [[codigo_ruta, fecha, orden, cliente_id, lat, lon, duplicado], ...]
  cand_locales.json {cliente_id: [[fuente, lat, lon], ...]}
  clientes.json    [{id, dir, lat, lon}, ...] todas las tiendas, para el control de apilamiento
"""

import argparse
import collections
import json
import os
import re
import statistics
import sys
import time
import urllib.parse
import urllib.request

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
from direccion_colombiana import normalizar  # noqa: E402
from geocodificar_pendientes_regionales import (  # noqa: E402
    RADIO_KM, RADIO_KM_DEFECTO, clave, componentes_municipio, evaluar, municipios_candidatos, separar_via_pegada)
from geocodificar_todo import CACHE, centro_de_ciudad, consultar, km, leer_llave  # noqa: E402
from rectificar_por_rutero import contextos, encaje, municipio_de_vecinas  # noqa: E402

ENCAJA = 0.5
AMBIGUO_KM = 1.5
APILADO_M = 15
PREFERENCIA = {"DIRECCION": 0, "DIRECCION_ZONA": 1, "MISMA_CUADRA": 2, "CRUCE": 3, "ARCHIVO": 4}
CAJA_GRADOS = 0.03  # ~3,3 km alrededor de la mediana de las vecinas de visita

# "Carrera 87C # 26 Sur-68" -> via, numero, cruce, puerta
_PARTES = re.compile(
    r"^(Avenida Carrera|Avenida Calle|Carrera|Calle|Diagonal|Transversal)\s+"
    r"(\d+\s?[A-Z]{0,2}(?:\s+Bis)?(?:\s+(?:Sur|Este))?)\s*#\s*"
    r"(\d+\s?[A-Z]{0,2}(?:\s+Bis)?(?:\s+(?:Sur|Este))?)\s*-\s*(\d+)(?:\s+(Sur|Este)\b)?",
    re.I,
)
_CRUCE_EXPLICITO = re.compile(
    r"^(CL|CLL|CALLE|CR|KR|CRA|KRA|CARRERA|DG|TV|AK|AC)\s*(\d+\s?[A-Z]?)\s+(?:CON\s+|Y\s+|X\s+)?"
    r"(CL|CLL|CALLE|CR|KR|CRA|KRA|CARRERA|DG|TV)\s*(\d+\s?[A-Z]?)\b",
    re.I,
)
_NOMBRE_VIA = {
    "CL": "Calle", "CLL": "Calle", "CALLE": "Calle", "AC": "Avenida Calle",
    "CR": "Carrera", "KR": "Carrera", "CRA": "Carrera", "KRA": "Carrera", "CARRERA": "Carrera", "AK": "Avenida Carrera",
    "DG": "Diagonal", "TV": "Transversal",
}
# Que tipo de via cruza a cada una, en orden de probabilidad.
_CRUZA = {
    "Calle": ["Carrera", "Transversal"], "Avenida Calle": ["Carrera", "Transversal"], "Diagonal": ["Carrera", "Transversal"],
    "Carrera": ["Calle", "Diagonal"], "Avenida Carrera": ["Calle", "Diagonal"], "Transversal": ["Calle", "Diagonal"],
}


def preparar(direccion: str) -> str:
    """Arreglos de lectura que el normalizador no hace."""
    d = separar_via_pegada(direccion or "")
    # "CR 7 N 55 52": la N suelta entre numeros es "numero" (#), no Norte.
    d = re.sub(r"(\d[A-Z]?)\s+N[O°º]?\.?\s+(\d)", r"\1 # \2", d, flags=re.I)
    return d


def partes(direccion: str):
    """(via, numero, cruce, puerta) o None."""
    norm = normalizar(preparar(direccion))
    m = _PARTES.match(norm or "")
    if not m:
        return None
    via, num, cruce, puerta, final = m.groups()
    cruce = " ".join(cruce.split())
    # "Carrera 12D Este # 58-38 Sur": el Sur del final es del cruce (Calle 58 Sur).
    if final and final.upper() not in cruce.upper():
        cruce = f"{cruce} {final.title()}"
    return via.title(), " ".join(num.split()), cruce, puerta


def consultas_de_cruce(direccion: str):
    """[(texto_para_google, numeros_que_deben_aparecer, pide_sur)]."""
    salida = []
    m = _CRUCE_EXPLICITO.match((direccion or "").strip().upper())
    if m:
        v1, n1, v2, n2 = m.groups()
        v1, v2 = _NOMBRE_VIA.get(v1, v1), _NOMBRE_VIA.get(v2, v2)
        if v1.split()[-1] != v2.split()[-1]:
            salida.append((f"{v1} {n1.replace(' ', '')} & {v2} {n2.replace(' ', '')}", [n1, n2], "SUR" in direccion.upper()))
    p = partes(direccion)
    if p:
        via, num, cruce, _ = p
        for otra in _CRUZA.get(via, []):
            salida.append((f"{via} {num} & {otra} {cruce}", [num, cruce], "SUR" in (num + cruce).upper()))
    return salida


def _numeros(texto):
    return [t.lstrip("0") or "0" for t in re.findall(r"\d+[A-Z]?", re.sub(r"\s+", "", texto.upper()))]


def evaluar_cruce(datos, numeros, pide_sur, municipio, centro):
    if not datos or datos.get("status") != "OK" or not datos.get("results"):
        return None, "SIN_RESULTADO"
    r = datos["results"][0]
    if "intersection" not in r.get("types", []):
        return None, "NO_ES_CRUCE"
    fmt = r.get("formatted_address", "")
    pedido = clave(municipio)
    if not any(m == pedido or m.startswith(pedido + " ") for m in componentes_municipio(r)):
        return None, "OTRO_MUNICIPIO"
    loc = r["geometry"]["location"]
    ciudad = municipio.split(",")[0]
    if centro and km(loc["lat"], loc["lng"], centro[0], centro[1]) > RADIO_KM.get(ciudad, RADIO_KM_DEFECTO):
        return None, "LEJOS_DEL_MUNICIPIO"
    # Las dos vias tienen que ser de tipo distinto: "Cl. 55 & Cl 55a" no es un cruce.
    tipos = re.findall(r"\b(Cl|Calle|Cra|Carrera|Kr|Tv|Transversal|Dg|Diagonal|Ak|Ac|Av)\b\.?", fmt.split(",")[0], re.I)
    norm_tipo = {"cl": "c", "calle": "c", "ac": "c", "dg": "c", "diagonal": "c",
                 "cra": "k", "carrera": "k", "kr": "k", "ak": "k", "tv": "k", "transversal": "k", "av": "a"}
    if len({norm_tipo.get(x.lower(), x.lower()) for x in tipos}) < 2:
        return None, "MISMA_VIA"
    fmt_nums = _numeros(fmt.split(",")[0])
    if any(n not in fmt_nums for n in (_numeros(x)[0] for x in numeros)):
        return None, "OTRO_CRUCE"
    tiene_sur = "SUR" in fmt.upper()
    if tiene_sur != pide_sur and ciudad == "Bogota":
        return None, "SUR_NO_PEDIDO" if tiene_sur else "SUR_EN_EL_NORTE"
    return (loc["lat"], loc["lng"], fmt), None


def misma_cuadra(datos, direccion, municipio, centro):
    """Si evaluar rechazo solo por el numero de puerta: acepta si coinciden via,
    numero y cruce."""
    p = partes(direccion)
    if not p or not datos or datos.get("status") != "OK" or not datos.get("results"):
        return None
    r = datos["results"][0]
    if r["geometry"].get("location_type") not in ("ROOFTOP", "RANGE_INTERPOLATED"):
        return None
    fmt = r.get("formatted_address", "")
    pedido = clave(municipio)
    if not any(m == pedido or m.startswith(pedido + " ") for m in componentes_municipio(r)):
        return None
    loc = r["geometry"]["location"]
    ciudad = municipio.split(",")[0]
    if centro and km(loc["lat"], loc["lng"], centro[0], centro[1]) > RADIO_KM.get(ciudad, RADIO_KM_DEFECTO):
        return None
    via, num, cruce, _ = p
    calle_fmt = fmt.split(",")[0]
    nums = _numeros(calle_fmt)
    if len(nums) < 2 or nums[0] != _numeros(num)[0] or nums[1] != _numeros(cruce)[0]:
        return None
    if ("SUR" in calle_fmt.upper()) != ("SUR" in (num + cruce).upper()) and ciudad == "Bogota":
        return None
    return loc["lat"], loc["lng"], fmt


def consultar_en_zona(direccion, dias, llave, cache):
    """Geocodifica prefiriendo la caja de las vecinas de visita. (datos, municipio)."""
    pts = [q for d in dias for q in d["vecinas"]]
    la, lo = statistics.median(q[0] for q in pts), statistics.median(q[1] for q in pts)
    caja = f"{la - CAJA_GRADOS:.4f},{lo - CAJA_GRADOS:.4f}|{la + CAJA_GRADOS:.4f},{lo + CAJA_GRADOS:.4f}"
    k = f"BOUNDS:{direccion}|{caja}"
    if k not in cache:
        url = "https://maps.googleapis.com/maps/api/geocode/json?" + urllib.parse.urlencode(
            {"address": f"{direccion}, Colombia", "bounds": caja, "components": "country:CO", "language": "es", "key": llave})
        for intento in range(3):
            try:
                with urllib.request.urlopen(url, timeout=30) as r:
                    cache[k] = json.load(r)
                break
            except Exception:
                if intento == 2:
                    return None, None
                time.sleep(2 * (intento + 1))
    datos = cache[k]
    if datos.get("status") in ("REQUEST_DENIED", "OVER_QUERY_LIMIT"):
        sys.exit(f"Google: {datos.get('status')} {datos.get('error_message', '')}")
    if datos.get("status") != "OK":
        return datos, None
    comp = [c["long_name"] for c in datos["results"][0].get("address_components", []) if "locality" in c.get("types", [])]
    return datos, (comp[0] if comp else None)


def cuadra(direccion):
    p = partes(direccion or "")
    return p[:3] if p else None


def main():
    ap = argparse.ArgumentParser()
    for a in ("--pendientes", "--visitas", "--locales", "--existentes", "--rutas", "--sql", "--revision"):
        ap.add_argument(a, required=True)
    args = ap.parse_args()

    pendientes = json.load(open(args.pendientes, encoding="utf-8"))
    visitas = json.load(open(args.visitas, encoding="utf-8"))
    locales = {int(k): v for k, v in json.load(open(args.locales, encoding="utf-8")).items()}
    existentes = [c for c in json.load(open(args.existentes, encoding="utf-8")) if c.get("lat") is not None]
    regional_de_ruta = {r["cod"]: r["reg"] for r in json.load(open(args.rutas, encoding="utf-8"))["rutas"]}
    llave = leer_llave()
    cache = json.load(open(CACHE, encoding="utf-8")) if os.path.exists(CACHE) else {}
    ctx = contextos(visitas)

    resultados = []
    for i, c in enumerate(pendientes, 1):
        cid = c["id"]
        dias = ctx.get(cid, [])
        regional = c.get("reg") or regional_de_ruta.get(c["codigo_ruta"])
        fila = {"cliente_id": cid, "codigo_ruta": c["codigo_ruta"], "regional": regional, "dias": len(dias)}
        if not dias:
            resultados.append({**fila, "estado": "MANUAL", "motivo": "SIN_DIAS_EVALUABLES"})
            continue
        direccion = c.get("dir") or ""
        municipios, _ = municipios_candidatos(regional, c.get("zona"), direccion, c.get("barrio"))
        vecinas = municipio_de_vecinas(dias, llave, cache)
        if vecinas and clave(vecinas) not in {clave(m) for m in municipios}:
            municipios = list(municipios) + [vecinas]

        candidatos, motivos = [], collections.Counter()
        norm = normalizar(preparar(direccion))
        for m in municipios:
            centro = centro_de_ciudad(m, llave, cache)
            if norm:
                _, datos = consultar(norm, m, llave, cache)
                ev, motivo = evaluar(datos, norm, m, centro, direccion, None)
                if ev:
                    candidatos.append(("DIRECCION", ev[1], ev[2], ev[4], m))
                else:
                    motivos[motivo] += 1
                    if motivo in ("OTRO_NUMERO", "CENTRO_DE_VIA"):
                        mc = misma_cuadra(datos, direccion, m, centro)
                        if mc:
                            candidatos.append(("MISMA_CUADRA", mc[0], mc[1], mc[2], m))
            for texto, numeros, pide_sur in consultas_de_cruce(direccion):
                _, datos = consultar(texto, m, llave, cache)
                ev, motivo = evaluar_cruce(datos, numeros, pide_sur, m, centro)
                if ev:
                    candidatos.append(("CRUCE", ev[0], ev[1], ev[2], m))
                    break
                motivos["CRUCE_" + motivo] += 1
        if norm and not any(c[0] == "DIRECCION" for c in candidatos):
            datos, muni = consultar_en_zona(norm, dias, llave, cache)
            if muni:
                ev, motivo = evaluar(datos, norm, muni, None, direccion, None)
                if ev:
                    candidatos.append(("DIRECCION_ZONA", ev[1], ev[2], ev[4], muni))
                else:
                    motivos["ZONA_" + motivo] += 1
        for fuente, lat, lon in locales.get(cid, []):
            candidatos.append(("ARCHIVO", lat, lon, fuente, None))

        encajan = []
        for tipo, lat, lon, fmt, m in candidatos:
            e = encaje((lat, lon), dias)
            if e >= ENCAJA:
                encajan.append({"tipo": tipo, "lat": lat, "lon": lon, "fmt": fmt, "municipio": m, "encaje": round(e, 2)})
            else:
                motivos[f"{tipo}_NO_ENCAJA"] += 1
        if not encajan:
            resultados.append({**fila, "estado": "MANUAL", "motivo": ",".join(f"{k}:{v}" for k, v in motivos.most_common(4)) or "SIN_CANDIDATOS",
                               "candidatos": len(candidatos)})
            continue
        encajan.sort(key=lambda v: (PREFERENCIA[v["tipo"]], -v["encaje"]))
        mejor = encajan[0]
        lejos = [v for v in encajan[1:] if km(v["lat"], v["lon"], mejor["lat"], mejor["lon"]) > AMBIGUO_KM]
        if lejos:
            resultados.append({**fila, "estado": "MANUAL", "motivo": "CANDIDATOS_DISTINTOS",
                               "opciones": [(v["tipo"], v["lat"], v["lon"], v["encaje"]) for v in encajan]})
            continue
        resultados.append({**fila, "estado": "RELLENO", **mejor, "otros": len(encajan) - 1})
        if i % 20 == 0:
            json.dump(cache, open(CACHE, "w", encoding="utf-8"))
            print(f"  {i}/{len(pendientes)}", file=sys.stderr)
    json.dump(cache, open(CACHE, "w", encoding="utf-8"))

    # Apilamiento: contra todas las tiendas con coordenada y entre los rellenos.
    direccion_de = {c["id"]: (c.get("dir") or "").strip().upper() for c in existentes}
    direccion_de.update({c["id"]: (c.get("dir") or "").strip().upper() for c in pendientes})
    cuadra_de = {k: cuadra(v) for k, v in direccion_de.items()}
    puntos = [(c["id"], c["lat"], c["lon"]) for c in existentes]
    rellenos = [r for r in resultados if r["estado"] == "RELLENO"]
    puntos += [(r["cliente_id"], r["lat"], r["lon"]) for r in rellenos]
    for r in rellenos:
        for oid, lat, lon in puntos:
            if oid == r["cliente_id"] or direccion_de.get(oid) == direccion_de.get(r["cliente_id"]):
                continue
            if km(r["lat"], r["lon"], lat, lon) * 1000 < APILADO_M:
                # Dos tiendas de la misma cuadra pueden quedar pegadas (y en un
                # cruce caen en la misma esquina).
                if r["tipo"] == "CRUCE" or (cuadra_de.get(oid) and cuadra_de.get(oid) == cuadra_de.get(r["cliente_id"])):
                    r["comparte_esquina"] = oid
                    continue
                r["estado"], r["motivo"] = "MANUAL", f"APILADO_CON_{oid}"
                break

    json.dump(resultados, open(args.revision, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    rellenos = sorted((r for r in resultados if r["estado"] == "RELLENO"), key=lambda r: (r["codigo_ruta"], r["cliente_id"]))
    por_tipo = collections.Counter(r["tipo"] for r in rellenos)
    manuales = collections.Counter(r["motivo"].split(",")[0].split(":")[0] for r in resultados if r["estado"] == "MANUAL")
    with open(args.sql, "w", encoding="utf-8") as f:
        f.write("-- 2026-11-10 · Segunda pasada de coordenadas para tiendas de rutero sin coordenada.\n")
        f.write("-- Generado con supabase/etl/geocodificar_por_cruce_y_rutero.py (ver su docstring).\n")
        f.write("-- Idempotente: 'and coordenadas is null'. ESTADO: PENDIENTE\n--\n")
        f.write(f"-- {len(pendientes)} tiendas sin coordenada; {len(rellenos)} rellenos: "
                + ", ".join(f"{k} {v}" for k, v in sorted(por_tipo.items(), key=lambda x: PREFERENCIA[x[0]])) + ".\n")
        f.write("-- Todas encajan en su rutero (a 2,5 km o menos de una vecina de visita en la mitad\n"
                "-- o mas de sus dias). Quedan a mano:\n")
        for k, v in manuales.most_common():
            f.write(f"--   {k:28} {v}\n")
        f.write("--\n-- Sin nombres ni direcciones de clientes (Ley 1581): trazabilidad por cliente_id.\n\n")
        for r in rellenos:
            nota = f" (misma esquina que {r['comparte_esquina']})" if r.get("comparte_esquina") else ""
            fuente = "rutero noviembre" if r["tipo"] == "ARCHIVO" else r["municipio"]
            f.write(f"-- {r['cliente_id']} {r['codigo_ruta']}: {r['tipo']}, {fuente}, encaje {r['encaje']:.2f}{nota}\n")
            f.write(f"update clientes set coordenadas = st_setsrid(st_makepoint({r['lon']!r}, {r['lat']!r}), 4326) "
                    f"where cliente_id = {r['cliente_id']} and coordenadas is null;\n")
    print(json.dumps({"rellenos": len(rellenos), "por_tipo": por_tipo, "manuales": manuales}, ensure_ascii=False, default=dict))


if __name__ == "__main__":
    main()
