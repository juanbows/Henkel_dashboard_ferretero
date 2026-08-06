-- Agrega clientes_con_venta a v_ventas_diarias -- necesario para reemplazar
-- el "con venta" y "venta total" del detalle dia a dia de cada ruta
-- (DetalleRutaPanel), que hasta ahora usaba rutas_puntos.sell_out_referencia.
--
-- Se confirmo en vivo (2026-08-06) que sell_out_referencia NUNCA es la venta
-- real de esa visita puntual, en NINGUN mes: por cliente, el valor es
-- constante durante meses (ej. cliente 345 en ESF-D-010 tuvo el mismo
-- $3.775.155 en sus 23 visitas de feb-mayo, y el mismo $3.355.693 en sus 3
-- visitas de julio) -- es un promedio de referencia que se actualiza cada
-- tanto, no una transaccion. Confirmado en 4 rutas distintas (007, 008, 010,
-- 011), no es un caso aislado. La venta real vive en la tabla `ventas`
-- (ventas.ruta_id 100% poblado, ya auditada fila por fila contra el Excel
-- fuente real -- ver commit de la auditoria).
create or replace view v_ventas_diarias as
select
  r.codigo_ruta,
  v.fecha_pedido as fecha,
  sum(v.valor_venta_general) as valor_total,
  count(distinct v.cliente_id) as clientes_con_venta
from ventas v
join rutas r on r.ruta_id = v.ruta_id
group by r.codigo_ruta, v.fecha_pedido;
