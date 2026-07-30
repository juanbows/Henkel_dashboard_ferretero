-- Esquema inicial — Dashboard de rutas comerciales, canal ferretero
-- Traducido 1:1 del documento de modelo de datos (arquitectura + modelo de datos),
-- con dos adaptaciones propias de Postgres/Supabase:
--   1. text en vez de varchar(n) (convencion idiomatica de Postgres).
--   2. CHECK constraints para los "enums pobres" que el documento dejaba como
--      texto libre con valores permitidos anotados (rol, estado, severidad, etc).
--
-- RLS: se activa en todas las tablas sin policies todavia (solo service_role
-- tiene acceso, que en Supabase evade RLS por defecto). Las policies por rol
-- (admin/gerente/supervisor/vendedor) quedan para cuando exista la capa de auth,
-- tal como se planteo en el documento de arquitectura — dejar las tablas abiertas
-- al anon key hoy seria exponer datos reales de clientes y ventas sin necesidad.

create extension if not exists postgis with schema extensions;

-- ============================================================
-- 1. Nucleo comercial: vendedores, rutas, zonas
-- ============================================================

create table regionales (
  regional_id   bigint generated always as identity primary key,
  nombre        text not null unique
);

create table zonas (
  zona_id       bigint generated always as identity primary key,
  codigo_zona   text unique, -- ausente en 1 de 5 planillas fuente; nulo permitido
  nombre        text not null,
  regional_id   bigint references regionales (regional_id) on delete set null,
  ciudad        text
);

create table vendedores (
  vendedor_id     bigint generated always as identity primary key,
  nombre          text not null,
  rol             text not null check (rol in ('ASM', 'MERCAIMPULSADOR')),
  supervisor_id   bigint references vendedores (vendedor_id) on delete set null,
  activo          boolean not null default true
);

create table rutas (
  ruta_id       bigint generated always as identity primary key,
  codigo_ruta   text not null unique, -- ej. ESF-D-007
  zona_id       bigint references zonas (zona_id) on delete set null,
  activa        boolean not null default true
);

create table asignaciones_ruta (
  asignacion_id   bigint generated always as identity primary key,
  ruta_id         bigint not null references rutas (ruta_id) on delete cascade,
  vendedor_id     bigint not null references vendedores (vendedor_id) on delete restrict,
  fecha_desde     date not null default current_date,
  fecha_hasta     date,
  check (fecha_hasta is null or fecha_hasta >= fecha_desde)
);
create index on asignaciones_ruta (ruta_id);
create index on asignaciones_ruta (vendedor_id);

-- ============================================================
-- 2. Clientes (puntos de venta) — sin llave natural confiable
--    (hallazgo del modelo de datos: NIT / ID PUNTO no son unicos)
-- ============================================================

create table canales (
  canal_id    bigint generated always as identity primary key,
  nombre      text not null unique -- FERRETERO, PAPELERO, ...
);

create table clientes (
  cliente_id        bigint generated always as identity primary key,
  id_punto_sgi      text, -- NO unico: hasta 17% de colision observada en gestionado.xlsx
  nit               text, -- NO unico: hasta 5.5% de colision observada
  razon_social      text not null,
  direccion         text,
  barrio            text,
  zona_id           bigint references zonas (zona_id) on delete set null,
  canal_id          bigint references canales (canal_id) on delete set null,
  tiene_rut         boolean not null default false,
  coordenadas       extensions.geometry(Point, 4326), -- pendiente de export real de SGI
  origen            text not null default 'MANUAL' check (origen in ('SGI', 'MANUAL', 'SOLO_VENTAS')),
  estado            text not null default 'ACTIVO' check (estado in ('ACTIVO', 'ELIMINADO')),
  fecha_creacion    timestamptz not null default now()
);
create index on clientes (id_punto_sgi);
create index on clientes (nit);
create index on clientes (zona_id);
create index clientes_coordenadas_idx on clientes using gist (coordenadas);

create table clientes_depuracion (
  depuracion_id         bigint generated always as identity primary key,
  cliente_id            bigint not null references clientes (cliente_id) on delete cascade,
  cliente_id_duplicado  bigint references clientes (cliente_id) on delete set null,
  motivo                text not null check (motivo in ('POSIBLE_DUPLICADO', 'ACTUALIZAR_DATOS', 'ELIMINAR')),
  estado_revision       text not null default 'PENDIENTE' check (estado_revision in ('PENDIENTE', 'RESUELTO')),
  observacion           text,
  fecha_creacion        timestamptz not null default now()
);
create index on clientes_depuracion (cliente_id);
create index on clientes_depuracion (estado_revision);

