-- Vistas de solo lectura para el backend (service_role) del dashboard.
-- No cambian RLS ni exponen nada a anon/authenticated — solo dan una forma
-- limpia de leer coordenadas (evitan que PostgREST devuelva el WKB crudo de
-- PostGIS) y el "mejor dia" por ruta, para no repetir esa logica en Python.

create or replace view v_puntos_venta as
select
  c.cliente_id,
  c.razon_social as nombre,
  c.direccion,
  z.nombre as zona,
  st_x(c.coordenadas) as lon,
  st_y(c.coordenadas) as lat,
  (
    select r.codigo_ruta
    from rutas_puntos rp
    join rutas r on r.ruta_id = rp.ruta_id
    where rp.cliente_id = c.cliente_id
    order by rp.fecha_ejecucion desc
    limit 1
  ) as codigo_ruta
from clientes c
left join zonas z on z.zona_id = c.zona_id
where c.coordenadas is not null and c.estado = 'ACTIVO';

create or replace view v_rutas_resumen as
select r.codigo_ruta, count(distinct rp.cliente_id) as pdv_count
from rutas r
left join rutas_puntos rp on rp.ruta_id = r.ruta_id
group by r.codigo_ruta
order by r.codigo_ruta;

create or replace view v_ruta_puntos as
select
  r.codigo_ruta,
  rp.fecha_ejecucion,
  rp.orden_visita,
  rp.cliente_id,
  c.razon_social as nombre,
  st_x(c.coordenadas) as lon,
  st_y(c.coordenadas) as lat
from rutas_puntos rp
join rutas r on r.ruta_id = rp.ruta_id
join clientes c on c.cliente_id = rp.cliente_id
where c.coordenadas is not null;

create or replace view v_mejor_dia_por_ruta as
with conteos as (
  select r.codigo_ruta, rp.fecha_ejecucion, count(*) as n
  from rutas_puntos rp join rutas r on r.ruta_id = rp.ruta_id
  group by r.codigo_ruta, rp.fecha_ejecucion
)
select distinct on (codigo_ruta) codigo_ruta, fecha_ejecucion, n
from conteos
order by codigo_ruta, n desc, fecha_ejecucion asc;
