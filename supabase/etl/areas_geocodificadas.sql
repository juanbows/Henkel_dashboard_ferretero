-- Centro y dispersion de las tiendas ya geocodificadas de cada zona y de cada ruta.
with pts as (
  select c.zona_id, st_y(c.coordenadas) lat, st_x(c.coordenadas) lon, c.coordenadas g
  from clientes c where c.estado = 'ACTIVO' and c.coordenadas is not null),
med as (
  select zona_id, count(*) n,
    percentile_cont(0.5) within group (order by lat) lat, percentile_cont(0.5) within group (order by lon) lon
  from pts where zona_id is not null group by zona_id),
dist as (
  select m.zona_id, m.n, m.lat, m.lon,
    percentile_cont(0.95) within group (order by st_distancesphere(p.g, st_setsrid(st_makepoint(m.lon, m.lat), 4326)) / 1000) r95
  from med m join pts p using (zona_id) group by 1, 2, 3, 4),
rpts as (
  select distinct r.codigo_ruta, c.cliente_id, st_y(c.coordenadas) lat, st_x(c.coordenadas) lon, c.coordenadas g
  from rutas_puntos rp join rutas r using (ruta_id) join clientes c using (cliente_id) where c.coordenadas is not null),
rmed as (
  select codigo_ruta, count(*) n, percentile_cont(0.5) within group (order by lat) lat, percentile_cont(0.5) within group (order by lon) lon
  from rpts group by 1),
rdist as (
  select m.codigo_ruta, m.n, m.lat, m.lon,
    percentile_cont(0.95) within group (order by st_distancesphere(p.g, st_setsrid(st_makepoint(m.lon, m.lat), 4326)) / 1000) r95
  from rmed m join rpts p using (codigo_ruta) group by 1, 2, 3, 4)
select (select json_object_agg(zona_id, json_build_object('n', n, 'lat', lat, 'lon', lon, 'r95', r95)) from dist) zonas,
       (select json_object_agg(codigo_ruta, json_build_object('n', n, 'lat', lat, 'lon', lon, 'r95', r95)) from rdist) rutas;
