#!/usr/bin/env python3
"""Ruteros de noviembre y diciembre de 2026 y nueva versión de octubre de la ESF-D-006
(carpeta actualizaciondiciembre/, llegada el 2026-12-02).

Qué carga:
  noviembre  Centro (007, 008, 009, 010, 011), 006, Costa (014, 016, 017), Pacífico (001, 002)
  diciembre  006, Costa (014, 016, 017), Pacífico (001, 002)
  octubre    006: la parte SGI se reemplaza por la versión nueva (decisión del usuario).
             Las visitas MANUAL de octubre se conservan y se renumeran al final de su día.

Decisiones del usuario (2026-12-02):
  - La hoja "KAREN ALVAREZ" del rutero de Centro de noviembre se carga como visitas
    MANUAL de la ESF-D-009, sin repetir tiendas que la 009 ya visita ese mismo día.
  - La hoja de Leidy Daniela Chaparro (ruta papelera) no se carga.
  - "RUTERO NOVIEMBRE 006.xlsx" de la carpeta nueva trae fechas de diciembre (es casi
    igual a "RUTERO DICIEMBRE 006"): se descarta. El noviembre real de la 006 es el
    archivo que ya estaba en Ruteros/complemento/11. NOVIEMBRE/.

Enlace de tiendas, en este orden:
  1. id_punto_sgi
  2. NIT (con o sin dígito de verificación), si resuelve a una sola tienda
  3. nombre igual (y dirección igual, si no hay un solo nombre), si resuelve a una
     sola tienda de la misma regional o sin regional. Los exports SGI no traen NIT y
     SGI reasigna los ID, así que el nombre evita duplicar tiendas.
  4. tienda nueva. El INSERT trae nombre, dirección y NIT (Ley 1581): va solo en el SQL
     completo, que no se comitea. Usa cliente_id explícitos, y el SQL público los
     referencia como literales.

Coordenadas: las del archivo, solo para tiendas nuevas o existentes sin coordenada,
dentro de Colombia y que no compartan punto con 3 o más tiendas distintas.

Visitas: una misma tienda el mismo día en la misma ruta cuenta una vez. El orden es el
CONSECUTIVO del archivo, o la posición en el día si no lo hay. Los días donde el
CONSECUTIVO se repite se renumeran completos y quedan con duplicado_sospechoso = true.

Uso:
  python3 supabase/etl/cargar_ruteros_nov_dic_2026.py --base base.json \\
      --completo /fuera/completo.sql \\
      --publico supabase/etl/cargas_incrementales/20261202_ruteros_nov_dic_2026.sql
  base.json: {clientes: [[id, sgi, nit, nombre, direccion, regional, lat, lon, origen]],
              rutas: [[id, codigo]], max_cliente: N}
"""

import argparse
import collections
import datetime
import json
import re
import unicodedata

import openpyxl

