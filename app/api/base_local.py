"""Base local del dashboard: el Excel unificado reemplaza a Supabase.

La base de Supabase se exportó el 2026-12-03 a un Excel ("base unificada",
carpeta datos/ en la raíz del repo). Este módulo lee ese Excel, arma con él
una base DuckDB local y recrea las mismas vistas que tenía Supabase
(supabase/migrations/), con las mismas columnas. index.py le hace las mismas
consultas que antes le hacía a Supabase (table/select/eq/in_/gte/lt/lte/
order/limit/range/execute), así que los endpoints no cambian.

Qué Excel se usa: el de la variable de entorno BASE_EXCEL si existe; si no,
el más reciente de datos/*base_unificada*.xlsx (el nombre lleva la fecha).

La primera vez (o cuando el Excel cambia) se construye la base en
datos/.cache/ — tarda unos 30 segundos. Las veces siguientes abre en el acto.

Diferencias con la base de Supabase, porque el Excel no trae esos datos:
  - Fecha de entrega: viene vacía; las vistas usan la fecha del pedido, igual
    que hacía Supabase cuando la entrega estaba vacía.
  - rutas_puntos.sell_out_referencia: no viene. Solo alimentaba columnas que
    la API ya no usa (v_rutero_dia.venta_total, v_ruta_puntos_historial.venta).
  - Las ventas sin producto enlazado (sin código ni marca) quedan fuera de las
    vistas por producto y por categoría, como en Supabase (join con productos).
"""

from __future__ import annotations

import datetime as dt
import decimal
import os
import re
import threading
from pathlib import Path

import duckdb
import pandas as pd

RAIZ = Path(__file__).resolve().parents[2]
CARPETA_DATOS = RAIZ / "datos"
CARPETA_CACHE = CARPETA_DATOS / ".cache"

# Subir este número obliga a reconstruir la base aunque el Excel no cambie
# (por ejemplo, si se corrige la definición de una vista).
VERSION_ESQUEMA = 1

# Venta = sell-out del distribuidor + pedidos que llenan ruta-meses sin
# sell-out (decisión del 2026-11-11). GESTIONADO nunca cuenta como venta.
VENTA = "v.fuente in ('SELL_OUT', 'PEDIDO')"


def ubicar_excel() -> Path:
    if os.environ.get("BASE_EXCEL"):
        ruta = Path(os.environ["BASE_EXCEL"]).expanduser()
        if not ruta.is_absolute():
            ruta = RAIZ / ruta
        if not ruta.exists():
            raise FileNotFoundError(f"BASE_EXCEL apunta a {ruta}, que no existe")
        return ruta
    candidatos = sorted(CARPETA_DATOS.glob("*base_unificada*.xlsx"))
    candidatos = [c for c in candidatos if not c.name.startswith("~$")]
    if not candidatos:
        raise FileNotFoundError(
            f"No se encontró la base unificada en {CARPETA_DATOS} "
            "(se espera un archivo *base_unificada*.xlsx)"
        )
    return candidatos[-1]


# ---------------------------------------------------------------------------
# Lectura del Excel
# ---------------------------------------------------------------------------

def _texto_entero(serie: pd.Series) -> pd.Series:
    """NIT, ID SGI y códigos llegan como número (900629130.0): pasan a texto
    sin decimales, como se guardaban en la base."""
    return serie.map(lambda v: None if pd.isna(v) else str(int(v)) if isinstance(v, float) else str(v))


def _fecha(serie: pd.Series) -> pd.Series:
    return pd.to_datetime(serie, errors="coerce").dt.date


