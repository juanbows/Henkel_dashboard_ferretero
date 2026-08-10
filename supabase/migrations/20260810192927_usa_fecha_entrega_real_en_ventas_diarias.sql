-- v_ventas_diarias agrupaba por fecha_pedido, que para la enorme mayoria de
-- ventas de feb-jun 2026 (ver ventas.md / hallazgo 2026-08-10) esta
-- aproximada al dia 1 del mes -- sell out.xlsx no trae FECHA REAL PEDIDO
-- para esos meses. Julio 2026 (y casi todo 2024-2025) si trae fecha real;
-- solo feb-jun 2026 esta 100% en dia 1 en casi todas las rutas.
--
-- Ventas/VENTAS.xlsx (archivo distinto, con su propio ciclo de estado de
-- pedido) SI trae FECHA DE ENTREGA real para una porcion de esas mismas
-- ventas -- se cruzo por (nit, cod_producto, mes) y se poblo
-- ventas.fecha_entrega para 868 filas (14.6% del universo dia-1 en alcance,
-- ver supabase/etl/cargas_incrementales/20260810_fecha_entrega_ventas.sql).
-- No se toco fecha_pedido ni ningun valor de venta -- confirmado en vivo que
-- los totales por ruta+mes no cambiaron un peso.
--
-- v_ventas_ruta_mes (el total mensual) sigue anclado a fecha_pedido a
-- proposito -- ese es el mes "oficial" del pedido. Solo el agrupado DIARIO
-- usa coalesce(fecha_entrega, fecha_pedido): donde hay entrega real, ese es
-- el dia que se muestra; donde no, sigue cayendo en el dia 1 aproximado de
-- siempre (sin regresion, mismo comportamiento que ya existia).
create or replace view v_ventas_diarias as
select
  r.codigo_ruta,
  coalesce(v.fecha_entrega, v.fecha_pedido) as fecha,
  sum(v.valor_venta_general) as valor_total,
  count(distinct v.cliente_id) as clientes_con_venta
from ventas v
join rutas r on r.ruta_id = v.ruta_id
group by r.codigo_ruta, coalesce(v.fecha_entrega, v.fecha_pedido);
