#!/usr/bin/env python3
"""Extrae el rango comercial de cada tienda de la hoja "Red maestra" del
Consolidado y ESCRIBE UN SQL -- no toca la base (mismo patron del resto del ETL).

El rango sale de la columna PLAN 2026: DIAMANTE, ORO, RECUPERAR, DISTRIBUIDOR.

El cruce contra nuestros clientes va por NIT, en tres pasadas de menos a mas
permisiva, y el nombre solo se usa cuando resuelve a UN unico rango (si dos
tiendas homonimas tienen rangos distintos, no se asigna nada: mejor sin dato
que con el dato de otro).

Uso:
    python3 supabase/etl/cargar_rangos.py
"""

import os
import re
import subprocess
import sys
import unicodedata
from collections import Counter

import openpyxl

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(os.path.dirname(AQUI))
FUENTE = os.path.join(RAIZ, "Ventas", "Consolidado Corbeta Centro.xlsx")
BD = "postgresql://postgres:postgres@127.0.0.1:54322/postgres"
RANGOS_VALIDOS = {"DIAMANTE", "ORO", "RECUPERAR", "DISTRIBUIDOR"}


def solo_digitos(v):
    if v is None:
        return None
    return "".join(ch for ch in str(v).strip().split(".")[0] if ch.isdigit()) or None


def normaliza_nombre(s):
    if not s:
        return None
    s = unicodedata.normalize("NFKD", str(s)).encode("ascii", "ignore").decode().upper()
    return " ".join(re.sub(r"[^A-Z0-9 ]", " ", s).split()) or None


def leer_maestra():
    if not os.path.exists(FUENTE):
        sys.exit(f"No existe {FUENTE}")
    wb = openpyxl.load_workbook(FUENTE, read_only=True, data_only=True)
    if "Red maestra" not in wb.sheetnames:
        sys.exit("El archivo no trae la hoja 'Red maestra'")
    filas = list(wb["Red maestra"].iter_rows(min_row=2, values_only=True))
    wb.close()

    por_nit, por_nombre = {}, {}
    for f in filas:
        nit, nombre, plan = solo_digitos(f[2]), normaliza_nombre(f[3]), f[10]
        if not plan:
            continue
        rango = str(plan).strip().upper()
        if rango not in RANGOS_VALIDOS:
            continue
        if nit:
            por_nit[nit] = rango
        if nombre:
            por_nombre.setdefault(nombre, set()).add(rango)
    # el nombre solo sirve si es inequivoco
    por_nombre = {k: v.pop() for k, v in por_nombre.items() if len(v) == 1}
    return por_nit, por_nombre


def nuestros_clientes():
    r = subprocess.run(
        ["psql", BD, "-t", "-A", "-F", "\x1f", "-c",
         "select cliente_id, coalesce(nit,''), razon_social from clientes where estado='ACTIVO'"],
        capture_output=True, text=True, env={**os.environ, "PGPASSWORD": "postgres"})
    if r.returncode != 0:
        sys.exit(f"psql fallo: {r.stderr}")
    salida = []
    for linea in r.stdout.strip().splitlines():
        cid, nit, rs = linea.split("\x1f")
        salida.append((int(cid), solo_digitos(nit), normaliza_nombre(rs)))
    return salida


def main():
    por_nit, por_nombre = leer_maestra()
    print(f"  {len(por_nit)} tiendas con rango en la Red maestra")
    print(f"  reparto: {dict(Counter(por_nit.values()).most_common())}\n")

    asignados, como = {}, Counter()
    for cid, nit, nombre in nuestros_clientes():
        if nit and nit in por_nit:
            asignados[cid] = por_nit[nit]; como["nit exacto"] += 1
        elif nit and (nit + "0") in por_nit:
            # nuestro NIT viene sin digito de verificacion y el de ellos con el
            asignados[cid] = por_nit[nit + "0"]; como["nit + digito"] += 1
        elif nombre and nombre in por_nombre:
            asignados[cid] = por_nombre[nombre]; como["nombre inequivoco"] += 1
        else:
            como["sin rango"] += 1

    for k, v in como.most_common():
        print(f"  {v:>5}  {k}")
    print(f"\n  {len(asignados)} clientes quedan con rango")

    destino = os.path.join(AQUI, "cargas_incrementales", "rangos_red_maestra.sql")
    with open(destino, "w", encoding="utf-8") as s:
        s.write(
            "-- Rango comercial por tienda, de la hoja 'Red maestra' del Consolidado\n"
            "-- (columna PLAN 2026). Generado por supabase/etl/cargar_rangos.py.\n"
            "--\n"
            "-- Se identifica por cliente_id, sin nombre ni NIT, como el resto del ETL\n"
            "-- (Ley 1581, ver .gitignore).\n"
            f"-- {len(asignados)} clientes con rango: "
            f"{dict(Counter(asignados.values()).most_common())}\n\n"
        )
        # Un UPDATE por rango en vez de uno por cliente: son 4 sentencias en
        # lugar de 2.277, y el archivo queda legible.
        for rango in sorted(set(asignados.values())):
            ids = sorted(c for c, r in asignados.items() if r == rango)
            s.write(f"-- {rango}: {len(ids)} clientes\n")
            s.write(f"update clientes set rango = '{rango}' where cliente_id in (\n")
            for i in range(0, len(ids), 20):
                s.write("  " + ",".join(str(x) for x in ids[i:i + 20]) + (",\n" if i + 20 < len(ids) else "\n"))
            s.write(");\n\n")
    print(f"  SQL: {destino}")


if __name__ == "__main__":
    main()