def _leer_excel(ruta: Path) -> dict[str, pd.DataFrame]:
    hojas = pd.read_excel(ruta, sheet_name=["Rutas", "Tiendas", "Rutero", "Ventas"])

    r = hojas["Rutas"]
    rutas = pd.DataFrame({
        "codigo_ruta": r["Ruta"].astype(str),
        "regional": r["Regional"],
        "activa": r["Activa"].fillna("Sí").eq("Sí"),
    })

    t = hojas["Tiendas"]
    clientes = pd.DataFrame({
        "cliente_id": t["cliente_id"].astype("int64"),
        "id_sgi": _texto_entero(t["ID SGI"]),
        "nit": _texto_entero(t["NIT"]),
        "razon_social": t["Tienda"],
        "direccion": t["Dirección"],
        "barrio": t["Barrio"],
        "zona": t["Zona"],
        "regional_zona": t["Regional (zona)"],
        "origen": t["Origen"],
        "rango": t["Rango"],
        "estado": t["Estado"].fillna("ACTIVO"),
        "lat": t["Latitud"].astype("Float64"),
        "lon": t["Longitud"].astype("Float64"),
    })

    p = hojas["Rutero"]
    rutas_puntos = pd.DataFrame({
        "codigo_ruta": p["Ruta"].astype(str),
        "fecha_ejecucion": _fecha(p["Fecha"]),
        "orden_visita": p["Orden"].astype("Int64"),
        "cliente_id": p["cliente_id"].astype("Int64"),
        "origen": p["Origen"],
        "duplicado_sospechoso": p["Duplicado sospechoso"].eq("Sí"),
    })

    v = hojas["Ventas"]
    ventas = pd.DataFrame({
        "fecha_pedido": _fecha(v["Fecha pedido"]),
        "fecha_entrega": _fecha(v["Fecha entrega"]),
        "codigo_ruta": v["Ruta"].astype(str),
        "distribuidor": v["Distribuidor"],
        "cliente_id": v["cliente_id"].astype("Int64"),
        "nit": _texto_entero(v["NIT"]),
        "cod_producto": _texto_entero(v["Cód. producto"]),
        "producto": v["Producto"],
        "marca": v["Marca"],
        "categoria": v["Categoría"],
        "subcategoria": v["Subcategoría"],
        "cantidad": v["Cantidad"].astype("Int64"),
        "precio_unitario": v["Precio unitario"].astype("Float64"),
        "valor": v["Valor"].astype("Float64"),
        "fuente": v["Fuente"],
    })

    # Las columnas de texto llegan con NaN de pandas: pasan a None (NULL).
    tablas = {"rutas": rutas, "clientes": clientes, "rutas_puntos": rutas_puntos, "ventas": ventas}
    for nombre, df in tablas.items():
        for col in df.columns:
            if df[col].dtype == object:
                df[col] = df[col].where(df[col].notna(), None)
    return tablas


# ---------------------------------------------------------------------------
# Vistas (mismas columnas que las de Supabase)
# ---------------------------------------------------------------------------

