-- v_ventas_cliente_categoria sumaba el valor NETO (venta - devolucion), asi
-- que una tienda con devoluciones fuertes en una categoria mostraba un
-- promedio mensual deflactado en el grafico de dona, mezclando "cuanto le
-- compraron" con "cuanto le devolvieron". Se pidio que esta visual puntual
-- mida solo venta bruta -- se filtran las filas negativas (devoluciones,
-- ver EtiquetaDevolucion en SalesView) antes de sumar. Esta vista solo la
-- consume GraficoDistribucionCategoria, asi que el cambio queda contenido a
-- esa visual sin tocar ningun otro numero de la app. (2026-09-03)
create or replace view v_ventas_cliente_categoria as
select
  v.cliente_id,
  coalesce(c.nombre, 'Sin categoría') as categoria,
  sum(v.valor_venta_general) filter (where v.valor_venta_general > 0) as valor
from ventas v
join productos p on p.producto_id = v.producto_id
left join subcategorias s on s.subcategoria_id = p.subcategoria_id
left join categorias c on c.categoria_id = s.categoria_id
where v.fuente = 'SELL_OUT'
group by v.cliente_id, coalesce(c.nombre, 'Sin categoría');
