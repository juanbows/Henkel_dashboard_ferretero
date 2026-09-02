-- Venta real por cliente y categoria de producto (todo el historial, fuente
-- SELL_OUT) -- para el gráfico de distribución por categoría del detalle de
-- cliente (decision 2026-08-31, ver SalesView/GraficoDistribucionCategoria).
create or replace view v_ventas_cliente_categoria as
select
  v.cliente_id,
  coalesce(c.nombre, 'Sin categoría') as categoria,
  sum(v.valor_venta_general) as valor
from ventas v
join productos p on p.producto_id = v.producto_id
left join subcategorias s on s.subcategoria_id = p.subcategoria_id
left join categorias c on c.categoria_id = s.categoria_id
where v.fuente = 'SELL_OUT'
group by v.cliente_id, coalesce(c.nombre, 'Sin categoría');
