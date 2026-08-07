-- v_puntos_venta.codigo_ruta usa "la asignacion de ruta mas reciente de ese
-- cliente en toda la historia" -- correcto para el mapa sin filtro de mes,
-- pero incorrecto si ademas hay un mes elegido: un cliente puede aparecer
-- en el rutero real de una ruta en un mes especifico aunque su asignacion
-- MAS RECIENTE (mas adelante en el tiempo) haya sido otra ruta.
--
-- Esta vista filtra por ruta+mes usando directamente rutas_puntos (el
-- rutero real de ese mes), no la asignacion "actual". Sin duplicado_sospechoso
-- (mismo criterio que v_rutero_dia/v_ruta_puntos_historial).
create or replace view v_puntos_venta_ruta_mes as
select distinct
  c.cliente_id,
  c.razon_social as nombre,
  c.direccion,
  z.nombre as zona,
  st_x(c.coordenadas) as lon,
  st_y(c.coordenadas) as lat,
  r.codigo_ruta,
  date_trunc('month', rp.fecha_ejecucion)::date as mes
from rutas_puntos rp
join rutas r on r.ruta_id = rp.ruta_id
join clientes c on c.cliente_id = rp.cliente_id
left join zonas z on z.zona_id = c.zona_id
where c.coordenadas is not null
  and c.estado = 'ACTIVO'
  and not rp.duplicado_sospechoso;