X = "actualizaciondiciembre/rutas/extraido/"
OCT_006 = X + "octubre/10. OCTUBRE/RUTEROS ESF 006 ANTIOQUIA OCTUBRE.xlsx"
FUENTES = [  # (archivo, ruta fija o None = por hoja/PERSONAL, mes)
    (X + "noviembre/11. NOVIEMBRE/CENTRO/RUTERO FERRETERO HENKEL ADHESIVOS CENTRO NOVIEMBRE 2026-11-03 - 2026-12-01.xlsx", None, "2026-11"),
    ("Ruteros/complemento/11. NOVIEMBRE/ANTIOQUIA/RUTERO NOVIEMBRE 006.xlsx", "ESF-D-006", "2026-11"),
    (X + "noviembre/11. NOVIEMBRE/COSTA/RUTERO  COSTA NOVIEMBRE 2026-11-03 - 2026-12-01.xlsx", None, "2026-11"),
    (X + "noviembre/11. NOVIEMBRE/PACIFICO/RUTERO FERRETERO HENKEL ADHESIVOS SUR NOVIEMBRE 2026-11-03 - 2026-12-01.xlsx", None, "2026-11"),
    (X + "diciembre/12. DICIEMBRE/ANTIOQUIA/RUTERO DICIEMBRE  006.xlsx", "ESF-D-006", "2026-12"),
    (X + "diciembre/12. DICIEMBRE/COSTA/Copia de RÉPLICA RUTERO FERRETERO HENKEL ADHESIVOS COSTA 2026-12-01 - 2026-12-31.xlsx", None, "2026-12"),
    (X + "diciembre/12. DICIEMBRE/PACIFICO/Copia de RÉPLICA RUTERO FERRETERO HENKEL ADHESIVOS SUR DICIEMBRE.xlsx", None, "2026-12"),
]
PERSONA = {
    "CARLOS ANDRES RUIZ SUAREZ": "ESF-D-009", "BRANDON ALEXIS GAONA GARZON": "ESF-D-008",
    "SEBASTIAN CAMILO TOBARIA ROJAS": "ESF-D-011", "SANDRA PATRICIA SAAVEDRA GUTIE": "ESF-D-010",
    "SANDRA PATRICIA SAAVEDRA GUTIERREZ": "ESF-D-010", "CRISTIAN ORLANDO GUZMAN CARO": "ESF-D-007",
    "KAREN ALVAREZ": "ESF-D-009",  # manual, decisión del usuario
    "EFRAIN JOSE RUIZ UTRIA": "ESF-D-017", "AURA MARIA LOPEZ SOTO": "ESF-D-014", "ERIKA CHAVEZ": "ESF-D-016",
    "ERIKA ALEXANDRA VEGA MUÑOZ": "ESF-D-002", "JULIAN DAVID LOAIZA SANCHEZ": "ESF-D-001",
}
EXCLUIDAS = {"LEIDY DANIELA CHAPARRO CARABAL", "LEIDY DANIELA CHAPARRO CARABALLO"}  # papelero
MANUAL = {"KAREN ALVAREZ"}
REGIONAL = {"ESF-D-007": "CENTRO", "ESF-D-008": "CENTRO", "ESF-D-009": "CENTRO", "ESF-D-010": "CENTRO",
            "ESF-D-011": "CENTRO", "ESF-D-006": "ANTIOQUIA", "ESF-D-014": "COSTA", "ESF-D-016": "COSTA",
            "ESF-D-017": "COSTA", "ESF-D-001": "PACIFICO", "ESF-D-002": "PACIFICO"}


def plano(s):
    return re.sub(r"[^a-z0-9]", "", unicodedata.normalize("NFKD", str(s or "")).encode("ascii", "ignore").decode().lower())


def digitos(s):
    return re.sub(r"\D", "", str(s or "")).lstrip("0")


def col(h, *nombres):
    for n in nombres:
        for i, c in enumerate(h):
            if c.upper() == n.upper():
                return i
    return None


def fecha(v):
    if isinstance(v, datetime.datetime):
        return v.date()
    if isinstance(v, datetime.date):
        return v
    s = str(v or "").strip()[:10]
    for fmt in ("%Y-%m-%d", "%d/%m/%Y", "%d-%m-%Y"):
        try:
            return datetime.datetime.strptime(s, fmt).date()
        except ValueError:
            pass
    return None


def numero(v):
    try:
        return float(str(v).replace(",", "."))
    except (TypeError, ValueError):
        return None


