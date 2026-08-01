"""
Prepara CSV de staging para las tablas base de Supabase, acotado al alcance
vigente: division CENTRO, solo las 5 rutas activas de julio (ESF-D-007..011).

No inserta nada en Supabase. Genera CSV en supabase/seed/ con llaves naturales
(codigo_ruta, nit, nombre de vendedor, codigo_zona) en vez de IDs numericos,
porque los IDs reales los asigna Postgres (`generated always as identity`) al
cargar; resolver esos IDs es responsabilidad del loader, no de este script.

Cubre: regionales, canales, zonas, vendedores, rutas, asignaciones_ruta,
clientes. Visitas/productos/ventas quedan para una siguiente pasada.
"""

import csv
import glob
import re
from collections import Counter, defaultdict

import openpyxl

BASE = "/home/juanbows/Dashboards Ferretero/Henkel_dashboard_ferretero"
SEED_DIR = f"{BASE}/supabase/seed"
CENTRO_RUTAS = ["ESF-D-007", "ESF-D-008", "ESF-D-009", "ESF-D-010", "ESF-D-011"]

MESES = ["ENERO", "FEBRERO", "MARZO", "ABRIL", "MAYO", "JUNIO", "JULIO",
         "AGOSTO", "SEPTIEMBRE", "OCTUBRE", "NOVIEMBRE", "DICIEMBRE"]
MES_NUM = {m: i + 1 for i, m in enumerate(MESES)}

LAT_BOUND, LON_BOUND = 15.0, 85.0
LAT_MIN, LAT_MAX, LON_MIN, LON_MAX = -4.5, 13.5, -82.0, -66.0

# 26 PDV geocodificados a mano (2026-07-31, ver docs/hallazgos-visitas-sgi.md).
# 2362902 (SONIA AREVALO) queda en Medellin, no Bogota -- confirmado por el
# usuario que si es correcto pese a estar en una ruta de la division CENTRO.
MANUAL_COORDS = {
    2362902: (6.22191603289979, -75.5631531631694),
    2363264: (4.59431968205175, -74.1731360188977),
    2177386: (4.5721644, -74.1255150), 2184538: (4.6224189, -74.1726592),
    2185898: (4.4939108, -74.1040232), 2185902: (4.6382430, -74.1927460),
    2185981: (4.6946690, -74.1047560), 2188008: (4.7133306, -74.1410422),
    2362721: (4.7260777, -74.0502835), 2362727: (4.6129829, -74.1827790),
    2362853: (4.7239467, -74.0515398), 2362908: (4.6129798, -74.2100241),
    2362976: (4.6320302, -74.1708663), 2363014: (4.6323122, -74.1611913),
    2363015: (4.5794240, -74.1531059), 2363019: (4.5697709, -74.2320442),
    2363021: (4.5703043, -74.2143181), 2363022: (4.6344093, -74.1235779),
    2363055: (4.5813248, -74.1811319), 2363056: (4.5813248, -74.1811319),
    2363096: (4.6330951, -74.1869123), 2363125: (4.5924307, -74.2048059),
    2363186: (4.5902637, -74.0854643), 2363239: (4.5702391, -74.2122777),
    2363285: (4.5926714, -74.0980548), 2427659: (4.6849550, -74.0968370),
}


def fix_scale(raw, bound):
    if raw is None:
        return None
    raw_f = float(raw)
    a = abs(raw_f)
    if a == 0:
        return 0.0
    k = 0
    while a / (10 ** k) >= bound and k < 10:
        k += 1
    scaled = a / (10 ** k)
    return -scaled if raw_f < 0 else scaled


def norm_nit(v):
    if v is None:
        return None
    try:
        return str(int(v)).strip()
    except (ValueError, TypeError):
        return str(v).strip()


def write_csv(name, rows, fieldnames):
    path = f"{SEED_DIR}/{name}.csv"
    with open(path, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=fieldnames)
        w.writeheader()
        w.writerows(rows)
    print(f"  {name}.csv: {len(rows)} filas")


