-- Carga los CSV de supabase/seed/ (alcance CENTRO, 6 rutas, historico
-- feb-jul 2026) a las tablas reales de Supabase, resolviendo las llaves
-- naturales de los CSV (codigo_ruta, nit, nombre de vendedor, cod_producto,
-- etc.) contra los IDs que Postgres genera al insertar.
--
-- Requiere que las migraciones de supabase/migrations/ ya esten aplicadas.
-- No corre por si sola.
--
-- Uso: NO se llama directo con psql -f (los \copy no interpolan variables
-- de psql para el nombre de archivo en esta version). Usar el wrapper:
--
--   supabase/etl/cargar_seed_centro.sh "$DATABASE_URL" [ruta/a/supabase/seed]
--
-- El wrapper reemplaza el placeholder __SEED_DIR__ de este archivo por una
-- ruta absoluta real antes de mandarlo a psql. Con Supabase local corriendo
-- en Docker, \copy igual funciona porque es un comando del CLIENTE (lee el
-- archivo local y lo manda por la conexion), no del servidor.
--
-- IDEMPOTENTE (2026-08-04): cada insert se salta las filas cuya llave
-- natural ya existe en la tabla destino (ON CONFLICT donde hay constraint
-- unico real; anti-join NOT EXISTS donde no lo hay -- varias tablas de este
-- esquema no tienen unique en la llave natural, ver comentarios abajo). Es
-- seguro correr este script sobre una base vacia O sobre una que ya tiene
-- una carga anterior (ej. los 1.676 clientes de julio) -- en ambos casos
-- termina con exactamente el contenido del CSV, sin duplicar nada. Probado
-- corriendolo dos veces seguidas sobre la misma base (ver
-- supabase/seed/README.md, "Ampliacion a historico...").

\set ON_ERROR_STOP on

begin;

-- ============================================================
-- Staging: una tabla temporal en texto plano por CSV
-- ============================================================
create temporary table stg_regionales (nombre text) on commit drop;
create temporary table stg_canales (nombre text) on commit drop;
create temporary table stg_zonas (codigo_zona text, nombre text, regional_nombre text, ciudad text) on commit drop;
create temporary table stg_rutas (codigo_ruta text, activa text) on commit drop;
create temporary table stg_vendedores (nombre text, rol text, supervisor_nombre text, activo text, _fuente text) on commit drop;
create temporary table stg_asignaciones_ruta (codigo_ruta text, vendedor_nombre text, fecha_desde text, fecha_hasta text) on commit drop;
create temporary table stg_clientes (
  id_punto_sgi text, nit text, razon_social text, direccion text, barrio text,
  zona_nombre text, canal_nombre text, tiene_rut text, latitud text, longitud text,
  origen text, estado text
) on commit drop;
create temporary table stg_rutas_puntos (
  codigo_ruta text, id_punto_sgi text, fecha_ejecucion text, orden_visita text,
  sell_out_referencia text, origen text, duplicado_sospechoso text
) on commit drop;
create temporary table stg_visitas (
  codigo_ruta text, id_punto_sgi text, vendedor_nombre text, fecha_hora_visita text,
  resultado text, pedido_generado text, observacion text, _estado_real_sgi text
) on commit drop;
create temporary table stg_marcas (nombre text) on commit drop;
create temporary table stg_categorias (nombre text) on commit drop;
create temporary table stg_subcategorias (nombre text, categoria_nombre text) on commit drop;
create temporary table stg_productos (
  cod_producto text, descripcion text, marca_nombre text, subcategoria_nombre text,
  sbu text, activo text
) on commit drop;
create temporary table stg_ventas (
  codigo_ruta text, nit text, id_punto_sgi text, vendedor_nombre text, cod_producto text,
  canal_venta text, fecha_pedido text, _fecha_aproximada_al_mes text, cantidad_vendida text,
  precio_unitario_sugerido text, valor_venta_general text, extraruta text, fuente text
) on commit drop;