def leer_hoja(ws, ruta_fija, mes, archivo):
    datos = [r for r in ws.iter_rows(values_only=True) if any(c is not None for c in r)]
    if not datos:
        return []
    h = [str(c).strip() if c is not None else "" for c in datos[0]]
    iid = col(h, "ID PUNTO VENTA", "ID PUNTO DE VENTA")
    ifec = col(h, "FECHA DE EJECUCION", "FECHA EJECUCION", "FECHA DE EJECUCIÓN")
    if iid is None or ifec is None:
        return []
    inom, init = col(h, "PUNTO VENTA", "Nombre Cliente"), col(h, "NIT", "Nit Cliente")
    idir, ibar = col(h, "DIRECCION", "Dirección"), col(h, "Barrio", "BARRIO")
    ilat, ilon, icons, iper = col(h, "LATITUD"), col(h, "LONGITUD"), col(h, "CONSECUTIVO"), col(h, "PERSONAL")
    salida, pos = [], collections.Counter()
    for r in datos[1:]:
        persona = (str(r[iper]).strip().upper() if iper is not None and r[iper] else ws.title.strip().upper())
        if persona in EXCLUIDAS:
            continue
        ruta = ruta_fija or PERSONA.get(persona)
        if not ruta:
            raise SystemExit(f"Persona sin ruta: {persona!r} en {archivo}")
        f = fecha(r[ifec])
        if not f or f.isoformat()[:7] != mes:
            continue
        pos[(ruta, f)] += 1
        salida.append({
            "ruta": ruta, "fecha": f.isoformat(), "pos": pos[(ruta, f)],
            "orden": int(r[icons]) if icons is not None and isinstance(r[icons], (int, float)) else None,
            "origen": "MANUAL" if persona in MANUAL else "SGI",
            "sgi": str(r[iid]).strip().split(".")[0] if r[iid] not in (None, "") else None,
            "nit": digitos(r[init]) if init is not None else "",
            "nombre": str(r[inom] or "").strip() if inom is not None else "",
            "dir": str(r[idir] or "").strip() if idir is not None else "",
            "barrio": str(r[ibar] or "").strip() if ibar is not None else "",
            "lat": numero(r[ilat]) if ilat is not None else None,
            "lon": numero(r[ilon]) if ilon is not None else None,
        })
    return salida