# ============================================================
# 1. Ruteros/CENTRO: fuente de ID PUNTO VENTA, NIT, ZONA, y planificacion
# ============================================================
ruteros_rows = []  # una fila por (ruta, pdv) tal como aparece en el archivo fuente
for path in sorted(glob.glob(f"{BASE}/Ruteros/CENTRO/*.xlsx")):
    m = re.search(r"ESF (\d+)", path)
    ruta = f"ESF-D-{m.group(1)}"
    wb = openpyxl.load_workbook(path, read_only=True, data_only=True)
    ws = wb.worksheets[0]  # nombre de hoja inconsistente entre archivos; siempre la 1a
    rows = ws.iter_rows(values_only=True)
    header = next(rows)
    idx = {h: i for i, h in enumerate(header)}
    for r in rows:
        pid = r[idx.get("ID PUNTO VENTA")]
        if pid is None:
            continue
        ruteros_rows.append({
            "ruta": ruta,
            "id_punto_venta": int(pid),
            "nit": norm_nit(r[idx["NIT"]]),
            "nombre": r[idx.get("PUNTO VENTA")],
            "cod_zona": r[idx["COD ZONA"]] if "COD ZONA" in idx else None,
            "zona": r[idx["ZONA"]] if "ZONA" in idx else None,
            "fecha_ejecucion": r[idx["FECHA_EJECUCION"]] if "FECHA_EJECUCION" in idx
                else r[idx["Fecha ejecucion"]] if "Fecha ejecucion" in idx
                else r[idx["Fecha_ejecucion"]] if "Fecha_ejecucion" in idx else None,
            "orden": r[idx["ORDEN_VISITA"]] if "ORDEN_VISITA" in idx
                else r[idx["ORDEN_RUTA"]] if "ORDEN_RUTA" in idx
                else r[idx["Consecutivo"]] if "Consecutivo" in idx
                else r[idx["Orden"]] if "Orden" in idx else None,
            "sell_out_ref": r[idx["SELL OUT"]] if "SELL OUT" in idx else None,
        })

# un PDV puede repetirse varias veces en el archivo (una fila por fecha planificada);
# nos quedamos con la ultima aparicion para los atributos "de cliente" (nit, zona, nombre)
pdv_atributos = {}
for r in ruteros_rows:
    pdv_atributos[r["id_punto_venta"]] = r  # ultima gana
print(f"Ruteros/CENTRO: {len(ruteros_rows)} filas planificacion, {len(pdv_atributos)} PDV distintos")

# ============================================================
# 2. regionales, canales
# ============================================================
write_csv("regionales", [{"nombre": "CENTRO"}], ["nombre"])
write_csv("canales", [{"nombre": "FERRETERO"}], ["nombre"])

# ============================================================
# 3. zonas — una zona pertenece al CLIENTE, no a la ruta (una ruta cubre 5-9 zonas)
# ============================================================
zonas_vistas = {}
for r in pdv_atributos.values():
    if r["zona"]:
        zonas_vistas.setdefault(r["zona"], r["cod_zona"])
zonas_rows = [
    {"codigo_zona": cod, "nombre": nombre, "regional_nombre": "CENTRO", "ciudad": ""}
    for nombre, cod in sorted(zonas_vistas.items())
]
write_csv("zonas", zonas_rows, ["codigo_zona", "nombre", "regional_nombre", "ciudad"])

# ============================================================
# 4. rutas — zona_id se deja sin asignar (una ruta cubre muchas zonas, el
#    esquema modela zona_id como singular; no forzamos un valor incorrecto)
# ============================================================
write_csv("rutas", [{"codigo_ruta": r, "activa": "true"} for r in CENTRO_RUTAS], ["codigo_ruta", "activa"])

print("\nOK fase 1 (rutero + reglas base). Continua con vendedores y clientes.")

# ============================================================
# 5. vendedores — SGI (ASESOR/SUPERVISOR) y sell-out (ASM/MERCAIMPULSADOR)
#    NO se fusionan: no existe llave confiable entre los dos sistemas (se
#    probo cruce por nombre exacto, solo 4 de 13 coinciden literal). Se
#    cargan como dos conjuntos separados, marcados por `_fuente`, hasta que
#    alguien de negocio confirme equivalencias.
# ============================================================
import csv as _csv

# sell-out trunca sistematicamente el nombre completo de SGI (le quita el
# primer nombre y/o el segundo apellido). Confirmado con el usuario 2026-07-31:
# las 5 parejas coinciden en la misma ruta en ambos sistemas ademas del nombre.
NOMBRE_CANONICO = {
    "BRANDON ALEXIS GAONA": "BRANDON ALEXIS GAONA GARZON",
    "CARLOS ANDRES RUIZ": "CARLOS ANDRES RUIZ SUAREZ",
    "TATIANA SALGADO": "JESSICA TATIANA SALGADO LINARES",
    "SANDRA PATRICIA SAAVEDRA": "SANDRA PATRICIA SAAVEDRA GUTIERREZ",
    "SEBASTIAN TOBARIA": "SEBASTIAN CAMILO TOBARIA ROJAS",
}

