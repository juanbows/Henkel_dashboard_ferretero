-- Extiende v_clientes_resumen con: primera visita real, y dos señales simples
-- para las alertas del drill-down por tienda (todas calculadas, nada
-- inventado):
--   - visitas_sin_venta: cuantas visitas reales (rutas_puntos) tuvo la
--     tienda DESPUES de su ultima venta conocida (o en total, si nunca
--     compro). Muchas visitas sin venta detras = foco de atencion.
--   - meses_consecutivos_comprando: largo de la racha de meses seguidos
--     con al menos una venta, terminando en el mes de su ultima compra
--     (gaps-and-islands sobre ventas.fecha_pedido agrupado por mes).
--     Racha larga = cliente con momentum para impulsar.
-- Los umbrales para convertir estos numeros en un badge visual se deciden
-- en el frontend (mas facil de ajustar sin migracion).

create or replace view v_clientes_racha_compra as
with meses_cliente as (
  select distinct cliente_id, date_trunc('month', fecha_pedido)::date as mes
  from ventas
  where cliente_id is not null
),
numerado as (
  select cliente_id, mes,
    row_number() over (partition by cliente_id order by mes) as rn
  from meses_cliente
),
grupos as (
  select cliente_id, mes,
    (extract(year from mes)::int * 12 + extract(month from mes)::int) - rn as grupo
  from numerado
),
rachas as (
  select cliente_id, grupo, count(*) as largo_racha, max(mes) as fin_racha
  from grupos
  group by cliente_id, grupo
)
select distinct on (cliente_id)
  cliente_id, largo_racha as meses_consecutivos_comprando
from rachas
order by cliente_id, fin_racha desc;

create or replace view v_clientes_visitas_sin_venta as
select
  rp.cliente_id,
  count(*) as visitas_sin_venta
from rutas_puntos rp
where not rp.duplicado_sospechoso
  and rp.fecha_ejecucion > coalesce(
    (select max(v.fecha_pedido) from ventas v where v.cliente_id = rp.cliente_id),
    '1900-01-01'::date
  )
group by rp.cliente_id;

-- create or replace no permite insertar una columna en medio de las
-- existentes (solo agregar al final) -- hace falta drop+create.
drop view if exists v_clientes_resumen;
create view v_clientes_resumen as
select
  c.cliente_id,
  c.razon_social as nombre,
  c.direccion,
  z.nombre as zona,
  rp_ultima.codigo_ruta,
  rp_primera.fecha_ejecucion as primera_visita,
  rp_ultima.fecha_ejecucion as ultima_visita,
  v_ultima.fecha_pedido as ultima_compra,
  v_ultima.monto as monto_ultima_compra,
  coalesce(vsv.visitas_sin_venta, 0) as visitas_sin_venta,
  coalesce(racha.meses_consecutivos_comprando, 0) as meses_consecutivos_comprando
from clientes c
left join zonas z on z.zona_id = c.zona_id
left join lateral (
  select r.codigo_ruta, rp.fecha_ejecucion
  from rutas_puntos rp
  join rutas r on r.ruta_id = rp.ruta_id
  where rp.cliente_id = c.cliente_id and not rp.duplicado_sospechoso
  order by rp.fecha_ejecucion desc
  limit 1
) rp_ultima on true
left join lateral (
  select rp.fecha_ejecucion
  from rutas_puntos rp
  where rp.cliente_id = c.cliente_id and not rp.duplicado_sospechoso
  order by rp.fecha_ejecucion asc
  limit 1
) rp_primera on true
left join lateral (
  select v.fecha_pedido, sum(v.valor_venta_general) as monto
  from ventas v
  where v.cliente_id = c.cliente_id
  group by v.fecha_pedido
  order by v.fecha_pedido desc
  limit 1
) v_ultima on true
left join v_clientes_visitas_sin_venta vsv on vsv.cliente_id = c.cliente_id
left join v_clientes_racha_compra racha on racha.cliente_id = c.cliente_id
where c.estado = 'ACTIVO';