\copy stg_regionales from '__SEED_DIR__/regionales.csv' csv header
\copy stg_canales from '__SEED_DIR__/canales.csv' csv header
\copy stg_zonas from '__SEED_DIR__/zonas.csv' csv header
\copy stg_rutas from '__SEED_DIR__/rutas.csv' csv header
\copy stg_vendedores from '__SEED_DIR__/vendedores.csv' csv header
\copy stg_asignaciones_ruta from '__SEED_DIR__/asignaciones_ruta.csv' csv header
\copy stg_clientes from '__SEED_DIR__/clientes.csv' csv header
\copy stg_rutas_puntos from '__SEED_DIR__/rutas_puntos.csv' csv header
\copy stg_visitas from '__SEED_DIR__/visitas.csv' csv header
\copy stg_marcas from '__SEED_DIR__/marcas.csv' csv header
\copy stg_categorias from '__SEED_DIR__/categorias.csv' csv header
\copy stg_subcategorias from '__SEED_DIR__/subcategorias.csv' csv header
\copy stg_productos from '__SEED_DIR__/productos.csv' csv header
\copy stg_ventas from '__SEED_DIR__/ventas.csv' csv header

-- ============================================================
-- 1. regionales, canales, rutas -- unique real en nombre/codigo_ruta
-- ============================================================
insert into regionales (nombre)
select distinct nombre from stg_regionales
on conflict (nombre) do nothing;

insert into canales (nombre)
select distinct nombre from stg_canales
on conflict (nombre) do nothing;

insert into rutas (codigo_ruta, activa)
select codigo_ruta, activa::boolean from stg_rutas
on conflict (codigo_ruta) do nothing;

-- zonas: codigo_zona es unique pero NULO en el formato AMPLIADO (feb-mayo +
-- papelero) -- un unique nullable NO evita duplicar filas con codigo_zona
-- NULL y el mismo nombre (Postgres no considera NULL = NULL). Se deduplica
-- por nombre explicitamente en vez de confiar en el constraint.
insert into zonas (codigo_zona, nombre, regional_id, ciudad)
select nullif(s.codigo_zona, ''), s.nombre, r.regional_id, nullif(s.ciudad, '')
from stg_zonas s
join regionales r on r.nombre = s.regional_nombre
where not exists (select 1 from zonas z where z.nombre = s.nombre);

-- ============================================================
-- 2. vendedores (nombre, rol) -- sin unique constraint en el esquema, se
--    deduplica a mano. Segunda pasada resuelve supervisor_id autorreferencial
--    (se re-aplica sin problema sobre vendedores ya existentes: mismo valor).
-- ============================================================
insert into vendedores (nombre, rol, activo)
select s.nombre, s.rol, s.activo::boolean
from stg_vendedores s
where not exists (select 1 from vendedores v where v.nombre = s.nombre and v.rol = s.rol);

update vendedores v
set supervisor_id = sup.vendedor_id
from stg_vendedores s
join vendedores sup on sup.nombre = s.supervisor_nombre
where v.nombre = s.nombre and v.rol = s.rol
  and s.supervisor_nombre is not null and s.supervisor_nombre <> '';

-- ============================================================
-- 3. clientes -- id_punto_sgi NO es unique en el esquema (colision conocida
--    en otras fuentes), se deduplica a mano contra la tabla real.
-- ============================================================
insert into clientes (id_punto_sgi, nit, razon_social, direccion, barrio, zona_id, canal_id, tiene_rut, coordenadas, origen, estado)
select
  s.id_punto_sgi,
  nullif(s.nit, ''),
  s.razon_social,
  nullif(s.direccion, ''),
  nullif(s.barrio, ''),
  z.zona_id,
  c.canal_id,
  s.tiene_rut::boolean,
  case when s.latitud <> '' and s.longitud <> ''
    then extensions.st_setsrid(extensions.st_makepoint(s.longitud::double precision, s.latitud::double precision), 4326)
    else null
  end,
  s.origen,
  s.estado