VISTAS: dict[str, str] = {
    "v_rutas_resumen": f"""
        select r.codigo_ruta,
               (select count(distinct rp.cliente_id) from rutas_puntos rp
                 where rp.codigo_ruta = r.codigo_ruta) as pdv_count,
               r.regional,
               (select string_agg(distinct v.distribuidor, ', ' order by v.distribuidor)
                  from ventas v
                 where v.codigo_ruta = r.codigo_ruta and v.distribuidor is not null
                   and {VENTA}) as distribuidores
        from rutas r
        order by r.codigo_ruta
    """,
    "v_clientes_rutero": """
        select distinct rp.cliente_id, rp.codigo_ruta, r.regional,
               (c.lat is not null and c.lon is not null) as tiene_coordenada
        from rutas_puntos rp
        join rutas r on r.codigo_ruta = rp.codigo_ruta
        join clientes c on c.cliente_id = rp.cliente_id
        where c.estado = 'ACTIVO'
    """,
    "v_clientes_rutero_mes": """
        select distinct rp.cliente_id, rp.codigo_ruta,
               cast(date_trunc('month', rp.fecha_ejecucion) as date) as mes
        from rutas_puntos rp
        join rutas r on r.codigo_ruta = rp.codigo_ruta
        join clientes c on c.cliente_id = rp.cliente_id
        where c.estado = 'ACTIVO'
    """,
    # Ruta de la visita más reciente de cada cliente (la "asignación actual").
    "_ultima_ruta": """
        select rp.cliente_id,
               arg_max(rp.codigo_ruta, rp.fecha_ejecucion) as codigo_ruta,
               max(rp.fecha_ejecucion) as ultima_visita
        from rutas_puntos rp
        join rutas r on r.codigo_ruta = rp.codigo_ruta
        group by rp.cliente_id
    """,
    "v_puntos_venta": """
        select c.cliente_id, c.razon_social as nombre, c.direccion, c.zona,
               c.lon, c.lat, u.codigo_ruta
        from clientes c
        left join _ultima_ruta u on u.cliente_id = c.cliente_id
        where c.lat is not null and c.lon is not null and c.estado = 'ACTIVO'
    """,
    "v_puntos_venta_ruta_mes": """
        select distinct c.cliente_id, c.razon_social as nombre, c.direccion, c.zona,
               c.lon, c.lat, rp.codigo_ruta,
               cast(date_trunc('month', rp.fecha_ejecucion) as date) as mes
        from rutas_puntos rp
        join rutas r on r.codigo_ruta = rp.codigo_ruta
        join clientes c on c.cliente_id = rp.cliente_id
        where c.lat is not null and c.lon is not null and c.estado = 'ACTIVO'
    """,
    "v_ruta_puntos": """
        select rp.codigo_ruta, rp.fecha_ejecucion, rp.orden_visita, rp.cliente_id,
               c.razon_social as nombre, c.lon, c.lat
        from rutas_puntos rp
        join rutas r on r.codigo_ruta = rp.codigo_ruta
        join clientes c on c.cliente_id = rp.cliente_id
        where c.lat is not null and c.lon is not null
    """,
    "v_ruta_puntos_historial": """
        select rp.codigo_ruta, rp.fecha_ejecucion as fecha, rp.orden_visita, rp.cliente_id,
               c.razon_social as nombre,
               cast(null as double) as venta,
               lag(rp.fecha_ejecucion) over (partition by rp.codigo_ruta, rp.cliente_id
                                             order by rp.fecha_ejecucion) as fecha_visita_anterior,
               cast(null as double) as venta_visita_anterior
        from rutas_puntos rp
        join rutas r on r.codigo_ruta = rp.codigo_ruta
        join clientes c on c.cliente_id = rp.cliente_id
    """,
    "v_rutero_dia": """
        select rp.codigo_ruta, rp.fecha_ejecucion as fecha,
               count(*) as puntos_programados,
               0 as puntos_con_venta,
               0.0 as venta_total
        from rutas_puntos rp
        join rutas r on r.codigo_ruta = rp.codigo_ruta
        group by rp.codigo_ruta, rp.fecha_ejecucion
    """,
    "v_mejor_dia_por_ruta": """
        select codigo_ruta, fecha_ejecucion, n
        from (select rp.codigo_ruta, rp.fecha_ejecucion, count(*) as n
              from rutas_puntos rp
              join rutas r on r.codigo_ruta = rp.codigo_ruta
              group by rp.codigo_ruta, rp.fecha_ejecucion)
        qualify row_number() over (partition by codigo_ruta
                                   order by n desc, fecha_ejecucion asc) = 1
    """,
    "v_ventas_ruta_mes": f"""
        select v.codigo_ruta,
               cast(date_trunc('month', v.fecha_pedido) as date) as mes,
               round(sum(v.valor), 2) as valor_total,
               count(*) as num_filas,
               count(distinct v.cliente_id) as clientes_con_venta
        from ventas v
        join rutas r on r.codigo_ruta = v.codigo_ruta
        where {VENTA}
        group by v.codigo_ruta, date_trunc('month', v.fecha_pedido)
    """,
    "v_ventas_diarias": f"""
        select v.codigo_ruta,
               coalesce(v.fecha_entrega, v.fecha_pedido) as fecha,
               round(sum(v.valor), 2) as valor_total,
               count(distinct v.cliente_id) as clientes_con_venta
        from ventas v
        join rutas r on r.codigo_ruta = v.codigo_ruta
        where {VENTA}
        group by v.codigo_ruta, coalesce(v.fecha_entrega, v.fecha_pedido)
    """,
    "v_ventas_cliente_dia": f"""
        select v.cliente_id, v.codigo_ruta,
               coalesce(v.fecha_entrega, v.fecha_pedido) as fecha,
               c.razon_social as nombre,
               round(sum(v.valor), 2) as valor_total
        from ventas v
        join rutas r on r.codigo_ruta = v.codigo_ruta
        left join clientes c on c.cliente_id = v.cliente_id
        where {VENTA} and v.cliente_id is not null
        group by v.cliente_id, v.codigo_ruta, coalesce(v.fecha_entrega, v.fecha_pedido), c.razon_social
    """,
    "v_ventas_cliente_mes": f"""
        select v.cliente_id,
               cast(date_trunc('month', v.fecha_pedido) as date) as mes,
               round(sum(v.valor), 2) as valor_total
        from ventas v
        where {VENTA}
        group by v.cliente_id, date_trunc('month', v.fecha_pedido)
    """,
    "v_ventas_cliente_producto": f"""
        select v.cliente_id,
               coalesce(v.fecha_entrega, v.fecha_pedido) as fecha_pedido,
               v.producto, v.marca,
               sum(v.cantidad) as cantidad,
               round(sum(v.valor), 2) as valor
        from ventas v
        where {VENTA} and (v.cod_producto is not null or v.marca is not null)
        group by v.cliente_id, coalesce(v.fecha_entrega, v.fecha_pedido), v.producto, v.marca
    """,
    "v_ventas_cliente_categoria": f"""
        select v.cliente_id,
               coalesce(v.categoria, 'Sin categoría') as categoria,
               round(sum(v.valor) filter (where v.valor > 0), 2) as valor
        from ventas v
        where {VENTA} and (v.cod_producto is not null or v.marca is not null)
        group by v.cliente_id, coalesce(v.categoria, 'Sin categoría')
    """,
    "v_ventas_ruta_vigencia": f"""
        select v.codigo_ruta, min(v.fecha_pedido) as primera_venta, max(v.fecha_pedido) as ultima_venta
        from ventas v
        join rutas r on r.codigo_ruta = v.codigo_ruta
        where {VENTA}
        group by v.codigo_ruta
    """,
    "v_pedidos_gestionados_diarios": """
        select v.codigo_ruta, v.fecha_pedido as fecha,
               round(sum(v.valor), 2) as valor_total,
               count(distinct v.cliente_id) as clientes_con_pedido
        from ventas v
        join rutas r on r.codigo_ruta = v.codigo_ruta
        where v.fuente = 'GESTIONADO'
        group by v.codigo_ruta, v.fecha_pedido
    """,
    "_compras": f"""
        select v.cliente_id, coalesce(v.fecha_entrega, v.fecha_pedido) as fecha,
               sum(v.valor) as monto
        from ventas v
        where {VENTA} and v.cliente_id is not null
        group by v.cliente_id, coalesce(v.fecha_entrega, v.fecha_pedido)
    """,
    "v_clientes_visitas_sin_venta": """
        select rp.cliente_id, count(*) as visitas_sin_venta
        from rutas_puntos rp
        left join (select cliente_id, max(fecha) as ultima from _compras group by cliente_id) u
               on u.cliente_id = rp.cliente_id
        where rp.fecha_ejecucion > coalesce(u.ultima, date '1900-01-01')
        group by rp.cliente_id
    """,
    "v_clientes_racha_compra": f"""
        with meses_cliente as (
          select distinct v.cliente_id, cast(date_trunc('month', v.fecha_pedido) as date) as mes
          from ventas v
          where v.cliente_id is not null and {VENTA}
        ),
        grupos as (
          select cliente_id, mes,
                 (year(mes) * 12 + month(mes))
                   - row_number() over (partition by cliente_id order by mes) as grupo
          from meses_cliente
        ),
        rachas as (
          select cliente_id, grupo, count(*) as largo_racha, max(mes) as fin_racha
          from grupos group by cliente_id, grupo
        )
        select cliente_id, largo_racha as meses_consecutivos_comprando
        from rachas
        qualify row_number() over (partition by cliente_id order by fin_racha desc) = 1
    """,
    "v_clientes_resumen": """
        select c.cliente_id,
               c.razon_social as nombre,
               c.direccion,
               c.zona,
               u.codigo_ruta,
               pv.primera_visita,
               u.ultima_visita,
               uc.ultima_compra,
               round(uc.monto_ultima_compra, 2) as monto_ultima_compra,
               coalesce(vsv.visitas_sin_venta, 0) as visitas_sin_venta,
               coalesce(racha.meses_consecutivos_comprando, 0) as meses_consecutivos_comprando,
               c.lat,
               c.lon,
               c.nit,
               c.rango
        from clientes c
        left join _ultima_ruta u on u.cliente_id = c.cliente_id
        left join (select cliente_id, min(fecha_ejecucion) as primera_visita
                   from rutas_puntos group by cliente_id) pv on pv.cliente_id = c.cliente_id
        left join (select cliente_id, max(fecha) as ultima_compra,
                          arg_max(monto, fecha) as monto_ultima_compra
                   from _compras group by cliente_id) uc on uc.cliente_id = c.cliente_id
        left join v_clientes_visitas_sin_venta vsv on vsv.cliente_id = c.cliente_id
        left join v_clientes_racha_compra racha on racha.cliente_id = c.cliente_id
        where c.estado = 'ACTIVO'
    """,
}


