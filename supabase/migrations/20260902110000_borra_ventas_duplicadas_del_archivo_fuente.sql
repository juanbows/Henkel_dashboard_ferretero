-- 109 filas de ventas son duplicados exactos: mismo cliente, producto,
-- fecha, cantidad, valor Y todas las demas columnas (vendedor, canal, ruta,
-- distribuidor, estados, precio, descuento, extraruta, descripcion libre --
-- se verificaron todas, ninguna difiere). Inflaban la venta real en
-- $46.357.811 (1,55% del total).
--
-- No son doble carga nuestra: los venta_id son contiguos (90 de 105 con
-- salto <=3, ninguno lejano) y la tabla no tiene gaps de id, o sea entraron
-- pegados en el mismo lote. La fila viene repetida en el Excel fuente.
--
-- Una transaccion real repetida el mismo dia habria diferido en algo
-- (cantidad, precio, hora/consecutivo); estas son byte a byte iguales.
--
-- Se conserva la de menor venta_id de cada grupo.
-- (auditoria 2026-09-02)

with duplicadas as (
  select venta_id,
         row_number() over (
           partition by cliente_id, producto_id, vendedor_id, ruta_id, distribuidor_id,
                        canal_venta, fecha_pedido, fecha_entrega, cantidad_vendida,
                        cantidad_entregada, precio_unitario_sugerido, descuento_pct,
                        valor_venta_general, estado_pedido_id, estado_producto_id,
                        causal_no_entrega_id, extraruta, fuente, producto_descripcion_libre
           order by venta_id
         ) as rn
  from ventas
)
delete from ventas
where venta_id in (select venta_id from duplicadas where rn > 1);