from stg_clientes s
left join zonas z on z.nombre = s.zona_nombre
left join canales c on c.nombre = s.canal_nombre
where not exists (select 1 from clientes cl where cl.id_punto_sgi = s.id_punto_sgi);

-- ============================================================
-- 4. asignaciones_ruta -- sin unique constraint, se deduplica por
--    (ruta, vendedor) contra la tabla real via las llaves naturales.
-- ============================================================
insert into asignaciones_ruta (ruta_id, vendedor_id, fecha_desde, fecha_hasta)
select r.ruta_id, v.vendedor_id, s.fecha_desde::date, nullif(s.fecha_hasta, '')::date
from stg_asignaciones_ruta s
join rutas r on r.codigo_ruta = s.codigo_ruta
join vendedores v on v.nombre = s.vendedor_nombre
where not exists (
  select 1 from asignaciones_ruta a
  where a.ruta_id = r.ruta_id and a.vendedor_id = v.vendedor_id
);

-- ============================================================
-- 5. rutas_puntos -- SI tiene unique real (ruta_id, fecha_ejecucion,
--    orden_visita): ON CONFLICT directo.
-- ============================================================
insert into rutas_puntos (ruta_id, cliente_id, fecha_ejecucion, orden_visita, sell_out_referencia, origen, duplicado_sospechoso)
select r.ruta_id, cl.cliente_id, s.fecha_ejecucion::date, s.orden_visita::smallint,
       nullif(s.sell_out_referencia, '')::numeric, s.origen, s.duplicado_sospechoso::boolean
from stg_rutas_puntos s
join rutas r on r.codigo_ruta = s.codigo_ruta
join clientes cl on cl.id_punto_sgi = s.id_punto_sgi
on conflict (ruta_id, fecha_ejecucion, orden_visita) do nothing;

-- ============================================================
-- 6. marcas, categorias, subcategorias, productos -- unique real en nombre/
--    cod_producto.
-- ============================================================
insert into marcas (nombre) select distinct nombre from stg_marcas on conflict (nombre) do nothing;
insert into categorias (nombre) select distinct nombre from stg_categorias on conflict (nombre) do nothing;

insert into subcategorias (categoria_id, nombre)
select c.categoria_id, s.nombre
from stg_subcategorias s
join categorias c on c.nombre = s.categoria_nombre
on conflict (nombre) do nothing;

insert into productos (cod_producto, descripcion, marca_id, subcategoria_id, sbu, activo)
select s.cod_producto, s.descripcion, m.marca_id, sc.subcategoria_id, nullif(s.sbu, ''), s.activo::boolean
from stg_productos s
left join marcas m on m.nombre = s.marca_nombre
left join subcategorias sc on sc.nombre = s.subcategoria_nombre
on conflict (cod_producto) do nothing;

-- ============================================================
-- 7. visitas (ruta_punto_id y coordenadas quedan NULL -- ver README del
--    seed). Sin unique constraint -- se deduplica por (cliente, vendedor,
--    fecha_hora_visita exacta), la combinacion mas cercana a una llave
--    natural real que tiene esta fuente.
-- ============================================================
insert into visitas (cliente_id, vendedor_id, fecha_hora_visita, resultado, pedido_generado, observacion)
select
  cl.cliente_id,
  v.vendedor_id,
  ts.valor,
  s.resultado,
  s.pedido_generado::boolean,
  nullif(s.observacion, '')
from stg_visitas s
join clientes cl on cl.id_punto_sgi = s.id_punto_sgi
join vendedores v on v.nombre = s.vendedor_nombre
cross join lateral (
  select to_timestamp(s.fecha_hora_visita, 'YYYY-MM-DD HH24:MI:SS') at time zone 'America/Bogota' as valor
) ts
where not exists (
  select 1 from visitas vi
  where vi.cliente_id = cl.cliente_id and vi.vendedor_id = v.vendedor_id
    and vi.fecha_hora_visita = ts.valor
);

