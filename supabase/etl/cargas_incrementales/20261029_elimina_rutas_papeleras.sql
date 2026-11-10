-- 2026-10-29 · Elimina las rutas ESF-D-012, ESF-D-001, ESF-D-002 y ESF-D-099
--
-- ESTADO: EJECUTADO el 2026-11-04. Verificado después: 12 rutas, 32.162 visitas de
-- rutero (−9.731), 6.087 clientes (−731) y 54.326 filas de venta (sin cambios).
-- Respaldo previo en .claude/respaldos/rutas_papeleras_20261104.json, en la máquina
-- donde se ejecutó (ignorado por git).
--
-- Motivo: el usuario confirmó que esas cuatro rutas son del canal papelero, no del
-- ferretero, así que no van en este dashboard.
--
-- CORRECCIÓN 2026-11-10: ESF-D-001 y 002 (Pacífico) sí son del canal ferretero. Se
-- restauraron desde el respaldo con 20261110_restaura_rutas_001_002.sql. Solo 012 y
-- 099 siguen borradas. No volver a correr este archivo tal cual.
--
-- Qué se borra (cifras medidas antes de ejecutar):
--   rutas ............ 4  (ESF-D-012 y 099 de CENTRO; ESF-D-001 y 002 de PACIFICO)
--   rutas_puntos ..... 9.731 visitas de rutero
--   asignaciones_ruta  3
--   clientes ......... 731 que solo aparecían en estas rutas y no tienen ventas
--   ventas ........... 0 (ninguna de las cuatro rutas tenía venta)
--
-- Qué NO se borra:
--   * Las 252 tiendas de estas rutas que también están en rutas ferreteras o tienen venta.
--   * La regional PACIFICO y su zona: un cliente con venta sigue apuntando a esa zona.
--     Sin rutas, la regional deja de aparecer en el dashboard.
--
-- Hay un respaldo de las filas borradas (con datos personales, Ley 1581) en el
-- scratchpad local de la sesión. No se comitea.

begin;

create temp table _rutas_borrar on commit drop as
  select ruta_id from rutas
  where codigo_ruta in ('ESF-D-012', 'ESF-D-001', 'ESF-D-002', 'ESF-D-099');

create temp table _clientes_borrar on commit drop as
  select distinct p.cliente_id
  from rutas_puntos p
  where p.ruta_id in (select ruta_id from _rutas_borrar)
    and not exists (select 1 from rutas_puntos o
                    where o.cliente_id = p.cliente_id
                      and o.ruta_id not in (select ruta_id from _rutas_borrar))
    and not exists (select 1 from ventas v where v.cliente_id = p.cliente_id);

delete from rutas_puntos      where ruta_id in (select ruta_id from _rutas_borrar);
delete from asignaciones_ruta where ruta_id in (select ruta_id from _rutas_borrar);
delete from metas_mensuales   where ruta_id in (select ruta_id from _rutas_borrar);
delete from rutas             where ruta_id in (select ruta_id from _rutas_borrar);
delete from clientes          where cliente_id in (select cliente_id from _clientes_borrar);

commit;
