-- Rango comercial de cada tienda, que viene en la hoja "Red maestra" del
-- Consolidado (columna PLAN 2026). Son cuatro: DIAMANTE, ORO, RECUPERAR y
-- DISTRIBUIDOR -- los dos primeros son nivel de cliente, RECUPERAR es un
-- estado a trabajar y DISTRIBUIDOR es canal, no desempeño.
--
-- Se guarda en clientes y no en una tabla aparte porque es un atributo del
-- cliente, uno por cliente, y cambia de plan a plan (hay PLAN 2025 y PLAN
-- 2026 en la fuente; se carga el vigente).
--
-- Ojo con la cobertura: la "Red maestra" se arma desde el archivo de ventas,
-- asi que un cliente sin ventas no aparece ahi y queda sin rango. Son 604 de
-- 2.881, y los 604 tienen cero ventas -- no es un fallo de cruce, es que no
-- tienen historia comercial que clasificar. (2026-09-07)
alter table clientes add column if not exists rango text;

comment on column clientes.rango is
  'Clasificacion comercial (PLAN 2026 de la Red maestra): DIAMANTE, ORO, '
  'RECUPERAR o DISTRIBUIDOR. NULL = el cliente no tiene ventas, por lo que '
  'no aparece en la Red maestra.';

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
       coalesce(racha.meses_consecutivos_comprando, 0::bigint) as meses_consecutivos_comprando,
       st_y(c.coordenadas) as lat,
       st_x(c.coordenadas) as lon,
       c.nit,
       c.rango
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
