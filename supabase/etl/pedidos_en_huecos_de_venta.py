#!/usr/bin/env python3
"""Pedidos gestionados como venta, SOLO donde no hay sell-out (2026-11-11).

Decisión del usuario (2026-11-11): donde una ruta no tiene venta de sell-out en
un mes, se muestra lo que trae el Consolidado de pedidos gestionados como si
fuera venta, sin exigir que el pedido esté entregado o confirmado. Donde ya
hay sell-out no se agrega nada: los pedidos repiten buena parte de esa misma
venta y se contaría dos veces.

Fuente: Ventas/Consolidado pedidos gestionados.xlsx, hoja CONSOLIDADO (la hoja
"2025" es la misma información de 2025, no se suma).

Cada fila entra a `ventas` con fuente = 'PEDIDO'. Las vistas de venta cuentan
SELL_OUT + PEDIDO (migración 20261111120000). El SQL generado vuelve a revisar
en la base, al ejecutarse, que la ruta-mes no tenga sell-out: correrlo dos
veces no duplica.

Enlaces (sin crear clientes nuevos; el SQL no lleva nombres ni NIT):
  tienda   ID_SUCURSAL = clientes.id_punto_sgi; si no, NIT (con o sin dígito de
           verificación) cuando resuelve a una sola tienda. Sin enlace queda
           cliente_id NULL: la venta cuenta para la ruta, no para una tienda.
  producto EAN = productos.cod_producto (con o sin cero inicial); si no,
           producto_id NULL y el nombre en producto_descripcion_libre.
  fecha    FECHA_CAPTURA si cae en el mes de la fila; si no, el día 1 del mes.
Filas idénticas dentro del archivo se cuentan una vez.

Uso:
  python3 supabase/etl/pedidos_en_huecos_de_venta.py \\
      --catalogos /fuera/catalogos.json --sellout /fuera/sellout.json \\
      --sql supabase/etl/cargas_incrementales/20261111_pedidos_en_huecos_de_venta.sql
  catalogos.json: {clientes:[[id,id_punto_sgi,nit]], productos:[[id,cod,desc]],
                   distribuidores:[{distribuidor_id,nombre}], rutas:[[id,codigo]]}
  sellout.json:   [[codigo_ruta, "YYYY-MM", valor]] venta SELL_OUT ya cargada
"""

import argparse
import collections
import json
import re
from datetime import date, datetime

import openpyxl

ARCHIVO = "Ventas/Consolidado pedidos gestionados.xlsx"


def solo_digitos(x) -> str:
    return re.sub(r"\D", "", str(x or "")).lstrip("0")


def pesos(v: float) -> str:
    return f"${v:,.0f}".replace(",", ".")


