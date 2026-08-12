-- El detalle por tienda ("Ventas por ruta" -> drill-down) calculaba
-- "última compra" (y de ahí, productos de esa compra + el corte de
-- "visitas sin venta detrás") a partir de ventas.fecha_pedido crudo -- que
-- para feb-jun 2026 sigue aproximado al día 1 del mes salvo donde
-- ventas.fecha_entrega ya tiene un día real (ver
-- 20260810192927_usa_fecha_entrega_real_en_ventas_diarias.sql, que ya hizo
-- este mismo cambio para el detalle día a día de Cobertura). Esta vista se
-- había quedado sin ese ajuste. Mismo criterio: coalesce(fecha_entrega,
-- fecha_pedido), nunca se toca fecha_pedido ni ningún valor monetario.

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
  where v.cliente_id = c.cliente_id
  group by coalesce(v.fecha_entrega, v.fecha_pedido)
  order by coalesce(v.fecha_entrega, v.fecha_pedido) desc
  limit 1
) v_ultima on true
left join v_clientes_visitas_sin_venta vsv on vsv.cliente_id = c.cliente_id
left join v_clientes_racha_compra racha on racha.cliente_id = c.cliente_id
where c.estado = 'ACTIVO';

-- visitas_sin_venta comparaba contra max(fecha_pedido) -- mismo ajuste, para
-- no marcar como "visita sin venta detrás" una visita que en realidad sí
-- tuvo una venta real después, solo que fecha_pedido (el mes aproximado)
-- la mostraba antes de tiempo.
create or replace view v_clientes_visitas_sin_venta as
select
  rp.cliente_id,
  count(*) as visitas_sin_venta
from rutas_puntos rp
where not rp.duplicado_sospechoso
  and rp.fecha_ejecucion > coalesce(
    (select max(coalesce(v.fecha_entrega, v.fecha_pedido)) from ventas v where v.cliente_id = rp.cliente_id),
    '1900-01-01'::date
  )
group by rp.cliente_id;

-- Productos de "la última compra": el backend filtra
-- v_ventas_cliente_producto por (cliente_id, fecha_pedido = ultima_compra)
-- -- si esta vista se quedaba agrupando por fecha_pedido crudo mientras
-- v_clientes_resumen ya devuelve el día coalescido, el filtro dejaba de
-- encontrar match para cualquier cliente cuya última compra haya sido
-- corregida a un día real. Mismo coalesce acá, mismo nombre de columna
-- (fecha_pedido) para no tener que tocar el backend.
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
group by v.cliente_id, coalesce(v.fecha_entrega, v.fecha_pedido), p.descripcion, m.nombre;