asesores_sgi = {}
supervisores_sgi = set()
asesor_ruta_fechas = defaultdict(lambda: {"desde": None, "hasta": None})
for path in sorted(glob.glob(f"{BASE}/sgi/*.csv")):
    with open(path, encoding="latin-1", newline="") as f:
        reader = _csv.reader(f, delimiter=";")
        header = next(reader)
        idx = {h: i for i, h in enumerate(header)}
        for row in reader:
            ruta = row[idx["CODIGO CLIENTE ASESOR"]].strip()
            if ruta not in CENTRO_RUTAS:
                continue
            asesor = row[idx["ASESOR"]].strip()
            sup = row[idx["SUPERVISOR"]].strip()
            if asesor:
                asesores_sgi[asesor] = sup or None
            if sup:
                supervisores_sgi.add(sup)
            fecha_raw = row[idx["FECHA INICIAL"]].strip()
            if asesor and fecha_raw:
                fecha = fecha_raw[:10]  # 'YYYY-MM-DD HH:MM:SS' -> 'YYYY-MM-DD'
                key = (asesor, ruta)
                d = asesor_ruta_fechas[key]
                if d["desde"] is None or fecha < d["desde"]:
                    d["desde"] = fecha
                if d["hasta"] is None or fecha > d["hasta"]:
                    d["hasta"] = fecha

wb = openpyxl.load_workbook(f"{BASE}/Ventas/sell out.xlsx", read_only=True, data_only=True)
ws = wb.worksheets[0]
rows = ws.iter_rows(values_only=True)
header = next(rows)
idx = {h: i for i, h in enumerate(header)}
merc_sellout = set()
asm_sellout = set()
for r in rows:
    if r[idx["CODIGO DE RUTA"]] not in CENTRO_RUTAS:
        continue
    merc = r[idx["MERCAIMPULSADOR"]]
    asm = r[idx["ASM"]]
    if merc and merc != "VACANTE":
        merc_sellout.add(NOMBRE_CANONICO.get(merc, merc))
    if asm:
        asm_sellout.add(asm)

vendedores = {}  # (nombre, rol) -> dict; funde solo cuando nombre Y rol coinciden EXACTO
def add_vendedor(nombre, rol, supervisor_nombre, fuente, activo="true"):
    key = (nombre, rol)
    if key in vendedores:
        v = vendedores[key]
        if fuente not in v["_fuente"].split(" + "):
            v["_fuente"] += f" + {fuente}"
        if not v["supervisor_nombre"]:
            v["supervisor_nombre"] = supervisor_nombre
    else:
        vendedores[key] = {"nombre": nombre, "rol": rol, "supervisor_nombre": supervisor_nombre, "activo": activo, "_fuente": fuente}

# Jerarquia confirmada por el usuario (2026-07-31):
#   MERCAIMPULSADOR -> ASM (ANGELA CASTRO, vigente en esa zona) -> COORDINADOR
#   (GERSON RAUL RAMIREZ CARRILLO, coordina toda la zona en general).
# El SUPERVISOR de SGI es Gerson (coordinador), no el ASM directo de los
# mercaimpulsadores -- ese es Angela. Requiere el rol 'COORDINADOR', agregado
# en la migracion 20260731190000_agrega_rol_coordinador.sql.
COORDINADOR_NOMBRE = next(iter(supervisores_sgi))  # "GERSON RAUL RAMIREZ CARRILLO"
ASM_NOMBRE = next(iter(asm_sellout))  # "ANGELA CASTRO" -- unico valor en el alcance

for nombre, sup in asesores_sgi.items():
    add_vendedor(nombre, "MERCAIMPULSADOR", ASM_NOMBRE, "SGI_visitas")
for nombre in supervisores_sgi:
    add_vendedor(nombre, "COORDINADOR", None, "SGI_visitas (confirmado 2026-07-31: coordinador general, no ASM directo)")
for nombre in merc_sellout:
    add_vendedor(nombre, "MERCAIMPULSADOR", ASM_NOMBRE if nombre not in asm_sellout else None, "sell_out")
for nombre in asm_sellout:
    add_vendedor(nombre, "ASM", COORDINADOR_NOMBRE, "sell_out", activo="true")

vendedores_rows = list(vendedores.values())
write_csv("vendedores", vendedores_rows, ["nombre", "rol", "supervisor_nombre", "activo", "_fuente"])

# ============================================================
# 6. asignaciones_ruta — un solo tramo continuo por (asesor, ruta) observado
#    en el historico SGI. No se intenta detectar rotaciones/huecos.
# ============================================================
asign_rows = []
for (asesor, ruta), d in asesor_ruta_fechas.items():
    asign_rows.append({"codigo_ruta": ruta, "vendedor_nombre": asesor, "fecha_desde": d["desde"], "fecha_hasta": d["hasta"]})
