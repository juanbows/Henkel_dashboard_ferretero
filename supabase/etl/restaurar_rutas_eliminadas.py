"""Restaura rutas borradas a partir del respaldo JSON que se guardó antes de borrarlas.

El respaldo (`.claude/respaldos/*.json`, ignorado por git) tiene las filas tal como
estaban en la base: rutas, asignaciones_ruta, rutas_puntos y los clientes que solo
aparecían en esas rutas. Este script toma las rutas pedidas y escribe dos SQL:

  --completo  La transacción entera, incluido el INSERT de clientes (razón social,
              NIT, dirección). Por la Ley 1581 va fuera del repo; se ejecuta una vez
              con `db query --linked -f`.
  --publico   El mismo SQL sin ese INSERT, que queda como un comentario con la cuenta
              de filas. Es el que se comitea en cargas_incrementales/.

Se respetan los IDs originales (ruta_id, cliente_id, ruta_punto_id, asignacion_id)
con OVERRIDING SYSTEM VALUE, para que todo lo que ya los referenciaba (SQL viejos,
ventas, notas) siga apuntando bien. La transacción se aborta si alguno ya existe o si
las cuentas antes/después no cuadran.

Uso:
  python3 supabase/etl/restaurar_rutas_eliminadas.py \\
      --respaldo .claude/respaldos/rutas_papeleras_20261104.json \\
      --rutas ESF-D-001 ESF-D-002 \\
      --completo /ruta/fuera/del/repo/restaura_completo.sql \\
      --publico supabase/etl/cargas_incrementales/20261110_restaura_rutas_001_002.sql \\
      --cabecera cabecera.sql
"""

import argparse
import json
from pathlib import Path

COLUMNAS_CLIENTE = [
    "cliente_id", "id_punto_sgi", "nit", "razon_social", "direccion", "barrio",
    "zona_id", "canal_id", "tiene_rut", "coordenadas", "origen", "estado",
    "fecha_creacion", "rango",
]
SEP = ",\n"
COLUMNAS_PUNTO = [
    "ruta_punto_id", "ruta_id", "cliente_id", "fecha_ejecucion", "orden_visita",
    "sell_out_referencia", "origen", "duplicado_sospechoso",
]


def literal(valor, columna=""):
    if valor is None:
        return "null"
    if isinstance(valor, bool):
        return "true" if valor else "false"
    if isinstance(valor, (int, float)):
        return repr(valor)
    if columna == "coordenadas":
        x, y = valor["coordinates"]
        return f"st_setsrid(st_makepoint({x!r}, {y!r}), 4326)"
    texto = str(valor).replace("'", "''")
    if columna == "fecha_creacion":
        return f"'{texto}'::timestamptz"
    return f"'{texto}'"