def _construir(excel: Path, destino: Path) -> None:
    tablas = _leer_excel(excel)
    temporal = destino.with_suffix(".tmp")
    temporal.unlink(missing_ok=True)
    con = duckdb.connect(str(temporal))
    try:
        for nombre, df in tablas.items():
            con.register("df_origen", df)
            con.execute(f"create table {nombre} as select * from df_origen")
            con.unregister("df_origen")
        # Las vistas se guardan como tablas: la base no cambia mientras el Excel
        # no cambie, y así cada consulta de la API tarda milisegundos.
        for nombre, sql in VISTAS.items():
            con.execute(f"create table {nombre} as {sql}")
        con.execute("create table _meta (excel varchar, excel_mtime double, version integer)")
        con.execute("insert into _meta values (?, ?, ?)", [excel.name, excel.stat().st_mtime, VERSION_ESQUEMA])
        con.execute("checkpoint")
    finally:
        con.close()
    temporal.replace(destino)


def _vigente(destino: Path, excel: Path) -> bool:
    if not destino.exists():
        return False
    try:
        con = duckdb.connect(str(destino), read_only=True)
        try:
            excel_guardado, mtime, version = con.execute("select excel, excel_mtime, version from _meta").fetchone()
        finally:
            con.close()
    except Exception:
        return False
    return excel_guardado == excel.name and mtime == excel.stat().st_mtime and version == VERSION_ESQUEMA