-- ============================================================
-- 3. Rutas planificadas y visitas reales
-- ============================================================

create table rutas_puntos (
  ruta_punto_id           bigint generated always as identity primary key,
  ruta_id                 bigint not null references rutas (ruta_id) on delete cascade,
  cliente_id              bigint not null references clientes (cliente_id) on delete cascade,
  fecha_ejecucion         date not null, -- fecha planificada (nombre heredado de la fuente)
  orden_visita            smallint not null check (orden_visita > 0),
  sell_out_referencia     numeric(14, 2),
  origen                  text not null default 'SGI' check (origen in ('SGI', 'MANUAL')),
  duplicado_sospechoso    boolean not null default false,
  unique (ruta_id, fecha_ejecucion, orden_visita)
);
create index on rutas_puntos (cliente_id);
create index on rutas_puntos (ruta_id, fecha_ejecucion);

create table visitas (
  visita_id           bigint generated always as identity primary key,
  ruta_punto_id       bigint references rutas_puntos (ruta_punto_id) on delete set null, -- nulo si fue extraruta
  cliente_id          bigint not null references clientes (cliente_id) on delete cascade,
  vendedor_id         bigint not null references vendedores (vendedor_id) on delete restrict,
  fecha_hora_visita   timestamptz not null,
  coordenadas         extensions.geometry(Point, 4326), -- pendiente de export real de SGI
  resultado           text check (resultado in ('VISITADO', 'NO_VISITADO', 'CERRADO', 'RECHAZADO')),
  pedido_generado     boolean not null default false,
  venta_id            bigint, -- FK diferida a ventas (se agrega mas abajo, ventas aun no existe)
  observacion         text
);
create index on visitas (cliente_id);
create index on visitas (vendedor_id);
create index on visitas (fecha_hora_visita);
create index visitas_coordenadas_idx on visitas using gist (coordenadas);

-- ============================================================
-- 4. Catalogo: marcas, categorias, subcategorias, productos
-- ============================================================

create table marcas (
  marca_id    bigint generated always as identity primary key,
  nombre      text not null unique -- SISTA, PATTEX, LOCTITE, TANGIT
);

create table categorias (
  categoria_id    bigint generated always as identity primary key,
  nombre          text not null unique -- REPARADORES, INSTANTANEOS, POLIURETANO, CONTACTO, PVC, SELLADORES, ELASTOMERICO, PVA, MONTAJE
);

create table subcategorias (
  subcategoria_id   bigint generated always as identity primary key,
  categoria_id      bigint not null references categorias (categoria_id) on delete restrict,
  nombre            text not null unique -- version curada, no el texto crudo del Excel
);

create table subcategoria_alias (
  alias_id          bigint generated always as identity primary key,
  alias_texto       text not null unique, -- variante cruda vista en el Excel (espacios, tildes, mayusculas)
  subcategoria_id    bigint not null references subcategorias (subcategoria_id) on delete cascade
);

create table productos (
  producto_id       bigint generated always as identity primary key,
  cod_producto      text not null unique, -- guardar recortado (trim); ver hallazgo de codigos con padding
  descripcion       text not null,
  marca_id          bigint references marcas (marca_id) on delete set null,
  subcategoria_id   bigint references subcategorias (subcategoria_id) on delete set null,
  sbu               text, -- constante ("ACC") hoy; campo, no tabla, hasta que haya mas de un valor
  activo            boolean not null default true
);
create index on productos (marca_id);
create index on productos (subcategoria_id);

-- ============================================================
-- 5. Ventas (hechos) y catalogos de apoyo
-- ============================================================

create table distribuidores (
  distribuidor_id   bigint generated always as identity primary key,
  nombre            text not null unique
);

create table estados_pedido (
  estado_pedido_id   bigint generated always as identity primary key,
  nombre             text not null unique
);

create table estados_producto (
  estado_producto_id   bigint generated always as identity primary key,
  nombre               text not null unique
);