write_csv("asignaciones_ruta", asign_rows, ["codigo_ruta", "vendedor_nombre", "fecha_desde", "fecha_hasta"])

# ============================================================
# 7. clientes — maestro de coordenadas, acotado a los 1.676 PDV de Ruteros/CENTRO
# ============================================================
coords_master = {}
wbm = openpyxl.load_workbook(f"{BASE}/coordenadas/PDV ADHESIVOS.xlsx", read_only=True)
wsm = wbm["Hoja1"]
rowsm = wsm.iter_rows(values_only=True)
headerm = next(rowsm)
for r in rowsm:
    d = dict(zip(headerm, r))
    pid = d.get("ID PUNTO DE VENTA")
    if pid is None:
        continue
    coords_master[int(pid)] = d

clientes_rows = []
sin_coordenada = []
for pid, ruteros_attr in pdv_atributos.items():
    m = coords_master.get(pid)
    lat, lon = None, None
    if pid in MANUAL_COORDS:
        lat, lon = MANUAL_COORDS[pid]
    elif m is not None:
        lat_raw, lon_raw = m.get("LATITUD"), m.get("LONGITUD")
        lat_c, lon_c = fix_scale(lat_raw, LAT_BOUND), fix_scale(lon_raw, LON_BOUND)
        if lat_c is not None and lon_c is not None:
            if LAT_MIN <= lat_c <= LAT_MAX and LON_MIN <= lon_c <= LON_MAX:
                lat, lon = lat_c, lon_c
            elif LAT_MIN <= lat_c <= LAT_MAX and lon_c > 0 and LON_MIN <= -lon_c <= LON_MAX:
                lat, lon = lat_c, -lon_c
    if lat is None:
        sin_coordenada.append(pid)

    clientes_rows.append({
        "id_punto_sgi": pid,
        "nit": ruteros_attr["nit"],
        "razon_social": (m.get("PUNTO VENTA") if m else ruteros_attr["nombre"]) or ruteros_attr["nombre"],
        "direccion": m.get("DIRECCIÓN") if m else None,
        "barrio": m.get("BARRIO") if m else None,
        "zona_nombre": ruteros_attr["zona"],
        "canal_nombre": "FERRETERO",
        "tiene_rut": "false",
        "latitud": lat,
        "longitud": lon,
        "origen": "SGI",
        "estado": "ACTIVO",
    })

write_csv("clientes", clientes_rows, [
    "id_punto_sgi", "nit", "razon_social", "direccion", "barrio", "zona_nombre",
    "canal_nombre", "tiene_rut", "latitud", "longitud", "origen", "estado",
])
print(f"  (de esos, {len(sin_coordenada)} sin coordenada todavia: {sin_coordenada})")

print("\nOK fase 2 (vendedores, asignaciones, clientes).")

# ============================================================
# 8. rutas_puntos — planificacion tal como viene en Ruteros/CENTRO
# ============================================================
puntos_rows = []
sin_fecha = 0
sin_orden = 0
fecha_invalida = 0
for file_pos, r in enumerate(ruteros_rows):
    fecha = r["fecha_ejecucion"]
    orden = r["orden"]
    if fecha is None:
        sin_fecha += 1
        continue
    if orden is None:
        sin_orden += 1
        continue
    if not hasattr(fecha, "strftime"):
        # celda con un numero crudo en vez de fecha (dato corrupto en el
        # Excel fuente, no un serial de Excel valido: decodificado da un
        # siglo sin sentido). Se descarta en vez de inventar una fecha.
        fecha_invalida += 1
        continue
    fecha_str = fecha.strftime("%Y-%m-%d")
    sell_out_ref = r["sell_out_ref"]
    try:
        sell_out_ref = float(sell_out_ref) if sell_out_ref is not None else None
    except (ValueError, TypeError):
        sell_out_ref = None
    puntos_rows.append({
        "codigo_ruta": r["ruta"],
        "id_punto_sgi": r["id_punto_venta"],
        "fecha_ejecucion": fecha_str,
        "orden_visita": int(orden),
        "sell_out_referencia": sell_out_ref,
        "origen": "SGI",
        "duplicado_sospechoso": "false",
        "_file_pos": file_pos,  # orden de aparicion en el Excel fuente, para desempate
    })

print(f"rutas_puntos: {sin_fecha} filas sin fecha (descartadas), {sin_orden} filas sin orden (descartadas), {fecha_invalida} con fecha corrupta -numero crudo- (descartadas)")

