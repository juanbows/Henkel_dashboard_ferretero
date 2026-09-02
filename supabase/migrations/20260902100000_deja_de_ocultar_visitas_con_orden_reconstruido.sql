-- BUG: `duplicado_sospechoso` no marca visitas duplicadas. Marca dias-ruta
-- donde dos paradas reclamaban el mismo `orden_visita` y hubo que
-- reconstruir la secuencia entera (ver preparar_seed_centro.py, bloque
-- `dias_con_choque`, y la carga 20260827_rutero_agosto_completo.sql). La
-- visita SI ocurrio; lo unico incierto es en que puesto del recorrido.
--
-- Pero todas las vistas filtraban `where not duplicado_sospechoso`, y eso
-- borraba 571 visitas reales (3,8% del rutero) de todo el dashboard --
-- 28 dias-ruta completos que desaparecian. Efecto visible: un dia como
-- ESF-D-009 del 2026-04-22, con 42 paradas reales, salia en el panel como
-- "No hubo rutero agendado este dia" (el fallback extra-ruta), afirmando
-- algo falso. Tambien inflaba "visitas sin venta" al revés: descontaba
-- visitas que si habian pasado.
--
-- Arreglo: dejar de filtrar por el flag. La incertidumbre es sobre el
-- ORDEN, asi que solo deberia importarle a quien dibuja el recorrido en
-- el mapa, no a quien cuenta si la visita existio.
-- (auditoria 2026-09-02)

comment on column rutas_puntos.duplicado_sospechoso is
  'NO es "visita duplicada". Marca dias-ruta donde el orden_visita del archivo fuente choco y la secuencia se reconstruyo: la visita es real, su POSICION en el recorrido es incierta. No filtrar visitas por esta columna -- usarla solo para advertir sobre el orden.';

create or replace view v_rutero_dia as
select r.codigo_ruta,
       rp.fecha_ejecucion as fecha,
       count(*) as puntos_programados,
       count(*) filter (where rp.sell_out_referencia > 0::numeric) as puntos_con_venta,
       coalesce(sum(rp.sell_out_referencia), 0::numeric) as venta_total
from rutas_puntos rp
join rutas r on r.ruta_id = rp.ruta_id
group by r.codigo_ruta, rp.fecha_ejecucion;

create or replace view v_ruta_puntos_historial as
select r.codigo_ruta,
       rp.fecha_ejecucion as fecha,
       rp.orden_visita,
       rp.cliente_id,
       c.razon_social as nombre,
       rp.sell_out_referencia as venta,
       lag(rp.fecha_ejecucion) over (partition by r.ruta_id, rp.cliente_id order by rp.fecha_ejecucion) as fecha_visita_anterior,
       lag(rp.sell_out_referencia) over (partition by r.ruta_id, rp.cliente_id order by rp.fecha_ejecucion) as venta_visita_anterior
from rutas_puntos rp
join rutas r on r.ruta_id = rp.ruta_id
join clientes c on c.cliente_id = rp.cliente_id;

create or replace view v_puntos_venta_ruta_mes as
select distinct c.cliente_id,
       c.razon_social as nombre,
       c.direccion,
       z.nombre as zona,
       st_x(c.coordenadas) as lon,
       st_y(c.coordenadas) as lat,
       r.codigo_ruta,
       date_trunc('month'::text, rp.fecha_ejecucion::timestamp with time zone)::date as mes
from rutas_puntos rp
join rutas r on r.ruta_id = rp.ruta_id
join clientes c on c.cliente_id = rp.cliente_id
left join zonas z on z.zona_id = c.zona_id
where c.coordenadas is not null and c.estado = 'ACTIVO'::text;

create or replace view v_clientes_visitas_sin_venta as
select cliente_id,
       count(*) as visitas_sin_venta
from rutas_puntos rp
where fecha_ejecucion > coalesce((select max(coalesce(v.fecha_entrega, v.fecha_pedido))
                                  from ventas v
                                  where v.cliente_id = rp.cliente_id and v.fuente = 'SELL_OUT'::text), '1900-01-01'::date)
group by cliente_id;

create or replace view v_clientes_resumen as
select c.cliente_id,
       c.razon_social as nombre,
       c.direccion,
       z.nombre as zona,
       rp_ultima.codigo_ruta,
       rp_primera.fecha_ejecucion as primera_visita,
       rp_ultima.fecha_ejecucion as ultima_visita,
       v_ultima.fecha_pedido as ultima_compra,
       v_ultima.monto as monto_ultima_compra,
       coalesce(vsv.visitas_sin_venta, 0::bigint) as visitas_sin_venta,
       coalesce(racha.meses_consecutivos_comprando, 0::bigint) as meses_consecutivos_comprando
from clientes c
left join zonas z on z.zona_id = c.zona_id
left join lateral (select r.codigo_ruta, rp.fecha_ejecucion
                   from rutas_puntos rp join rutas r on r.ruta_id = rp.ruta_id
                   where rp.cliente_id = c.cliente_id
                   order by rp.fecha_ejecucion desc limit 1) rp_ultima on true
left join lateral (select rp.fecha_ejecucion
                   from rutas_puntos rp
                   where rp.cliente_id = c.cliente_id
                   order by rp.fecha_ejecucion limit 1) rp_primera on true
left join lateral (select coalesce(v.fecha_entrega, v.fecha_pedido) as fecha_pedido,
                          sum(v.valor_venta_general) as monto
                   from ventas v
                   where v.cliente_id = c.cliente_id and v.fuente = 'SELL_OUT'::text
                   group by (coalesce(v.fecha_entrega, v.fecha_pedido))
                   order by (coalesce(v.fecha_entrega, v.fecha_pedido)) desc limit 1) v_ultima on true
left join v_clientes_visitas_sin_venta vsv on vsv.cliente_id = c.cliente_id
left join v_clientes_racha_compra racha on racha.cliente_id = c.cliente_id
where c.estado = 'ACTIVO'::text;
