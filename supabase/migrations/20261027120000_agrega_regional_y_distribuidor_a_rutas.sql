-- Con la carga de ruteros sep-oct 2026 y de los consolidados de venta de
-- todas las regionales, la base dejo de ser solo CENTRO: 16 rutas en 5
-- regionales. rutas.zona_id esta NULL en todas (nunca se uso), y derivar la
-- regional de una ruta por la zona de sus clientes falla justo donde mas
-- importa: ESF-D-015 (Santander) no tiene rutero, y la mitad de los clientes
-- SOLO_VENTAS de Costa no tienen zona. Por eso la regional va explicita en la
-- ruta.
--
-- v_rutas_resumen suma dos columnas al final (las existentes no cambian):
--   regional       -- para filtrar por regional en Cobertura y Ventas
--   distribuidores -- distribuidores con venta SELL_OUT en esa ruta. Las
--                     ventas de CENTRO cargadas antes de 2026-08-20 no tienen
--                     distribuidor_id (todas vienen del Consolidado Corbeta
--                     Centro, pero no se toco lo ya cargado); las nuevas si,
--                     asi que CENTRO tambien aparece como CORBETA.

alter table rutas add column regional_id bigint references regionales (regional_id) on delete set null;

update rutas r
set regional_id = g.regional_id
from regionales g
where g.nombre = case
  when r.codigo_ruta in ('ESF-D-007', 'ESF-D-008', 'ESF-D-009', 'ESF-D-010', 'ESF-D-011', 'ESF-D-012', 'ESF-D-099') then 'CENTRO'
  when r.codigo_ruta in ('ESF-D-005', 'ESF-D-006', 'ANT-ORIENTE') then 'ANTIOQUIA'
  when r.codigo_ruta in ('ESF-D-014', 'ESF-D-016', 'ESF-D-017') then 'COSTA'
  when r.codigo_ruta in ('ESF-D-001', 'ESF-D-002') then 'PACIFICO'
  when r.codigo_ruta in ('ESF-D-015') then 'ORIENTE'
end;

create or replace view v_rutas_resumen as
select
  r.codigo_ruta,
  (select count(distinct rp.cliente_id) from rutas_puntos rp where rp.ruta_id = r.ruta_id) as pdv_count,
  g.nombre as regional,
  (select string_agg(distinct d.nombre, ', ' order by d.nombre)
     from ventas v join distribuidores d on d.distribuidor_id = v.distribuidor_id
    where v.ruta_id = r.ruta_id and v.fuente = 'SELL_OUT') as distribuidores
from rutas r
left join regionales g on g.regional_id = r.regional_id
order by r.codigo_ruta;

-- Clientes que estan en algun rutero, con su ruta, regional y si tienen
-- coordenada. Alimenta los conteos de Cobertura por regional: con los
-- clientes SOLO_VENTAS de los distribuidores (sin rutero ni coordenada, no
-- van al mapa) contar "todos los clientes activos" dejaba de describir el
-- mapa -- el aviso de "PDV pendientes de geocodificar" pasaba de 24 a ~2.500.
create or replace view v_clientes_rutero as
select distinct
  rp.cliente_id,
  r.codigo_ruta,
  g.nombre as regional,
  (c.coordenadas is not null) as tiene_coordenada
from rutas_puntos rp
join rutas r on r.ruta_id = rp.ruta_id
join clientes c on c.cliente_id = rp.cliente_id
left join regionales g on g.regional_id = r.regional_id
where c.estado = 'ACTIVO';

-- Hasta cuando hay venta cargada por ruta. Cada distribuidor manda su
-- consolidado con distinto corte (Corbeta hasta sep-2026, JS Tools/Logistica
-- hasta ago, Unifel/Santander hasta jul): sin esto, un mes sin archivo
-- todavia se veia igual que un mes con venta en cero.
create or replace view v_ventas_ruta_vigencia as
select r.codigo_ruta, min(v.fecha_pedido) as primera_venta, max(v.fecha_pedido) as ultima_venta
from ventas v
join rutas r on r.ruta_id = v.ruta_id
where v.fuente = 'SELL_OUT'
group by r.codigo_ruta;

-- Clientes del rutero por ruta+mes SIN exigir coordenada. /api/clientes
-- (detalle por tienda) usaba v_puntos_venta_ruta_mes, que es la del mapa y
-- filtra coordenadas is not null: con 953 clientes nuevos de rutero aun sin
-- geocodificar, esas tiendas desaparecian tambien de la tabla, donde la
-- coordenada no hace falta.
create or replace view v_clientes_rutero_mes as
select distinct
  rp.cliente_id,
  r.codigo_ruta,
  (date_trunc('month', rp.fecha_ejecucion))::date as mes
from rutas_puntos rp
join rutas r on r.ruta_id = rp.ruta_id
join clientes c on c.cliente_id = rp.cliente_id
where c.estado = 'ACTIVO';
