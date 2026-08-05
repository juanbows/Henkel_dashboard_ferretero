-- Ventas por ruta y por mes: agregado real, sin depender del cruce por NIT
-- (ventas.ruta_id esta 100% poblado, a diferencia de ventas.cliente_id).
create or replace view v_ventas_ruta_mes as
select
  r.codigo_ruta,
  date_trunc('month', v.fecha_pedido)::date as mes,
  sum(v.valor_venta_general) as valor_total,
  count(*) as num_filas,
  count(distinct v.cliente_id) as clientes_con_venta
from ventas v
join rutas r on r.ruta_id = v.ruta_id
group by r.codigo_ruta, date_trunc('month', v.fecha_pedido);

-- Serie diaria (todas las rutas sumadas) para el grafico de tendencia del mes.
create or replace view v_ventas_diarias as
select
  r.codigo_ruta,
  v.fecha_pedido as fecha,
  sum(v.valor_venta_general) as valor_total
from ventas v
join rutas r on r.ruta_id = v.ruta_id
group by r.codigo_ruta, v.fecha_pedido;