# ---------------------------------------------------------------------------
# Interfaz de consulta (la misma que usaba index.py con Supabase)
# ---------------------------------------------------------------------------

_NOMBRE_VALIDO = re.compile(r"^[a-z_][a-z0-9_]*$")


class _Respuesta:
    def __init__(self, data: list[dict]):
        self.data = data


def _a_json(valor):
    """Mismos tipos que devolvía Supabase: fechas como 'AAAA-MM-DD'."""
    if isinstance(valor, dt.datetime):
        return valor.date().isoformat()
    if isinstance(valor, dt.date):
        return valor.isoformat()
    if isinstance(valor, decimal.Decimal):
        return float(valor)
    return valor


class _Consulta:
    def __init__(self, base: "BaseLocal", tabla: str):
        if tabla not in base.columnas:
            raise ValueError(f"No existe la vista {tabla}")
        self._base = base
        self._tabla = tabla
        self._columnas = list(base.columnas[tabla])
        self._filtros: list[str] = []
        self._params: list = []
        self._orden: list[tuple[str, bool]] = []
        self._limite: int | None = None
        self._desde = 0

    def _col(self, nombre: str) -> str:
        if not _NOMBRE_VALIDO.match(nombre) or nombre not in self._base.columnas[self._tabla]:
            raise ValueError(f"La vista {self._tabla} no tiene la columna {nombre}")
        return f'"{nombre}"'

    def _valor(self, columna: str, valor):
        tipo = self._base.columnas[self._tabla][columna]
        if tipo == "DATE" and isinstance(valor, str):
            return dt.date.fromisoformat(valor[:10])
        return valor

    def select(self, columnas: str = "*") -> "_Consulta":
        if columnas.strip() != "*":
            self._columnas = [c.strip() for c in columnas.split(",") if c.strip()]
            for c in self._columnas:
                self._col(c)
        return self

    def _comparar(self, columna: str, operador: str, valor) -> "_Consulta":
        self._filtros.append(f"{self._col(columna)} {operador} ?")
        self._params.append(self._valor(columna, valor))
        return self

    def eq(self, columna, valor):
        return self._comparar(columna, "=", valor)

    def gte(self, columna, valor):
        return self._comparar(columna, ">=", valor)

    def gt(self, columna, valor):
        return self._comparar(columna, ">", valor)

    def lte(self, columna, valor):
        return self._comparar(columna, "<=", valor)

    def lt(self, columna, valor):
        return self._comparar(columna, "<", valor)

    def in_(self, columna, valores) -> "_Consulta":
        valores = list(valores)
        if not valores:
            self._filtros.append("false")
            return self
        self._filtros.append(f"{self._col(columna)} in ({', '.join('?' for _ in valores)})")
        self._params.extend(self._valor(columna, v) for v in valores)
        return self

    def order(self, columna: str, desc: bool = False) -> "_Consulta":
        self._col(columna)
        self._orden.append((columna, desc))
        return self

    def limit(self, n: int) -> "_Consulta":
        self._limite = int(n)
        return self

    def range(self, desde: int, hasta: int) -> "_Consulta":
        self._desde = int(desde)
        self._limite = int(hasta) - int(desde) + 1
        return self

    def execute(self) -> _Respuesta:
        columnas = ", ".join(self._col(c) for c in self._columnas)
        sql = f'select {columnas} from "{self._tabla}"'
        if self._filtros:
            sql += " where " + " and ".join(self._filtros)
        # Orden pedido + todas las columnas como desempate: resultados estables
        # entre páginas (range) y entre ejecuciones.
        pedidas = {c for c, _ in self._orden}
        orden = [f'"{c}" {"desc" if d else "asc"} nulls last' for c, d in self._orden]
        orden += [f'"{c}" asc nulls last' for c in self._base.columnas[self._tabla] if c not in pedidas]
        sql += " order by " + ", ".join(orden)
        if self._limite is not None:
            sql += f" limit {self._limite}"
        if self._desde:
            sql += f" offset {self._desde}"
        filas = self._base.consultar(sql, self._params)
        return _Respuesta([
            {c: _a_json(v) for c, v in zip(self._columnas, fila)} for fila in filas
        ])