-- ============================================================
-- 8. ventas (cliente_id y vendedor_id nulos cuando no cruzan -- el esquema
--    ya lo permite. producto_id es NOT NULL, join interno; el seed ya
--    garantiza que todo cod_producto en ventas existe en productos). Sin
--    unique constraint -- no hay llave natural real de "una venta" en la
--    fuente; se deduplica por la combinacion mas especifica disponible
--    (ruta, producto, nit, fecha, cantidad, valor) para no perder ventas
--    genuinamente distintas que coincidan en menos campos.
-- ============================================================
insert into ventas (cliente_id, producto_id, vendedor_id, ruta_id, canal_venta, fecha_pedido, cantidad_vendida, precio_unitario_sugerido, valor_venta_general, extraruta, fuente)
select
  cl.cliente_id,
  p.producto_id,
  v.vendedor_id,
  r.ruta_id,
  s.canal_venta,
  s.fecha_pedido::date,
  s.cantidad_vendida::numeric,
  nullif(s.precio_unitario_sugerido, '')::numeric,
  nullif(s.valor_venta_general, '')::numeric,
  s.extraruta::boolean,
  s.fuente
from stg_ventas s
join productos p on p.cod_producto = s.cod_producto
join rutas r on r.codigo_ruta = s.codigo_ruta
left join clientes cl on cl.id_punto_sgi = s.id_punto_sgi
left join vendedores v on v.nombre = s.vendedor_nombre
where not exists (
  -- round(...,2): la columna es numeric(14,2) y trunca al guardar; el texto
  -- crudo del CSV trae mas decimales (artefacto de float de Excel/Python) --
  -- sin el round, esta comparacion nunca empata contra una fila ya guardada
  -- y el anti-join duplicaria todo en una segunda corrida.
  select 1 from ventas ve
  where ve.ruta_id = r.ruta_id
    and ve.producto_id = p.producto_id
    and ve.fecha_pedido = s.fecha_pedido::date
    and ve.cantidad_vendida = round(s.cantidad_vendida::numeric, 2)
    and coalesce(ve.valor_venta_general, -1) = coalesce(round(nullif(s.valor_venta_general, '')::numeric, 2), -1)
    and coalesce(ve.cliente_id, -1) = coalesce(cl.cliente_id, -1)
);

-- ============================================================
-- Validacion: toda fila de cada CSV debe tener representacion en la tabla
-- destino (por llave natural) al terminar -- sirve igual para una carga
-- fresca que para una incremental sobre datos ya existentes.
-- ============================================================
do $$
declare
  faltan int;
