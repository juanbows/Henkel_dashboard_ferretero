-- Vistas para el drill-down por tienda (punto de venta individual) en
-- "Ventas por ruta": ultima visita, ultima compra + monto, productos de esa
-- compra, y una serie mensual real para el grafico simple del detalle.
--
-- ultima_visita sale de rutas_puntos (no de la tabla visitas) para ser
-- consistente con el resto del sistema, que ya usa rutas_puntos como fuente
-- de "cuando se visito" (ver v_ruta_puntos_historial). ultima_compra sale de
-- ventas.fecha_pedido -- cliente_id resuelve ~79% de las filas por NIT (ver
-- docs/hallazgos-visitas-sgi.md); el resto queda sin venta atribuible a un
-- cliente puntual, no se inventa.

create or replace view v_clientes_resumen as
select
  c.cliente_id,
  c.razon_social as nombre,
  c.direccion,
  z.nombre as zona,
  rp_ultima.codigo_ruta,
  rp_ultima.fecha_ejecucion as ultima_visita,
  v_ultima.fecha_pedido as ultima_compra,
  v_ultima.monto as monto_ultima_compra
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
  select v.fecha_pedido, sum(v.valor_venta_general) as monto
  from ventas v
  where v.cliente_id = c.cliente_id
  group by v.fecha_pedido
  order by v.fecha_pedido desc
  limit 1
) v_ultima on true
where c.estado = 'ACTIVO';

-- Productos de la ultima compra de un cliente (una fila por producto en esa
-- fecha) -- se filtra por cliente_id + fecha en el backend, esta vista trae
-- todas las lineas de producto por cliente+fecha para que el backend pueda
-- pedir "las de la fecha mas reciente" sin repetir el calculo del max().
create or replace view v_ventas_cliente_producto as
select
  v.cliente_id,
  v.fecha_pedido,
  p.descripcion as producto,
  m.nombre as marca,
  sum(v.cantidad_vendida) as cantidad,
  sum(v.valor_venta_general) as valor
from ventas v
join productos p on p.producto_id = v.producto_id
left join marcas m on m.marca_id = p.marca_id
group by v.cliente_id, v.fecha_pedido, p.descripcion, m.nombre;

-- Serie mensual de compras de un cliente, para el grafico simple del detalle.
create or replace view v_ventas_cliente_mes as
select
  v.cliente_id,
  date_trunc('month', v.fecha_pedido)::date as mes,
  sum(v.valor_venta_general) as valor_total
from ventas v
group by v.cliente_id, date_trunc('month', v.fecha_pedido);