class BaseLocal:
    def __init__(self, excel: Path | None = None):
        self.excel = excel or ubicar_excel()
        CARPETA_CACHE.mkdir(parents=True, exist_ok=True)
        self.archivo = CARPETA_CACHE / f"{self.excel.stem}.duckdb"
        if not _vigente(self.archivo, self.excel):
            print(f"Construyendo la base local desde {self.excel.name} (unos 30 segundos)...", flush=True)
            _construir(self.excel, self.archivo)
            print("Base local lista.", flush=True)
        self._con = duckdb.connect(str(self.archivo), read_only=True)
        self._candado = threading.Lock()
        self.columnas: dict[str, dict[str, str]] = {}
        for (tabla,) in self._con.execute(
            "select table_name from information_schema.tables where starts_with(table_name, 'v_')"
        ).fetchall():
            tipos = self._con.execute(
                "select column_name, data_type from information_schema.columns "
                "where table_name = ? order by ordinal_position", [tabla]
            ).fetchall()
            self.columnas[tabla] = dict(tipos)

    def table(self, nombre: str) -> _Consulta:
        return _Consulta(self, nombre)

    def consultar(self, sql: str, params: list) -> list[tuple]:
        # Cada hilo de FastAPI usa su propio cursor sobre la misma base.
        with self._candado:
            cursor = self._con.cursor()
        try:
            return cursor.execute(sql, params).fetchall()
        finally:
            cursor.close()