# 8a. eliminar duplicados EXACTOS (misma ruta+fecha+orden+PDV, filas literalmente repetidas)
vistos_exactos = set()
puntos_dedup = []
duplicados_exactos = 0
for p in puntos_rows:
    key = (p["codigo_ruta"], p["fecha_ejecucion"], p["orden_visita"], p["id_punto_sgi"])
    if key in vistos_exactos:
        duplicados_exactos += 1
        continue
    vistos_exactos.add(key)
    puntos_dedup.append(p)
puntos_rows = puntos_dedup
if duplicados_exactos:
    print(f"  {duplicados_exactos} filas 100% duplicadas (misma ruta+fecha+orden+PDV) eliminadas")

# 8b. UNIQUE(ruta_id, fecha_ejecucion, orden_visita) del esquema -- se verifico
# contra el historico real de visitas SGI: en los 3 casos anteriores al corte
# del export (2026-07-29) AMBOS PDV de cada choque si fueron visitados ese
# dia -- no es "uno esta mal", es que el archivo fuente numera dos paradas
# reales con el mismo consecutivo. Se resecuencia el dia completo (no solo
# las filas en choque) usando, en este orden: hora real de la visita ese dia
# (si el historico SGI la tiene) y si no, el orden en que aparecen en el
# Excel original. No se fabrica una visita nueva, solo se corrige la
# numeracion para que sea unica.
grupos = defaultdict(list)
for p in puntos_rows:
    grupos[(p["codigo_ruta"], p["fecha_ejecucion"])].append(p)

dias_con_choque = [g for g in grupos.values() if len({p["orden_visita"] for p in g}) < len(g)]
print(f"  {len(dias_con_choque)} dias (ruta+fecha) con choque de orden -- se resecuencian completos")

hora_visita = {}  # (ruta, pdv, fecha) -> 'HH:MM:SS' de la primera visita real ese dia
if dias_con_choque:
    fechas_afectadas = {(g[0]["codigo_ruta"], g[0]["fecha_ejecucion"]) for g in dias_con_choque}
    for path in sorted(glob.glob(f"{BASE}/sgi/*.csv")):
        with open(path, encoding="latin-1", newline="") as f:
            reader = _csv.reader(f, delimiter=";")
            header = next(reader)
            idx = {h: i for i, h in enumerate(header)}
            for row in reader:
                ruta = row[idx["CODIGO CLIENTE ASESOR"]].strip()
                fecha_ini = row[idx["FECHA INICIAL"]].strip()
                if not fecha_ini or (ruta, fecha_ini[:10]) not in fechas_afectadas:
                    continue
                pid_raw = row[idx["ID PV"]].strip()
                if not pid_raw:
                    continue
                key = (ruta, int(pid_raw), fecha_ini[:10])
                hora = fecha_ini[11:19]
                if key not in hora_visita or hora < hora_visita[key]:
                    hora_visita[key] = hora

conflictos_rows = []
for g in dias_con_choque:
    ruta, fecha = g[0]["codigo_ruta"], g[0]["fecha_ejecucion"]
    for p in g:
        p["duplicado_sospechoso"] = "true"
        conflictos_rows.append({"codigo_ruta": ruta, "fecha_ejecucion": fecha, "orden_original": p["orden_visita"], "id_punto_sgi": p["id_punto_sgi"]})
    g.sort(key=lambda p: (hora_visita.get((ruta, p["id_punto_sgi"], fecha), "99:99:99"), p["_file_pos"]))
    for i, p in enumerate(g, start=1):
        p["orden_visita"] = i

if conflictos_rows:
    write_csv("_rutas_puntos_resecuenciados", conflictos_rows, ["codigo_ruta", "fecha_ejecucion", "orden_original", "id_punto_sgi"])

# revalidar
claves = defaultdict(list)
for p in puntos_rows:
    claves[(p["codigo_ruta"], p["fecha_ejecucion"], p["orden_visita"])].append(p["id_punto_sgi"])
choques_restantes = {k: v for k, v in claves.items() if len(v) > 1}
print(f"  choques restantes tras resecuenciar: {len(choques_restantes)}")

for p in puntos_rows:
    del p["_file_pos"]

write_csv("rutas_puntos", puntos_rows, ["codigo_ruta", "id_punto_sgi", "fecha_ejecucion", "orden_visita", "sell_out_referencia", "origen", "duplicado_sospechoso"])

print("\nOK fase 3 (rutas_puntos).")

