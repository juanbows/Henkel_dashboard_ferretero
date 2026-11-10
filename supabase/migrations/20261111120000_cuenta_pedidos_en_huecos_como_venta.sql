-- 2026-11-11 · Las vistas de venta cuentan también los pedidos que llenan huecos.
--
-- Decisión del usuario: donde una ruta no tiene sell-out en un mes, los pedidos
-- gestionados se muestran como venta (sin exigir entrega). Esas filas entran con
-- fuente = 'PEDIDO' (20261111_pedidos_en_huecos_de_venta.sql) y solo existen en
-- ruta-meses sin SELL_OUT, así que contarlas junto al sell-out no duplica nada.
--
-- 'GESTIONADO' sigue fuera de las vistas: es el pedido cargado en paralelo al
-- sell-out, que sí repetiría venta (ver 3c48e5e). Hoy no hay filas GESTIONADO.
--
-- Las 11 vistas tenían `fuente = 'SELL_OUT'`; se recrean con el mismo texto,
-- cambiando solo ese filtro. Se aplica con db query --linked -f (no db push).

begin;

alter table ventas drop constraint ventas_fuente_check;
alter table ventas add constraint ventas_fuente_check
  check (fuente = any (array['SELL_OUT'::text, 'GESTIONADO'::text, 'PEDIDO'::text]));

comment on column ventas.fuente is
  'SELL_OUT: venta del distribuidor. PEDIDO: pedido gestionado que se muestra como venta '
  'solo en ruta-meses sin sell-out (no duplica). GESTIONADO: pedido en paralelo al sell-out, '
  'no se cuenta como venta.';

do $$
declare
  v record;
  definicion text;
  cambiadas int := 0;
begin
  for v in
    select viewname from pg_views
    where schemaname = 'public' and definition like '%fuente = ''SELL_OUT''::text%'
  loop
    definicion := pg_get_viewdef(format('public.%I', v.viewname)::regclass, true);
    definicion := replace(
      definicion,
      'fuente = ''SELL_OUT''::text',
      'fuente = ANY (ARRAY[''SELL_OUT''::text, ''PEDIDO''::text])'
    );
    execute format('create or replace view public.%I as %s', v.viewname, definicion);
    cambiadas := cambiadas + 1;
  end loop;
  if cambiadas <> 11 then
    raise exception 'Se esperaban 11 vistas con el filtro SELL_OUT y se encontraron %', cambiadas;
  end if;
end $$;

commit;