create table causales_no_entrega (
  causal_id   bigint generated always as identity primary key,
  nombre      text not null unique
);

create table ventas (
  venta_id                  bigint generated always as identity primary key,
  cliente_id                bigint references clientes (cliente_id) on delete set null, -- nulo: sell out no siempre resuelve el punto
  producto_id               bigint not null references productos (producto_id) on delete restrict,
  vendedor_id               bigint references vendedores (vendedor_id) on delete set null,
  ruta_id                   bigint references rutas (ruta_id) on delete set null,
  distribuidor_id           bigint references distribuidores (distribuidor_id) on delete set null,
  canal_venta               text not null check (canal_venta in ('DIRECTO', 'DISTRIBUIDOR')),
  fecha_pedido              date not null,
  fecha_entrega             date,
  cantidad_vendida          numeric(14, 2) not null default 0,
  cantidad_entregada        numeric(14, 2),
  precio_unitario_sugerido  numeric(14, 2),
  descuento_pct             numeric(5, 2),
  valor_venta_general       numeric(14, 2),
  estado_pedido_id          bigint references estados_pedido (estado_pedido_id) on delete set null,
  estado_producto_id        bigint references estados_producto (estado_producto_id) on delete set null,
  causal_no_entrega_id      bigint references causales_no_entrega (causal_id) on delete set null,
  extraruta                 boolean not null default false,
  fuente                    text not null check (fuente in ('SELL_OUT', 'GESTIONADO'))
);
create index on ventas (cliente_id);
create index on ventas (producto_id);
create index on ventas (vendedor_id);
create index on ventas (ruta_id);
create index on ventas (fecha_pedido);

-- ahora que ventas existe, cerramos la FK diferida de visitas
alter table visitas
  add constraint visitas_venta_id_fkey
  foreign key (venta_id) references ventas (venta_id) on delete set null;
create index on visitas (venta_id);

create table metas_mensuales (
  meta_id       bigint generated always as identity primary key,
  ruta_id       bigint not null references rutas (ruta_id) on delete cascade,
  anio          smallint not null,
  mes           smallint not null check (mes between 1 and 12),
  cuota_valor   numeric(14, 2),
  unique (ruta_id, anio, mes)
);

-- ============================================================
-- 6. Analitica: alertas e indicadores
-- ============================================================

create table alertas (
  alerta_id         bigint generated always as identity primary key,
  tipo_alerta       text not null check (tipo_alerta in
    ('SIN_VISITA', 'BAJO_CUMPLIMIENTO', 'POSIBLE_DUPLICADO', 'ZONA_SIN_COBERTURA', 'PUNTO_ATIPICO')),
  nivel             text not null check (nivel in ('CLIENTE', 'VENDEDOR', 'RUTA', 'ZONA')),
  referencia_id     bigint not null, -- id de la entidad segun "nivel"; sin FK fisica por ser polimorfico
  severidad         text not null check (severidad in ('ALTA', 'MEDIA', 'BAJA')),
  fecha_generada    timestamptz not null default now(),
  fecha_resuelta    timestamptz,
  detalle           text
);
create index on alertas (nivel, referencia_id);
create index on alertas (fecha_resuelta) where fecha_resuelta is null; -- alertas activas

create table indicadores (
  indicador_id      bigint generated always as identity primary key,
  tipo_indicador    text not null check (tipo_indicador in
    ('COBERTURA', 'CUMPLIMIENTO', 'SELL_OUT_PROMEDIO', 'GESTIONADO_PROMEDIO', 'DENSIDAD_ZONA', 'RANKING_VENDEDOR')),
  nivel             text not null check (nivel in ('CLIENTE', 'VENDEDOR', 'RUTA', 'ZONA')),
  referencia_id     bigint not null,
  periodo           date not null, -- primer dia del mes que representa
  valor             numeric(14, 4) not null,
  fecha_calculo     timestamptz not null default now(),
  unique (tipo_indicador, nivel, referencia_id, periodo)
);
create index on indicadores (nivel, referencia_id, periodo);

-- ============================================================
-- 7. Row Level Security — activa en todo, sin policies todavia
-- ============================================================

do $$
declare
  t text;
begin
  for t in
    select tablename from pg_tables
    where schemaname = 'public'
  loop
    execute format('alter table public.%I enable row level security;', t);
  end loop;
end $$;