# ============================================================
# 9. visitas — SGI, acotado a PDV que SI estan en el rutero activo (clientes.csv).
#    Remapeo de ESTADO real (14 valores) -> visitas.resultado (CHECK de 4
#    valores) es una inferencia de negocio, no un mapeo oficial. Se preserva
#    el valor real de SGI en `_estado_real_sgi` para no perder informacion.
# ============================================================
ESTADO_A_RESULTADO = {
    "OK": "VISITADO",
    "EJECUCION EN PDV": "VISITADO",
    "PDV CERRADO": "CERRADO",
    "PDV NO EXISTE": "CERRADO",
    "DIRECCION ERRADA": "NO_VISITADO",
    "ENCARGADO PDV NO DISPONIBLE": "NO_VISITADO",
    "CAMBIO DE RUTA POR SOLICITUD ASM": "NO_VISITADO",
    "CAMBIO DE RUTA POR TOMA PDV": "NO_VISITADO",
    "CAMBIO DE RUTA ACOMPAÑAMIENTO VENDEDOR": "NO_VISITADO",
    "EVENTO DISTRIBUIDOR": "NO_VISITADO",
    "VACANTE": "NO_VISITADO",
    "PERMISO O CALAMIDAD ESF": "NO_VISITADO",
    "REUNION EFICACIA Y/O HENKEL": "NO_VISITADO",
    "REUNION HENKEL": "NO_VISITADO",
    "NO ALCANZÓ EL TIEMPO": "NO_VISITADO",
}
pdv_activos = set(pdv_atributos.keys())

visitas_rows = []
fuera_de_alcance = 0
estado_desconocido = Counter()
for path in sorted(glob.glob(f"{BASE}/sgi/*.csv")):
    with open(path, encoding="latin-1", newline="") as f:
        reader = _csv.reader(f, delimiter=";")
        header = next(reader)
        idx = {h: i for i, h in enumerate(header)}
        for row in reader:
            ruta = row[idx["CODIGO CLIENTE ASESOR"]].strip()
            if ruta not in CENTRO_RUTAS:
                continue
            pid_raw = row[idx["ID PV"]].strip()
            if not pid_raw:
                continue
            pid = int(pid_raw)
            if pid not in pdv_activos:
                fuera_de_alcance += 1
                continue
            estado = row[idx["ESTADO"]].strip()
            resultado = ESTADO_A_RESULTADO.get(estado)
            if resultado is None:
                estado_desconocido[estado] += 1
                resultado = "NO_VISITADO"
            visitas_rows.append({
                "codigo_ruta": ruta,
                "id_punto_sgi": pid,
                "vendedor_nombre": row[idx["ASESOR"]].strip() or None,
                "fecha_hora_visita": row[idx["FECHA INICIAL"]].strip() or None,
                "resultado": resultado,
                "pedido_generado": "false",
                "observacion": row[idx["COMENTARIO"]].strip() or None,
                "_estado_real_sgi": estado,
            })

print(f"visitas: {len(visitas_rows)} filas en alcance, {fuera_de_alcance} descartadas (PDV fuera del rutero activo de julio)")
if estado_desconocido:
    print("  ESTADO sin mapeo (se forzo NO_VISITADO):", estado_desconocido)

write_csv("visitas", visitas_rows, [
    "codigo_ruta", "id_punto_sgi", "vendedor_nombre", "fecha_hora_visita",
    "resultado", "pedido_generado", "observacion", "_estado_real_sgi",
])

print("\nOK fase 4 (visitas).")

# ============================================================
# 10. Catalogo de productos: marcas, categorias, subcategorias, productos
#     Fuente: Ventas/sell out.xlsx, acotado a las 5 rutas CENTRO.
#     `distribuidores`, `estados_pedido`, `estados_producto`,
#     `causales_no_entrega` quedan VACIOS: esos campos estan 0% poblados en
#     sell-out para CENTRO (verificado, no es un descuido).
# ============================================================
wb = openpyxl.load_workbook(f"{BASE}/Ventas/sell out.xlsx", read_only=True, data_only=True)
ws = wb.worksheets[0]
rows = ws.iter_rows(values_only=True)
header = next(rows)
idx = {h: i for i, h in enumerate(header)}

marcas_vistas = set()
categorias_vistas = set()
subcat_a_categoria = defaultdict(Counter)  # subcategoria -> categoria mas frecuente
producto_desc = defaultdict(Counter)  # cod_producto -> descripciones vistas
producto_marca = {}
producto_subcat = {}
producto_sbu = {}

sellout_full_rows = []  # para deduplicar y construir ventas.csv despues