def lit(v):
    if v is None:
        return "null"
    if isinstance(v, (int, float)):
        return repr(v)
    return "'" + str(v).replace("'", "''") + "'"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--catalogos", required=True)
    ap.add_argument("--sellout", required=True)
    ap.add_argument("--sql", required=True)
    a = ap.parse_args()

    cat = json.load(open(a.catalogos))
    rutas = {c: i for i, c in cat["rutas"]}
    por_sgi = {str(s).strip(): c for c, s, _ in cat["clientes"] if s}
    por_nit = collections.defaultdict(set)
    for c, _, n in cat["clientes"]:
        d = solo_digitos(n)
        if len(d) >= 6:
            por_nit[d].add(c)
            if len(d) == 10:
                por_nit[d[:9]].add(c)  # sin dígito de verificación
    por_ean = {}
    for p, cod, _ in cat["productos"]:
        d = solo_digitos(cod)
        if d:
            por_ean.setdefault(d, p)
    dist = {d["nombre"].upper(): d["distribuidor_id"] for d in cat["distribuidores"]}
    con_sellout = {(r, m) for r, m, v in json.load(open(a.sellout)) if v}

    ws = openpyxl.load_workbook(ARCHIVO, read_only=True, data_only=True)["CONSOLIDADO"]
    it = ws.iter_rows(values_only=True)
    h = [str(c).strip() if c else "" for c in next(it)]
    ix = {c: i for i, c in enumerate(h)}

    vistas = set()
    filas, stats = [], collections.Counter()
    for r in it:
        if r[ix["AÑO"]] is None:
            continue
        m = re.match(r"(\d+)", str(r[ix["MES"]]))
        if not m:
            continue
        anio, num = int(r[ix["AÑO"]]), int(m.group(1))
        mes = f"{anio}-{num:02d}"
        ruta = str(r[ix["CODIGO DE RUTA"]] or "").strip()
        if ruta not in rutas:
            stats["ruta_fuera_de_la_base"] += 1
            continue
        if (ruta, mes) in con_sellout:
            stats["mes_con_sellout_no_se_toca"] += 1
            continue
        clave = tuple(r)
        if clave in vistas:
            stats["duplicada_exacta"] += 1
            continue
        vistas.add(clave)

        sgi = solo_digitos(r[ix["ID_SUCURSAL"]])
        cliente = por_sgi.get(sgi)
        if cliente is None:
            cands = por_nit.get(solo_digitos(r[ix["NIT"]]), set())
            cliente = next(iter(cands)) if len(cands) == 1 else None
            stats["tienda_por_nit" if cliente else "tienda_sin_enlace"] += 1
        else:
            stats["tienda_por_id_sgi"] += 1
        producto = por_ean.get(solo_digitos(r[ix["EAN"]]))
        stats["producto_por_ean" if producto else "producto_texto_libre"] += 1

        cap = r[ix["FECHA_CAPTURA"]]
        f = cap.date() if isinstance(cap, datetime) else cap if isinstance(cap, date) else None
        fecha = f if f and (f.year, f.month) == (anio, num) else date(anio, num, 1)
        ent = r[ix["FECHA ENTREGA"]]
        fent = ent.date() if isinstance(ent, datetime) else None

        def numero(c):
            try:
                return float(r[ix[c]])
            except (TypeError, ValueError, KeyError):
                return None

        filas.append({
            "ruta": ruta, "mes": mes, "cliente": cliente, "producto": producto,
            "desc": None if producto else str(r[ix["DESCRIPCION_PRODUCTO"]] or "").strip() or None,
            "dist": dist.get(str(r[ix["DISTRIBUIDOR"]] or "").strip().upper()),
            "fecha": fecha.isoformat(), "fent": fent.isoformat() if fent else None,
            "cant": numero("CANTIDAD VENDIDA"), "cent": numero("CANTIDAD ENTREGADA"),
            "precio": numero("PRECIO UNITARIO"), "valor": numero("VENTA TOTAL") or 0.0,
        })

    por_ruta_mes = collections.defaultdict(lambda: [0, 0.0])
    for f in filas:
        por_ruta_mes[(f["ruta"], f["mes"])][0] += 1
        por_ruta_mes[(f["ruta"], f["mes"])][1] += f["valor"]
    total = sum(v for _, v in por_ruta_mes.values())

    with open(a.sql, "w", encoding="utf-8") as out:
        out.write(f"""-- 2026-11-11 · Pedidos gestionados como venta, solo donde no hay sell-out.
-- ESTADO: PENDIENTE
--
-- Decisión del usuario: donde una ruta no tiene sell-out en un mes, lo que traen los
-- pedidos gestionados se muestra como venta, sin exigir entrega ni confirmación. Donde
-- ya hay sell-out NO se agrega nada, para no contar dos veces la misma venta.
-- Fuente: Ventas/Consolidado pedidos gestionados.xlsx, hoja CONSOLIDADO.
-- Generado con supabase/etl/pedidos_en_huecos_de_venta.py (reglas en su docstring).
-- Requiere la migración 20261111120000_cuenta_pedidos_en_huecos_como_venta.sql.
--
-- {len(filas):,} filas, {pesos(total)} en {len(por_ruta_mes)} ruta-meses sin sell-out:
""".replace(f"{len(filas):,}", f"{len(filas):,}".replace(",", ".")))
        for (ruta, mes), (n, v) in sorted(por_ruta_mes.items()):
            out.write(f"--   {ruta} {mes}: {n:4} filas  {pesos(v)}\n")
        out.write("--\n-- Enlaces y descartes:\n")
        for k, v in sorted(stats.items()):
            out.write(f"--   {k:28} {v}\n")
        out.write("""--
-- Sin nombres ni NIT de clientes (Ley 1581): solo cliente_id.
-- Idempotente: antes de insertar se vuelve a comprobar en la base que la ruta-mes no
-- tenga venta SELL_OUT ni PEDIDO.

begin;

create temp table _pedidos (
  codigo_ruta text, cliente_id bigint, producto_id bigint, descripcion text,
  distribuidor_id bigint, fecha_pedido date, fecha_entrega date,
  cantidad_vendida numeric, cantidad_entregada numeric, precio numeric, valor numeric
) on commit drop;

insert into _pedidos values
""")
        out.write(",\n".join(
            "(" + ", ".join(lit(x) for x in (
                f["ruta"], f["cliente"], f["producto"], f["desc"], f["dist"], f["fecha"], f["fent"],
                f["cant"], f["cent"], f["precio"], f["valor"])) + ")"
            for f in filas) + ";\n")
        out.write(f"""
insert into ventas (cliente_id, producto_id, ruta_id, distribuidor_id, canal_venta, fecha_pedido,
                    fecha_entrega, cantidad_vendida, cantidad_entregada, precio_unitario_sugerido,
                    valor_venta_general, extraruta, fuente, producto_descripcion_libre)
select p.cliente_id, p.producto_id, r.ruta_id, p.distribuidor_id, 'DIRECTO', p.fecha_pedido,
       p.fecha_entrega, p.cantidad_vendida, p.cantidad_entregada, p.precio,
       p.valor, false, 'PEDIDO', p.descripcion
from _pedidos p
join rutas r on r.codigo_ruta = p.codigo_ruta
where not exists (
  select 1 from ventas v
  where v.ruta_id = r.ruta_id
    and v.fuente in ('SELL_OUT', 'PEDIDO')
    and date_trunc('month', v.fecha_pedido) = date_trunc('month', p.fecha_pedido)
);

-- Si algo no cuadra, se aborta todo.
do $$
declare n bigint; s numeric;
begin
  select count(*), coalesce(sum(valor_venta_general), 0) into n, s from ventas where fuente = 'PEDIDO';
  if n <> {len(filas)} then raise exception 'Filas PEDIDO: % (se esperaban {len(filas)})', n; end if;
  -- cada valor se redondea a centavos al guardarse: se tolera medio centavo por fila
  if abs(s - {total:.2f}) > {len(filas) * 0.005 + 0.01:.2f} then raise exception 'Valor PEDIDO: % (se esperaba {total:.2f})', s; end if;
end $$;

commit;
""")
    print(json.dumps({"filas": len(filas), "valor": round(total), "ruta_meses": len(por_ruta_mes), **stats}, ensure_ascii=False))


if __name__ == "__main__":
    main()
