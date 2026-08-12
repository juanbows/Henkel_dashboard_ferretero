-- Antes de cargar ventas de fuente GESTIONADO (VENTAS.xlsx, pedidos sin
-- confirmar de entrega -- ver 20260812_ventas_gestionadas_julio.sql),
-- blinda las 7 vistas que hoy suman TODA la tabla ventas sin distinguir
-- fuente. Sin este filtro, esos pedidos sin confirmar se mezclarian en
-- silencio con "venta real" en Cobertura, Ventas por ruta, última compra,
-- alertas y racha de compra -- justo lo que esta sesion decidio no hacer.
--
-- fuente = 'SELL_OUT' en las 7: hoy es un no-op (100% de las filas ya son
-- SELL_OUT), pero deja explicito que "venta real" en toda la app significa
-- específicamente venta confirmada por sell out, no cualquier fila de
-- ventas. GESTIONADO se muestra aparte (v_pedidos_diarios).

create or replace view v_ventas_ruta_mes as
select
  r.codigo_ruta,
  date_trunc('month', v.fecha_pedido)::date as mes,
  sum(v.valor_venta_general) as valor_total,
  count(*) as num_filas,
  count(distinct v.cliente_id) as clientes_con_venta
from ventas v
join rutas r on r.ruta_id = v.ruta_id
where v.fuente = 'SELL_OUT'
group by r.codigo_ruta, date_trunc('month', v.fecha_pedido);

create or replace view v_ventas_diarias as
select
  r.codigo_ruta,
  coalesce(v.fecha_entrega, v.fecha_pedido) as fecha,
  sum(v.valor_venta_general) as valor_total,
  count(distinct v.cliente_id) as clientes_con_venta
from ventas v
join rutas r on r.ruta_id = v.ruta_id
where v.fuente = 'SELL_OUT'
group by r.codigo_ruta, coalesce(v.fecha_entrega, v.fecha_pedido);

create or replace view v_ventas_cliente_mes as
select
  cliente_id,
  date_trunc('month', fecha_pedido)::date as mes,
  sum(valor_venta_general) as valor_total
from ventas v
where v.fuente = 'SELL_OUT'
group by cliente_id, date_trunc('month', fecha_pedido);

create or replace view v_ventas_cliente_producto as
select
  v.cliente_id,
  coalesce(v.fecha_entrega, v.fecha_pedido) as fecha_pedido,
  p.descripcion as producto,
  m.nombre as marca,
  sum(v.cantidad_vendida) as cantidad,
  sum(v.valor_venta_general) as valor
from ventas v
join productos p on p.producto_id = v.producto_id
left join marcas m on m.marca_id = p.marca_id
where v.fuente = 'SELL_OUT'
group by v.cliente_id, coalesce(v.fecha_entrega, v.fecha_pedido), p.descripcion, m.nombre;

create or replace view v_clientes_visitas_sin_venta as
select
  rp.cliente_id,
  count(*) as visitas_sin_venta
from rutas_puntos rp
where not rp.duplicado_sospechoso
  and rp.fecha_ejecucion > coalesce(
    (select max(coalesce(v.fecha_entrega, v.fecha_pedido)) from ventas v where v.cliente_id = rp.cliente_id and v.fuente = 'SELL_OUT'),
    '1900-01-01'::date
  )
group by rp.cliente_id;

create or replace view v_clientes_racha_compra as
with meses_cliente as (
  select distinct cliente_id, date_trunc('month', fecha_pedido)::date as mes
  from ventas
  where cliente_id is not null and fuente = 'SELL_OUT'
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

create or replace view v_clientes_resumen as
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
  select coalesce(v.fecha_entrega, v.fecha_pedido) as fecha_pedido, sum(v.valor_venta_general) as monto
  from ventas v
  where v.cliente_id = c.cliente_id and v.fuente = 'SELL_OUT'
  group by coalesce(v.fecha_entrega, v.fecha_pedido)
  order by coalesce(v.fecha_entrega, v.fecha_pedido) desc
  limit 1
) v_ultima on true
left join v_clientes_visitas_sin_venta vsv on vsv.cliente_id = c.cliente_id
left join v_clientes_racha_compra racha on racha.cliente_id = c.cliente_id
where c.estado = 'ACTIVO';

-- Pedidos gestionados (fuente GESTIONADO): NO es venta confirmada -- se
-- muestra por separado, nunca sumado a v_ventas_diarias/valor_total. Sin
-- fecha_pedido aproximada para estas filas: siempre traen su propia
-- FECHA DE ENTREGA real, no hace falta coalesce ni dia-1.
create or replace view v_pedidos_gestionados_diarios as
select
  r.codigo_ruta,
  v.fecha_pedido as fecha,
  sum(v.valor_venta_general) as valor_total,
  count(distinct v.cliente_id) as clientes_con_pedido
from ventas v
join rutas r on r.ruta_id = v.ruta_id
where v.fuente = 'GESTIONADO'
group by r.codigo_ruta, v.fecha_pedido;