for r in rows:
    if r[idx["CODIGO DE RUTA"]] not in CENTRO_RUTAS:
        continue
    sellout_full_rows.append(r)
    marca = r[idx["MARCA"]]
    cat = r[idx["CATEGORIA "]]
    subcat = r[idx["SUBCATEGORIA "]]
    sbu = r[idx["SBU"]]
    cp = r[idx["COD PRODUCTO"]]
    desc = r[idx["DESCRIPCION PRODUCTO"]]
    if marca:
        marcas_vistas.add(marca)
    if cat:
        categorias_vistas.add(cat)
    if subcat and cat:
        subcat_a_categoria[subcat][cat] += 1
    if cp is not None:
        cp = str(cp).strip()
        if desc:
            producto_desc[cp][desc] += 1
        if marca:
            producto_marca[cp] = marca
        if subcat:
            producto_subcat[cp] = subcat
        if sbu:
            producto_sbu[cp] = sbu

write_csv("marcas", [{"nombre": m} for m in sorted(marcas_vistas)], ["nombre"])
write_csv("categorias", [{"nombre": c} for c in sorted(categorias_vistas)], ["nombre"])

subcat_rows = [
    {"nombre": sc, "categoria_nombre": cats.most_common(1)[0][0]}
    for sc, cats in subcat_a_categoria.items()
]
write_csv("subcategorias", subcat_rows, ["nombre", "categoria_nombre"])

productos_rows = []
for cp, descs in producto_desc.items():
    productos_rows.append({
        "cod_producto": cp,
        "descripcion": descs.most_common(1)[0][0],
        "marca_nombre": producto_marca.get(cp),
        "subcategoria_nombre": producto_subcat.get(cp),
        "sbu": producto_sbu.get(cp),
        "activo": "true",
    })
write_csv("productos", productos_rows, ["cod_producto", "descripcion", "marca_nombre", "subcategoria_nombre", "sbu", "activo"])
write_csv("distribuidores", [], ["nombre"])
write_csv("estados_pedido", [], ["nombre"])
write_csv("estados_producto", [], ["nombre"])
write_csv("causales_no_entrega", [], ["nombre"])

print(f"  ({len(producto_desc)} cod_producto; {sum(1 for d in producto_desc.values() if len(d) > 1)} con mas de 1 descripcion en la fuente -- se tomo la mas frecuente)")

print("\nOK fase 5 (catalogo de productos).")

# ============================================================
# 11. ventas — dedupe por fila completa + join a clientes por NIT
# ============================================================
# NIT mal digitado en sell-out, confirmado por el usuario 2026-07-31: el NIT
# correcto de OMAR EDUARDO SEPULVEDA FLOREZ es 807967566 (el que aparece en
# ESF-D-010); el 80796756 que aparece bajo ESF-D-007 es el mismo mal
# digitado y debe consolidarse ahi, con ruta ESF-D-010.
NIT_CORRECTIONS = {
    "80796756": ("807967566", "ESF-D-010"),
}

nit_a_id_punto = {a["nit"]: pid for pid, a in pdv_atributos.items() if a["nit"]}

vistos_full_row = set()
ventas_rows = []
duplicados_saltados = 0
sin_producto = 0
for r in sellout_full_rows:
    if r in vistos_full_row:
        duplicados_saltados += 1
        continue
    vistos_full_row.add(r)

    cp = r[idx["COD PRODUCTO"]]
    if cp is None:
        sin_producto += 1
        continue
    cp = str(cp).strip()

    nit = norm_nit(r[idx["NIT"]])
    ruta_venta = r[idx["CODIGO DE RUTA"]]
    if nit in NIT_CORRECTIONS:
        nit, ruta_venta = NIT_CORRECTIONS[nit]
    id_punto = nit_a_id_punto.get(nit)

    fecha_real = r[idx["FECHA REAL PEDIDO"]]
    fecha_aproximada = False
    if fecha_real:
        fecha_pedido = fecha_real.strftime("%Y-%m-%d") if hasattr(fecha_real, "strftime") else str(fecha_real)[:10]
    else:
        anio, mes = r[idx["AÑO"]], r[idx["MES"]]
        mes_num = MES_NUM.get(mes, 1)
        fecha_pedido = f"{anio}-{mes_num:02d}-01"
        fecha_aproximada = True

    def to_float(v):
        try:
            return float(v) if v is not None else None
        except (ValueError, TypeError):
            return None

    ventas_rows.append({
        "codigo_ruta": ruta_venta,
        "nit": nit,
        "id_punto_sgi": id_punto,
        "vendedor_nombre": NOMBRE_CANONICO.get(r[idx["MERCAIMPULSADOR"]], r[idx["MERCAIMPULSADOR"]]) if r[idx["MERCAIMPULSADOR"]] not in (None, "VACANTE") else None,
        "cod_producto": cp,
        "canal_venta": "DISTRIBUIDOR",
        "fecha_pedido": fecha_pedido,
        "_fecha_aproximada_al_mes": str(fecha_aproximada).lower(),
        "cantidad_vendida": to_float(r[idx["CANTIDAD DISTRIBUIDOR"]]) or 0,
        "precio_unitario_sugerido": to_float(r[idx["PRECIO CON IVA"]]),
        "valor_venta_general": to_float(r[idx["TOTAL CON IVA"]]),
        "extraruta": "false",
        "fuente": "SELL_OUT",
    })