def fila(registro, columnas):
    return "(" + ", ".join(literal(registro[c], c) for c in columnas) + ")"


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--respaldo", required=True)
    p.add_argument("--rutas", nargs="+", required=True)
    p.add_argument("--completo", required=True)
    p.add_argument("--publico", required=True)
    p.add_argument("--cabecera", help="comentario SQL que va al inicio de ambos archivos")
    a = p.parse_args()

    r = json.loads(Path(a.respaldo).read_text())
    rutas = [x for x in r["rutas"] if x["codigo_ruta"] in a.rutas]
    faltan = set(a.rutas) - {x["codigo_ruta"] for x in rutas}
    if faltan:
        raise SystemExit(f"No están en el respaldo: {sorted(faltan)}")
    ids_ruta = {x["ruta_id"] for x in rutas}

    asignaciones = [x for x in r["asignaciones"] if x["ruta_id"] in ids_ruta]
    puntos = sorted((x for x in r["rutas_puntos"] if x["ruta_id"] in ids_ruta),
                    key=lambda x: x["ruta_punto_id"])
    ids_cliente = {x["cliente_id"] for x in puntos}
    clientes = sorted((x for x in r["clientes"] if x["cliente_id"] in ids_cliente),
                      key=lambda x: x["cliente_id"])
    # Clientes de estas rutas que no se borraron (seguían en otra ruta o tenían
    # venta): deben existir hoy en la base; la llave foránea lo exige.
    ya_estaban = sorted(ids_cliente - {x["cliente_id"] for x in clientes})

    codigos = ", ".join(f"'{c}'" for c in sorted(a.rutas))
    ids_c = ", ".join(str(x["cliente_id"]) for x in clientes) or "null"
    ids_rp = ", ".join(str(x["ruta_punto_id"]) for x in puntos) or "null"
    ids_a = ", ".join(str(x["asignacion_id"]) for x in asignaciones) or "null"
    ids_r = ", ".join(str(i) for i in sorted(ids_ruta))

    inicio = f"""begin;

create temp table _antes on commit drop as
  select (select count(*) from rutas)             as rutas,
         (select count(*) from asignaciones_ruta) as asignaciones,
         (select count(*) from clientes)          as clientes,
         (select count(*) from rutas_puntos)      as puntos,
         (select count(*) from ventas)            as ventas;

do $$
begin
  if exists (select 1 from rutas where ruta_id in ({ids_r}) or codigo_ruta in ({codigos})) then
    raise exception 'La ruta ya existe: no se restaura dos veces';
  end if;
  if exists (select 1 from clientes where cliente_id in ({ids_c})) then
    raise exception 'Algún cliente a restaurar ya existe';
  end if;
  if exists (select 1 from rutas_puntos where ruta_punto_id in ({ids_rp})) then
    raise exception 'Alguna visita a restaurar ya existe';
  end if;
  if exists (select 1 from asignaciones_ruta where asignacion_id in ({ids_a})) then
    raise exception 'Alguna asignación a restaurar ya existe';
  end if;
end $$;

-- 1. Rutas
insert into rutas (ruta_id, codigo_ruta, zona_id, activa, regional_id) overriding system value values
{SEP.join(fila(x, ["ruta_id", "codigo_ruta", "zona_id", "activa", "regional_id"]) for x in rutas)};
"""

    seccion_clientes = (
        "\n-- 2. Clientes que solo estaban en estas rutas\n"
        f"insert into clientes ({', '.join(COLUMNAS_CLIENTE)}) overriding system value values\n"
        + SEP.join(fila(x, COLUMNAS_CLIENTE) for x in clientes) + ";\n"
    )
    con_coord = sum(1 for x in clientes if x["coordenadas"])
    seccion_clientes_publica = (
        "\n-- 2. Clientes que solo estaban en estas rutas\n"
        f"-- Se restauraron {len(clientes)} clientes (cliente_id "
        f"{clientes[0]['cliente_id']}-{clientes[-1]['cliente_id']}, no contiguo; "
        f"{con_coord} con coordenada) con sus valores originales, desde el respaldo.\n"
        "-- Ese INSERT trae razón social, NIT y dirección (Ley 1581): no se comitea.\n"
        "-- Corrió en la misma transacción, desde el SQL completo que genera\n"
        "-- supabase/etl/restaurar_rutas_eliminadas.py.\n"
    ) if clientes else ""

    fin = f"""
-- 3. Asignaciones
insert into asignaciones_ruta (asignacion_id, ruta_id, vendedor_id, fecha_desde, fecha_hasta) overriding system value values
{SEP.join(fila(x, ["asignacion_id", "ruta_id", "vendedor_id", "fecha_desde", "fecha_hasta"]) for x in asignaciones)};

-- 4. Visitas de rutero
insert into rutas_puntos ({", ".join(COLUMNAS_PUNTO)}) overriding system value values
{SEP.join(fila(x, COLUMNAS_PUNTO) for x in puntos)};

-- 5. Cuentas: si algo no cuadra, se aborta todo
do $$
declare a record;
begin
  select * into a from _antes;
  if (select count(*) from rutas) - a.rutas <> {len(rutas)} then raise exception 'rutas no cuadra'; end if;
  if (select count(*) from asignaciones_ruta) - a.asignaciones <> {len(asignaciones)} then raise exception 'asignaciones no cuadra'; end if;
  if (select count(*) from clientes) - a.clientes <> {len(clientes)} then raise exception 'clientes no cuadra'; end if;
  if (select count(*) from rutas_puntos) - a.puntos <> {len(puntos)} then raise exception 'rutas_puntos no cuadra'; end if;
  if (select count(*) from ventas) <> a.ventas then raise exception 'ventas cambió'; end if;
end $$;

commit;
"""
    cabecera = Path(a.cabecera).read_text() if a.cabecera else ""
    Path(a.completo).write_text(cabecera + inicio + seccion_clientes + fin)
    Path(a.publico).write_text(cabecera + inicio + seccion_clientes_publica + fin)

    print(json.dumps({
        "rutas": [(x["ruta_id"], x["codigo_ruta"]) for x in rutas],
        "asignaciones": len(asignaciones),
        "clientes": len(clientes),
        "clientes_con_coordenada": con_coord,
        "clientes_que_ya_estaban": ya_estaban,
        "rutas_puntos": len(puntos),
    }, ensure_ascii=False))


if __name__ == "__main__":
    main()
