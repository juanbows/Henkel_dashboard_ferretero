-- Caché de distancia/tiempo entre paradas consecutivas, por par de puntos.
-- Ver docs/diseno-cache-distancias-tramos.md para el diseño completo y el
-- razonamiento (por que por par y no por ruta completa, invalidacion, etc).

create table tramos_distancia (
  tramo_id            bigint generated always as identity primary key,
  cliente_origen_id    bigint not null references clientes (cliente_id) on delete cascade,
  cliente_destino_id   bigint not null references clientes (cliente_id) on delete cascade,
  perfil_viaje         text not null default 'DRIVING' check (perfil_viaje in ('DRIVING', 'WALKING', 'MOTOCICLETA')),
  proveedor            text check (proveedor in ('ORS', 'GOOGLE')),
  distancia_metros     numeric,
  duracion_segundos    numeric,
  geometria            extensions.geometry(LineString, 4326), -- opcional: trazado real sobre calle
  fecha_calculo        timestamptz not null default now(),
  unique (cliente_origen_id, cliente_destino_id, perfil_viaje)
);
create index on tramos_distancia (cliente_origen_id);
create index on tramos_distancia (cliente_destino_id);

alter table tramos_distancia enable row level security; -- sin policies todavia, igual que el resto del esquema

-- Invalidacion: si se corrige la coordenada de un cliente, los tramos que lo
-- involucran (como origen o destino) quedan obsoletos y se recalculan la
-- proxima vez que alguien pida ver esa ruta (perezoso, no inmediato).
create or replace function invalidar_tramos_distancia() returns trigger as $$
begin
  if new.coordenadas is distinct from old.coordenadas then
    delete from tramos_distancia
    where cliente_origen_id = new.cliente_id or cliente_destino_id = new.cliente_id;
  end if;
  return new;
end;
$$ language plpgsql;

create trigger trg_invalidar_tramos_distancia
  after update of coordenadas on clientes
  for each row execute function invalidar_tramos_distancia();
