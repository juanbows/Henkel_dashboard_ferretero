-- Venta real por cliente y dia exacto (fuente SELL_OUT), independiente del
-- rutero -- para dias con venta real pero sin visita agendada ("extra-ruta"),
-- donde v_ruta_puntos_historial no tiene fila y hoy no se mostraba ninguna
-- analitica (ver DetalleRutaPanel, decision 2026-08-31).
create or replace view v_ventas_cliente_dia as
select
  v.cliente_id,
  r.codigo_ruta,
  coalesce(v.fecha_entrega, v.fecha_pedido) as fecha,
  c.razon_social as nombre,
  sum(v.valor_venta_general) as valor_total
from ventas v
join rutas r on r.ruta_id = v.ruta_id
left join clientes c on c.cliente_id = v.cliente_id
where v.fuente = 'SELL_OUT' and v.cliente_id is not null
group by v.cliente_id, r.codigo_ruta, coalesce(v.fecha_entrega, v.fecha_pedido), c.razon_social;
