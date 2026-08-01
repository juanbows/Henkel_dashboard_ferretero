-- Carga los CSV de supabase/seed/ (alcance CENTRO, 5 rutas de julio 2026) a
-- las tablas reales de Supabase, resolviendo las llaves naturales de los CSV
-- (codigo_ruta, nit, nombre de vendedor, cod_producto, etc.) contra los IDs
-- que Postgres genera al insertar.
--
-- Requiere que las migraciones de supabase/migrations/ ya esten aplicadas
-- (20260730104821_esquema_inicial.sql y 20260731190000_agrega_rol_coordinador.sql).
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
-- Seguridad: aborta si cualquier tabla destino ya tiene filas, para no
-- duplicar datos en una segunda corrida por error. Si de verdad quieres
-- recargar, trunca las tablas vos mismo primero (ver seccion al final).

\set ON_ERROR_STOP on

begin;

do $$
begin
  if (select count(*) from clientes) > 0 or (select count(*) from ventas) > 0 then
    raise exception 'clientes o ventas ya tienen filas -- este loader es para una carga inicial. Trunca las tablas del alcance CENTRO primero si de verdad quieres recargar (ver el final de este archivo).';
  end if;
end $$;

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
-- 1. regionales, canales, zonas, rutas
-- ============================================================
insert into regionales (nombre)
select distinct nombre from stg_regionales;

insert into canales (nombre)
select distinct nombre from stg_canales;

insert into zonas (codigo_zona, nombre, regional_id, ciudad)
select nullif(s.codigo_zona, ''), s.nombre, r.regional_id, nullif(s.ciudad, '')
from stg_zonas s
join regionales r on r.nombre = s.regional_nombre;

insert into rutas (codigo_ruta, activa)
select codigo_ruta, activa::boolean from stg_rutas;

-- ============================================================
-- 2. vendedores (dos pasadas: primero sin supervisor, luego se resuelve
--    el autorreferencial por nombre+rol)
-- ============================================================
insert into vendedores (nombre, rol, activo)
select nombre, rol, activo::boolean from stg_vendedores;

update vendedores v
set supervisor_id = sup.vendedor_id
from stg_vendedores s
join vendedores sup on sup.nombre = s.supervisor_nombre
where v.nombre = s.nombre and v.rol = s.rol
  and s.supervisor_nombre is not null and s.supervisor_nombre <> '';

-- ============================================================
-- 3. clientes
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
left join canales c on c.nombre = s.canal_nombre;

-- ============================================================
-- 4. asignaciones_ruta
-- ============================================================
insert into asignaciones_ruta (ruta_id, vendedor_id, fecha_desde, fecha_hasta)
select r.ruta_id, v.vendedor_id, s.fecha_desde::date, nullif(s.fecha_hasta, '')::date
from stg_asignaciones_ruta s
join rutas r on r.codigo_ruta = s.codigo_ruta
join vendedores v on v.nombre = s.vendedor_nombre;

-- ============================================================
-- 5. rutas_puntos
-- ============================================================
insert into rutas_puntos (ruta_id, cliente_id, fecha_ejecucion, orden_visita, sell_out_referencia, origen, duplicado_sospechoso)
select r.ruta_id, cl.cliente_id, s.fecha_ejecucion::date, s.orden_visita::smallint,
       nullif(s.sell_out_referencia, '')::numeric, s.origen, s.duplicado_sospechoso::boolean
from stg_rutas_puntos s
join rutas r on r.codigo_ruta = s.codigo_ruta
join clientes cl on cl.id_punto_sgi = s.id_punto_sgi;

-- ============================================================
-- 6. marcas, categorias, subcategorias, productos
-- ============================================================
insert into marcas (nombre) select distinct nombre from stg_marcas;
insert into categorias (nombre) select distinct nombre from stg_categorias;

insert into subcategorias (categoria_id, nombre)
select c.categoria_id, s.nombre
from stg_subcategorias s
join categorias c on c.nombre = s.categoria_nombre;