def lit(v):
    if v is None or v == "":
        return "null"
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, (int, float)):
        return repr(v)
    return "'" + str(v).replace("'", "''") + "'"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--base", required=True)
    ap.add_argument("--completo", required=True)
    ap.add_argument("--publico", required=True)
    a = ap.parse_args()
    base = json.load(open(a.base))

    filas = []
    for archivo, ruta_fija, mes in FUENTES:
        for ws in openpyxl.load_workbook(archivo, read_only=True, data_only=True).worksheets:
            filas += leer_hoja(ws, ruta_fija, mes, archivo)
    oct006 = leer_hoja(openpyxl.load_workbook(OCT_006, read_only=True, data_only=True)["RUTERO SGI"],
                       "ESF-D-006", "2026-10", OCT_006)

    # --- índices de tiendas existentes
    por_sgi, por_nit = {}, collections.defaultdict(set)
    por_nombre, por_nomdir = collections.defaultdict(set), collections.defaultdict(set)
    regional_de, coord_de = {}, {}
    for cid, sgi, nit, nom, dir_, reg, lat, lon, origen in base["clientes"]:
        if sgi:
            por_sgi[str(sgi).strip()] = cid
        d = digitos(nit)
        if len(d) >= 6:
            por_nit[d].add(cid)
            if len(d) == 10:
                por_nit[d[:9]].add(cid)
        por_nombre[plano(nom)].add(cid)
        por_nomdir[(plano(nom), plano(dir_))].add(cid)
        regional_de[cid] = reg
        coord_de[cid] = (lat, lon) if lat is not None else None

    # coordenadas compartidas por 3+ tiendas distintas en los archivos: no se usan
    tiendas_por_punto = collections.defaultdict(set)
    for f in filas + oct006:
        if f["lat"] is not None:
            tiendas_por_punto[(round(f["lat"], 5), round(f["lon"], 5))].add(f["sgi"] or f["nit"] or f["nombre"])
    apilados = {k for k, v in tiendas_por_punto.items() if len(v) >= 3}

    def coord_valida(f):
        if f["lat"] is None or f["lon"] is None:
            return None
        if not (-5 < f["lat"] < 13 and -80 < f["lon"] < -66):
            return None
        if (round(f["lat"], 5), round(f["lon"], 5)) in apilados:
            return None
        return (f["lat"], f["lon"])

    stats = collections.Counter()
    nuevas = {}  # llave -> dict
    siguiente = base["max_cliente"] + 1
    rellenar = {}  # cliente existente sin coordenada -> coord

    def resolver(f):
        nonlocal siguiente
        c = por_sgi.get(f["sgi"] or "")
        if c:
            stats["tienda_por_id_sgi"] += 1
        if not c and f["nit"]:
            cs = por_nit.get(f["nit"]) or por_nit.get(f["nit"][:9]) or set()
            if len(cs) == 1:
                c = next(iter(cs))
                stats["tienda_por_nit"] += 1
        if not c and f["nombre"]:
            reg = REGIONAL[f["ruta"]]
            ok = lambda x: regional_de.get(x) in (reg, None)  # noqa: E731
            cs = {x for x in por_nomdir.get((plano(f["nombre"]), plano(f["dir"])), set()) if ok(x)}
            if len(cs) != 1:
                cs = {x for x in por_nombre.get(plano(f["nombre"]), set()) if ok(x)}
            if len(cs) == 1:
                c = next(iter(cs))
                stats["tienda_por_nombre"] += 1
        if c:
            cv = coord_valida(f)
            if coord_de.get(c) is None and cv and c not in rellenar:
                rellenar[c] = cv
            return c
        llave = f["sgi"] or f"NIT{f['nit']}" or f"NOM{plano(f['nombre'])}"
        if llave not in nuevas:
            nuevas[llave] = {"id": siguiente, "f": f, "coord": coord_valida(f)}
            siguiente += 1
            stats["tienda_nueva"] += 1
        else:
            stats["tienda_nueva_repetida"] += 1
        return nuevas[llave]["id"]

    def armar(filas_mes):
        """[(ruta, fecha, cliente, orden, origen, sospechoso)] sin repetidos por día."""
        por_dia = collections.defaultdict(list)
        for f in filas_mes:
            por_dia[(f["ruta"], f["fecha"])].append(f)
        salida = []
        for (ruta, dia), fs in sorted(por_dia.items()):
            sgi = sorted((f for f in fs if f["origen"] == "SGI"), key=lambda f: (f["orden"] or 10**6, f["pos"]))
            man = sorted((f for f in fs if f["origen"] == "MANUAL"), key=lambda f: f["pos"])
            vistos, sgi_ok = set(), []
            for f in sgi:
                c = resolver(f)
                if c in vistos:
                    stats["visita_repetida_mismo_dia"] += 1
                    continue
                vistos.add(c)
                sgi_ok.append((f, c))
            ords = [f["orden"] for f, _ in sgi_ok]
            usa_consecutivo = all(o is not None for o in ords) and len(set(ords)) == len(ords)
            sospechoso = bool(ords) and any(o is not None for o in ords) and not usa_consecutivo
            if sospechoso:
                stats["dias_renumerados"] += 1
            for i, (f, c) in enumerate(sgi_ok, 1):
                salida.append((ruta, dia, c, f["orden"] if usa_consecutivo else i, "SGI", sospechoso))
            ultimo = max([s[3] for s in salida if s[0] == ruta and s[1] == dia], default=0)
            for f in man:
                c = resolver(f)
                if c in vistos:
                    stats["manual_ya_en_la_ruta_ese_dia"] += 1
                    continue
                vistos.add(c)
                ultimo += 1
                salida.append((ruta, dia, c, ultimo, "MANUAL", False))
        return salida

    visitas = armar(filas)
    visitas_oct = armar(oct006)
    rutas = {c: i for i, c in base["rutas"]}

    resumen = collections.Counter((v[0], v[1][:7]) for v in visitas)
    cab = [
        "-- 2026-12-02 · Ruteros de noviembre y diciembre de 2026 y nueva versión de octubre de la ESF-D-006.",
        "-- ESTADO: PENDIENTE",
        "--",
        "-- Fuente: carpeta actualizaciondiciembre/ (ignorada por git). Generado con",
        "-- supabase/etl/cargar_ruteros_nov_dic_2026.py (reglas y decisiones en su docstring).",
        "--",
        "-- Visitas nuevas por ruta y mes:",
    ] + [f"--   {r} {m}: {n}" for (r, m), n in sorted(resumen.items())] + [
        f"--   ESF-D-006 2026-10 (SGI, reemplaza la versión cargada): {len(visitas_oct)}",
        "--",
        f"-- Tiendas nuevas: {len(nuevas)} (cliente_id {base['max_cliente'] + 1}-{siguiente - 1}), "
        f"{sum(1 for n in nuevas.values() if n['coord'])} con coordenada del archivo.",
        f"-- Coordenadas que se llenan en tiendas existentes sin coordenada: {len(rellenar)}.",
        "-- Enlaces y descartes:",
    ] + [f"--   {k:32} {v}" for k, v in sorted(stats.items())] + [
        "--",
        "-- Sin nombres, NIT ni direcciones (Ley 1581): solo cliente_id.",
        "",
    ]

    total_nuevas = sum(resumen.values())
    sql_ini = f"""begin;

create temp table _antes on commit drop as
  select (select count(*) from rutas_puntos) puntos, (select count(*) from clientes) clientes,
         (select count(*) from ventas) ventas,
         (select count(*) from rutas_puntos p join rutas r using (ruta_id)
           where r.codigo_ruta = 'ESF-D-006' and p.fecha_ejecucion between '2026-10-01' and '2026-10-31'
             and p.origen = 'SGI') oct006_sgi;

do $$
begin
  if exists (select 1 from rutas_puntos where fecha_ejecucion >= '2026-11-01') then
    raise exception 'Ya hay visitas de noviembre o diciembre cargadas: no se carga dos veces';
  end if;
  if exists (select 1 from clientes where cliente_id between {base['max_cliente'] + 1} and {max(siguiente - 1, base['max_cliente'] + 1)}) then
    raise exception 'Los cliente_id reservados para tiendas nuevas ya existen';
  end if;
end $$;
"""
    if nuevas:
        filas_cli = []
        for n in sorted(nuevas.values(), key=lambda n: n["id"]):
            f = n["f"]
            coord = f"st_setsrid(st_makepoint({n['coord'][1]!r}, {n['coord'][0]!r}), 4326)" if n["coord"] else "null"
            filas_cli.append(f"({n['id']}, {lit(f['sgi'])}, {lit(f['nit'])}, {lit(f['nombre'] or 'SIN NOMBRE')}, "
                             f"{lit(f['dir'])}, {lit(f['barrio'])}, {coord}, {lit(f['origen'])})")
        sql_cli = ("\n-- Tiendas nuevas (con nombre, NIT y dirección: este bloque no se comitea)\n"
                   "insert into clientes (cliente_id, id_punto_sgi, nit, razon_social, direccion, barrio, coordenadas, origen)\n"
                   "overriding system value values\n" + ",\n".join(filas_cli) + ";\n"
                   "select setval(pg_get_serial_sequence('clientes', 'cliente_id'), (select max(cliente_id) from clientes));\n")
        sql_cli_pub = (f"\n-- Tiendas nuevas: {len(nuevas)} (cliente_id {base['max_cliente'] + 1}-{siguiente - 1}).\n"
                       "-- Ese INSERT trae nombre, NIT y dirección (Ley 1581): corrió en esta misma transacción\n"
                       "-- desde el SQL completo y no se comitea. Después se ajustó la secuencia de cliente_id.\n")
    else:
        sql_cli = sql_cli_pub = "\n-- Sin tiendas nuevas.\n"

    sql_coord = "\n-- Coordenadas del archivo para tiendas existentes que no tenían\n" + "".join(
        f"update clientes set coordenadas = st_setsrid(st_makepoint({lon!r}, {lat!r}), 4326) "
        f"where cliente_id = {c} and coordenadas is null;\n" for c, (lat, lon) in sorted(rellenar.items()))

    sql_oct = f"""
-- Octubre de la ESF-D-006: la parte SGI se reemplaza por la versión nueva. Las MANUAL se
-- conservan y se renumeran al final de su día.
delete from rutas_puntos p using rutas r
 where r.ruta_id = p.ruta_id and r.codigo_ruta = 'ESF-D-006'
   and p.fecha_ejecucion between '2026-10-01' and '2026-10-31' and p.origen = 'SGI';
update rutas_puntos p set orden_visita = orden_visita + 1000 from rutas r
 where r.ruta_id = p.ruta_id and r.codigo_ruta = 'ESF-D-006'
   and p.fecha_ejecucion between '2026-10-01' and '2026-10-31';
"""

    def valores(vs):
        return ",\n".join(f"({rutas[r]}, {c}, '{d}', {o}, '{orig}', {lit(s)})" for r, d, c, o, orig, s in vs)

    sql_vis = f"""insert into rutas_puntos (ruta_id, cliente_id, fecha_ejecucion, orden_visita, origen, duplicado_sospechoso) values
{valores(visitas_oct)};

with renumero as (
  select p.ruta_punto_id,
         (select coalesce(max(s.orden_visita), 0) from rutas_puntos s
           where s.ruta_id = p.ruta_id and s.fecha_ejecucion = p.fecha_ejecucion and s.origen = 'SGI')
         + row_number() over (partition by p.fecha_ejecucion order by p.orden_visita) as nuevo
  from rutas_puntos p join rutas r using (ruta_id)
  where r.codigo_ruta = 'ESF-D-006' and p.fecha_ejecucion between '2026-10-01' and '2026-10-31'
    and p.origen = 'MANUAL'
)
update rutas_puntos p set orden_visita = renumero.nuevo from renumero where p.ruta_punto_id = renumero.ruta_punto_id;

-- Noviembre y diciembre
insert into rutas_puntos (ruta_id, cliente_id, fecha_ejecucion, orden_visita, origen, duplicado_sospechoso) values
{valores(visitas)};

-- Cuentas: si algo no cuadra, se aborta todo
do $$
declare a record;
begin
  select * into a from _antes;
  if (select count(*) from rutas_puntos) - a.puntos <> {total_nuevas} + {len(visitas_oct)} - a.oct006_sgi then
    raise exception 'rutas_puntos no cuadra';
  end if;
  if (select count(*) from clientes) - a.clientes <> {len(nuevas)} then raise exception 'clientes no cuadra'; end if;
  if (select count(*) from ventas) <> a.ventas then raise exception 'ventas cambió'; end if;
  if exists (select 1 from rutas_puntos group by ruta_id, fecha_ejecucion, cliente_id having count(*) > 1
             and min(fecha_ejecucion) >= '2026-10-01') then
    raise exception 'Quedó una tienda repetida el mismo día en una ruta';
  end if;
end $$;

commit;
"""
    open(a.completo, "w").write("\n".join(cab) + sql_ini + sql_cli + sql_coord + sql_oct + sql_vis)
    open(a.publico, "w").write("\n".join(cab) + sql_ini + sql_cli_pub + sql_coord + sql_oct + sql_vis)
    print(json.dumps({"visitas_nov_dic": total_nuevas, "oct006_sgi": len(visitas_oct), "tiendas_nuevas": len(nuevas),
                      "coord_rellenadas": len(rellenar), **stats}, ensure_ascii=False))


if __name__ == "__main__":
    main()
