-- Rutero real dia a dia por ruta, agregado de rutas_puntos. Excluye las filas
-- marcadas duplicado_sospechoso (436/12238) para no inflar conteos ni sumas.
--
-- sell_out_referencia no viene de la tabla ventas: es una columna que ya
-- trae el propio Excel del rutero por punto-dia. Su semantica cambia segun
-- el mes de origen del archivo (ver docs/hallazgos-visitas-sgi.md, "Ruteros
-- ampliado -- 6 meses"): febrero-mayo es un PROMEDIO, junio en adelante es
-- el valor real de SELL OUT. Esta vista no distingue eso (se hace en el
-- backend, ver _venta_es_promedio en main.py) -- aqui solo se agrega.
create or replace view v_rutero_dia as
select
  r.codigo_ruta,
  rp.fecha_ejecucion as fecha,
  count(*) as puntos_programados,
  count(*) filter (where rp.sell_out_referencia > 0) as puntos_con_venta,
  coalesce(sum(rp.sell_out_referencia), 0) as venta_total
from rutas_puntos rp
join rutas r on r.ruta_id = rp.ruta_id
where not rp.duplicado_sospechoso
group by r.codigo_ruta, rp.fecha_ejecucion;

-- Paradas de un dia con su historial: para cada punto, la fecha y el valor
-- de referencia de venta de su ejecucion INMEDIATAMENTE ANTERIOR en esa
-- misma ruta (lag() por cliente, ordenado por fecha) -- es la "ultima
-- visita" real, calculada desde la misma fuente que ya se carga (rutas_puntos),
-- no desde la tabla ventas (que solo resuelve ~79% de las filas por NIT).
--
-- No incluye distancia/duracion entre paradas: tramos_distancia existe
-- (ver supabase/migrations/20260803123118_agrega_tramos_distancia.sql) pero
-- todavia no tiene ningun loader que la llene -- no hay ese dato real
-- todavia, y no se debe inventar.
create or replace view v_ruta_puntos_historial as
select
  r.codigo_ruta,
  rp.fecha_ejecucion as fecha,
  rp.orden_visita,
  rp.cliente_id,
  c.razon_social as nombre,
  rp.sell_out_referencia as venta,
  lag(rp.fecha_ejecucion) over (partition by r.ruta_id, rp.cliente_id order by rp.fecha_ejecucion) as fecha_visita_anterior,
  lag(rp.sell_out_referencia) over (partition by r.ruta_id, rp.cliente_id order by rp.fecha_ejecucion) as venta_visita_anterior
from rutas_puntos rp
join rutas r on r.ruta_id = rp.ruta_id
join clientes c on c.cliente_id = rp.cliente_id
where not rp.duplicado_sospechoso;