insert into productos (cod_producto, descripcion, marca_id, subcategoria_id, sbu, activo)
select s.cod_producto, s.descripcion, m.marca_id, sc.subcategoria_id, nullif(s.sbu, ''), s.activo::boolean
from stg_productos s
left join marcas m on m.nombre = s.marca_nombre
left join subcategorias sc on sc.nombre = s.subcategoria_nombre;

-- ============================================================
-- 7. visitas (ruta_punto_id y coordenadas quedan NULL -- ver README del seed)
-- ============================================================
insert into visitas (cliente_id, vendedor_id, fecha_hora_visita, resultado, pedido_generado, observacion)
select
  cl.cliente_id,
  v.vendedor_id,
  to_timestamp(s.fecha_hora_visita, 'YYYY-MM-DD HH24:MI:SS') at time zone 'America/Bogota',
  s.resultado,
  s.pedido_generado::boolean,
  nullif(s.observacion, '')
from stg_visitas s
join clientes cl on cl.id_punto_sgi = s.id_punto_sgi
join vendedores v on v.nombre = s.vendedor_nombre;

-- ============================================================
-- 8. ventas (cliente_id y vendedor_id nulos cuando no cruzan -- el esquema
--    ya lo permite. producto_id es NOT NULL, join interno; el seed ya
--    garantiza que todo cod_producto en ventas existe en productos)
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
left join vendedores v on v.nombre = s.vendedor_nombre;

-- ============================================================
-- Validacion: filas cargadas vs filas del CSV (deben coincidir exacto)
-- ============================================================
do $$
declare
  r record;
  bien boolean := true;
begin
  for r in
    select * from (values
      ('regionales', (select count(*) from regionales), (select count(*) from stg_regionales)),
      ('canales', (select count(*) from canales), (select count(*) from stg_canales)),
      ('zonas', (select count(*) from zonas), (select count(*) from stg_zonas)),
      ('rutas', (select count(*) from rutas), (select count(*) from stg_rutas)),
      ('vendedores', (select count(*) from vendedores), (select count(*) from stg_vendedores)),
      ('asignaciones_ruta', (select count(*) from asignaciones_ruta), (select count(*) from stg_asignaciones_ruta)),
      ('clientes', (select count(*) from clientes), (select count(*) from stg_clientes)),
      ('rutas_puntos', (select count(*) from rutas_puntos), (select count(*) from stg_rutas_puntos)),
      ('marcas', (select count(*) from marcas), (select count(*) from stg_marcas)),
      ('categorias', (select count(*) from categorias), (select count(*) from stg_categorias)),
      ('subcategorias', (select count(*) from subcategorias), (select count(*) from stg_subcategorias)),
      ('productos', (select count(*) from productos), (select count(*) from stg_productos)),
      ('visitas', (select count(*) from visitas), (select count(*) from stg_visitas)),
      ('ventas', (select count(*) from ventas), (select count(*) from stg_ventas))
    ) as t(tabla, cargadas, csv)
  loop
    if r.cargadas <> r.csv then
      bien := false;
      raise warning '% : % cargadas vs % en el CSV -- NO coinciden', r.tabla, r.cargadas, r.csv;
    else
      raise notice '% : % filas OK', r.tabla, r.cargadas;
    end if;
  end loop;
  if not bien then
    raise exception 'Alguna tabla no cargo el 100%% de su CSV -- revisa los warnings arriba antes de hacer commit.';
  end if;
end $$;

commit;

\echo 'Carga completa y validada.'

-- ============================================================
-- Para recargar desde cero (DESTRUCTIVO -- borra todo el alcance CENTRO):
--
-- begin;
-- truncate ventas, visitas, rutas_puntos, asignaciones_ruta, clientes,
--   productos, subcategorias, categorias, marcas, vendedores, rutas, zonas,
--   canales, regionales restart identity cascade;
-- commit;
-- ============================================================
