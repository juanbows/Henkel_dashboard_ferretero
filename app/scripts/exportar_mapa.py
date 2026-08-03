#!/usr/bin/env python3
"""Exporta puntos de venta reales (con coordenada) y una ruta de ejemplo por ESF
desde Supabase hacia app/public/data/, para que el mapa cargue datos reales sin
que el navegador necesite acceso directo a la base de datos (RLS sigue cerrado
a anon/authenticated).

Genera archivos con datos reales de clientes (nombre, direccion, coordenadas) —
por eso quedan gitignored, igual que supabase/seed/*.csv. Se regeneran corriendo
este script, no se comitean.

Uso:
    python3 app/scripts/exportar_mapa.py
"""
import json
import subprocess
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[2]
OUT_DIR = Path(__file__).resolve().parents[1] / "public" / "data"

QUERY_PUNTOS = """
select
  c.cliente_id, c.razon_social, c.direccion, z.nombre as zona,
  round(st_x(c.coordenadas)::numeric, 6) as lon,
  round(st_y(c.coordenadas)::numeric, 6) as lat,
  (select r.codigo_ruta from rutas_puntos rp join rutas r on r.ruta_id = rp.ruta_id
   where rp.cliente_id = c.cliente_id limit 1) as codigo_ruta
from clientes c
left join zonas z on z.zona_id = c.zona_id
where c.coordenadas is not null;
"""

QUERY_MEJOR_DIA = """
with conteos as (
  select r.codigo_ruta, rp.fecha_ejecucion, count(*) as n
  from rutas_puntos rp join rutas r on r.ruta_id = rp.ruta_id
  group by r.codigo_ruta, rp.fecha_ejecucion
), mejores as (
  select distinct on (codigo_ruta) codigo_ruta, fecha_ejecucion
  from conteos
  order by codigo_ruta, n desc, fecha_ejecucion asc
)
select m.codigo_ruta, m.fecha_ejecucion, rp.cliente_id, rp.orden_visita
from mejores m
join rutas r on r.codigo_ruta = m.codigo_ruta
join rutas_puntos rp on rp.ruta_id = r.ruta_id and rp.fecha_ejecucion = m.fecha_ejecucion
order by m.codigo_ruta, rp.orden_visita;
"""


def query(sql: str):
    result = subprocess.run(
        ["supabase", "db", "query", sql, "--linked", "--workdir", str(REPO_ROOT)],
        capture_output=True, text=True, check=True,
    )
    payload = json.loads(result.stdout)
    return payload["rows"]


def main():
    OUT_DIR.mkdir(parents=True, exist_ok=True)

    puntos = query(QUERY_PUNTOS)
    features = [
        {
            "type": "Feature",
            "geometry": {"type": "Point", "coordinates": [float(p["lon"]), float(p["lat"])]},
            "properties": {
                "cliente_id": p["cliente_id"],
                "nombre": p["razon_social"],
                "direccion": p["direccion"],
                "zona": p["zona"],
                "codigo_ruta": p["codigo_ruta"],
            },
        }
        for p in puntos
    ]
    geojson = {"type": "FeatureCollection", "features": features}
    (OUT_DIR / "puntos_venta.geojson").write_text(json.dumps(geojson, ensure_ascii=False))
    print(f"puntos_venta.geojson: {len(features)} puntos")

    filas = query(QUERY_MEJOR_DIA)
    rutas_dia: dict = {}
    for f in filas:
        r = rutas_dia.setdefault(f["codigo_ruta"], {"fecha": f["fecha_ejecucion"], "puntos": []})
        r["puntos"].append({"cliente_id": f["cliente_id"], "orden_visita": f["orden_visita"]})
    (OUT_DIR / "rutas_dia.json").write_text(json.dumps(rutas_dia, ensure_ascii=False))
    print(f"rutas_dia.json: {len(rutas_dia)} rutas — " + ", ".join(f"{k} ({len(v['puntos'])} pts, {v['fecha']})" for k, v in rutas_dia.items()))


if __name__ == "__main__":
    main()