begin
  select count(*) into faltan from stg_regionales s where not exists (select 1 from regionales t where t.nombre = s.nombre);
  if faltan > 0 then raise exception 'regionales: % filas del CSV no quedaron en la tabla', faltan; end if;

  select count(*) into faltan from stg_canales s where not exists (select 1 from canales t where t.nombre = s.nombre);
  if faltan > 0 then raise exception 'canales: % filas del CSV no quedaron en la tabla', faltan; end if;

  select count(*) into faltan from (select distinct nombre from stg_zonas) s where not exists (select 1 from zonas t where t.nombre = s.nombre);
  if faltan > 0 then raise exception 'zonas: % filas del CSV no quedaron en la tabla', faltan; end if;

  select count(*) into faltan from stg_rutas s where not exists (select 1 from rutas t where t.codigo_ruta = s.codigo_ruta);
  if faltan > 0 then raise exception 'rutas: % filas del CSV no quedaron en la tabla', faltan; end if;

  select count(*) into faltan from stg_vendedores s where not exists (select 1 from vendedores t where t.nombre = s.nombre and t.rol = s.rol);
  if faltan > 0 then raise exception 'vendedores: % filas del CSV no quedaron en la tabla', faltan; end if;

  select count(*) into faltan from stg_clientes s where not exists (select 1 from clientes t where t.id_punto_sgi = s.id_punto_sgi);
  if faltan > 0 then raise exception 'clientes: % filas del CSV no quedaron en la tabla', faltan; end if;

  select count(*) into faltan
  from stg_asignaciones_ruta s
  join rutas r on r.codigo_ruta = s.codigo_ruta
  join vendedores v on v.nombre = s.vendedor_nombre
  where not exists (select 1 from asignaciones_ruta t where t.ruta_id = r.ruta_id and t.vendedor_id = v.vendedor_id);
  if faltan > 0 then raise exception 'asignaciones_ruta: % filas del CSV no quedaron en la tabla', faltan; end if;

  select count(*) into faltan
  from stg_rutas_puntos s
  join rutas r on r.codigo_ruta = s.codigo_ruta
  where not exists (
    select 1 from rutas_puntos t
    where t.ruta_id = r.ruta_id and t.fecha_ejecucion = s.fecha_ejecucion::date and t.orden_visita = s.orden_visita::smallint
  );
  if faltan > 0 then raise exception 'rutas_puntos: % filas del CSV no quedaron en la tabla', faltan; end if;

  select count(*) into faltan from stg_marcas s where not exists (select 1 from marcas t where t.nombre = s.nombre);
  if faltan > 0 then raise exception 'marcas: % filas del CSV no quedaron en la tabla', faltan; end if;

  select count(*) into faltan from stg_categorias s where not exists (select 1 from categorias t where t.nombre = s.nombre);
  if faltan > 0 then raise exception 'categorias: % filas del CSV no quedaron en la tabla', faltan; end if;

  select count(*) into faltan from stg_subcategorias s where not exists (select 1 from subcategorias t where t.nombre = s.nombre);
  if faltan > 0 then raise exception 'subcategorias: % filas del CSV no quedaron en la tabla', faltan; end if;

  select count(*) into faltan from stg_productos s where not exists (select 1 from productos t where t.cod_producto = s.cod_producto);
  if faltan > 0 then raise exception 'productos: % filas del CSV no quedaron en la tabla', faltan; end if;

  select count(*) into faltan
  from stg_visitas s
  join clientes cl on cl.id_punto_sgi = s.id_punto_sgi
  join vendedores v on v.nombre = s.vendedor_nombre
  where not exists (
    select 1 from visitas t
    where t.cliente_id = cl.cliente_id and t.vendedor_id = v.vendedor_id
      and t.fecha_hora_visita = (to_timestamp(s.fecha_hora_visita, 'YYYY-MM-DD HH24:MI:SS') at time zone 'America/Bogota')
  );
  if faltan > 0 then raise exception 'visitas: % filas del CSV no quedaron en la tabla', faltan; end if;

  select count(*) into faltan
  from stg_ventas s
  join productos p on p.cod_producto = s.cod_producto
  join rutas r on r.codigo_ruta = s.codigo_ruta
  left join clientes cl on cl.id_punto_sgi = s.id_punto_sgi
  where not exists (
    select 1 from ventas t
    where t.ruta_id = r.ruta_id
      and t.producto_id = p.producto_id
      and t.fecha_pedido = s.fecha_pedido::date
      and t.cantidad_vendida = round(s.cantidad_vendida::numeric, 2)
      and coalesce(t.valor_venta_general, -1) = coalesce(round(nullif(s.valor_venta_general, '')::numeric, 2), -1)
      and coalesce(t.cliente_id, -1) = coalesce(cl.cliente_id, -1)
  );
  if faltan > 0 then raise exception 'ventas: % filas del CSV no quedaron en la tabla', faltan; end if;

  raise notice 'OK -- el 100%% de cada CSV esta representado en su tabla destino.';
end $$;

commit;

\echo 'Carga completa y validada (idempotente: seguro sobre base vacia o ya cargada).'

-- ============================================================
-- Para recargar desde cero (DESTRUCTIVO -- borra todo el alcance CENTRO):
--
-- begin;
-- truncate ventas, visitas, rutas_puntos, asignaciones_ruta, clientes,
--   productos, subcategorias, categorias, marcas, vendedores, rutas, zonas,
--   canales, regionales restart identity cascade;
-- commit;
-- ============================================================