print(f"ventas: {len(ventas_rows)} filas (de {len(sellout_full_rows)} originales; "
      f"{duplicados_saltados} duplicadas exactas descartadas, {sin_producto} sin COD PRODUCTO descartadas)")
con_cliente = sum(1 for v in ventas_rows if v["id_punto_sgi"])
print(f"  {con_cliente} ({100*con_cliente/len(ventas_rows):.1f}%) resuelven a un cliente conocido por NIT; el resto queda con cliente_id NULL")

write_csv("ventas", ventas_rows, [
    "codigo_ruta", "nit", "id_punto_sgi", "vendedor_nombre", "cod_producto", "canal_venta",
    "fecha_pedido", "_fecha_aproximada_al_mes", "cantidad_vendida", "precio_unitario_sugerido",
    "valor_venta_general", "extraruta", "fuente",
])

print("\nOK fase 6 (ventas).")

# ============================================================
# 12. Segmentacion de potencial para los NIT sin cliente conocido (punto 6,
#     retomado 2026-07-31). Es informativo -- no hay tabla en el esquema para
#     "prospectos"; se calcula sobre el ventas.csv YA deduplicado (no el
#     sell-out crudo) para que sea consistente con lo que de verdad se va a
#     cargar. NIT '1' (CLIENTE MOSTRADOR NC, cliente generico sin NIT real)
#     se excluye explicitamente.
# ============================================================
HOY = 2026 * 12 + 7  # julio 2026

sin_cliente = defaultdict(lambda: {"valor_total": 0.0, "periodos": set(), "nombre": Counter(), "ruta": Counter()})
for v in ventas_rows:
    if v["id_punto_sgi"] or v["nit"] == "1":
        continue
    anio, mes = (int(x) for x in v["fecha_pedido"].split("-")[:2])
    d = sin_cliente[v["nit"]]
    d["valor_total"] += v["valor_venta_general"] or 0
    d["periodos"].add(anio * 12 + mes)
    d["ruta"][v["codigo_ruta"]] += 1

valores = sorted(d["valor_total"] for d in sin_cliente.values())
mediana = valores[len(valores) // 2] if valores else 0

potencial_rows = []
for nit, d in sin_cliente.items():
    recencia = HOY - max(d["periodos"])
    valor_alto = d["valor_total"] >= mediana
    if recencia <= 6 and valor_alto:
        segmento = "ALTO"
    elif recencia <= 12 and (valor_alto or len(d["periodos"]) >= 3):
        segmento = "MEDIO"
    elif recencia > 12 and len(d["periodos"]) <= 1 and not valor_alto:
        segmento = "BAJO"
    else:
        segmento = "MEDIO"
    potencial_rows.append({
        "nit": nit,
        "ruta_mas_frecuente": d["ruta"].most_common(1)[0][0],
        "valor_total_acumulado": round(d["valor_total"], 2),
        "meses_activos": len(d["periodos"]),
        "meses_desde_ultima_compra": recencia,
        "segmento_potencial": segmento,
    })

conteo_seg = Counter(p["segmento_potencial"] for p in potencial_rows)
print(f"\nSegmentacion de potencial ({len(potencial_rows)} NIT sin cliente conocido, excluyendo NIT '1'):")
for seg in ("ALTO", "MEDIO", "BAJO"):
    n = conteo_seg.get(seg, 0)
    print(f"  {seg}: {n} ({100*n/len(potencial_rows):.1f}%)" if potencial_rows else f"  {seg}: 0")

potencial_rows.sort(key=lambda p: (-{"ALTO": 2, "MEDIO": 1, "BAJO": 0}[p["segmento_potencial"]], -p["valor_total_acumulado"]))
write_csv("_ventas_clientes_potenciales", potencial_rows, [
    "nit", "ruta_mas_frecuente", "valor_total_acumulado", "meses_activos",
    "meses_desde_ultima_compra", "segmento_potencial",
])

concentracion_ruta = Counter(p["ruta_mas_frecuente"] for p in potencial_rows if p["segmento_potencial"] == "ALTO")
print(f"  ALTO potencial por ruta: {concentracion_ruta.most_common()}")

print("\nOK fase 7 (segmentacion de potencial). ETL completo para el alcance CENTRO / 5 rutas.")
