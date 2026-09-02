-- Duplicados de cliente causados por el digito de verificacion del NIT:
-- una carga trajo el NIT con DV y otra sin el, creando dos clientes para
-- el mismo negocio (mismo nombre Y misma direccion):
--   10337368489 / 1033736848 · 798692661 / 79869266 · 520555537 / 52055553 ...
-- 13 pares difieren solo por ese digito y 2 tienen NIT identico: 15 pares
-- que son con certeza la misma tienda. 11 de ellos venian partiendo el
-- historial de compras en dos (ej. 1 venta en un id y 3 en el otro), lo
-- que rompe "frecuencia de compra" y "ultima compra" del panel.
--
-- Se conserva el cliente_id menor y se le rellenan los campos que le
-- falten desde el duplicado (coordenada, NIT completo, direccion, barrio,
-- zona, id SGI) para no perder dato. Ventas y rutero se repuntan al
-- sobreviviente; el duplicado se borra.
--
-- NO se toca el par "RAFAEL ANTONIO PEREZ RODRIGUEZ" (492 / 1569): mismo
-- nombre y direccion pero NITs realmente distintos (80281984 vs
-- 1058274075), puede ser homonimo o dos personas en el mismo local. Queda
-- registrado en clientes_depuracion para revision humana.
-- (auditoria 2026-09-02)

begin;

create temporary table _fusion as
select least(a.cliente_id, b.cliente_id)    as sobreviviente,
       greatest(a.cliente_id, b.cliente_id) as duplicado
from clientes a
join clientes b
  on a.cliente_id < b.cliente_id
 and upper(btrim(a.razon_social)) = upper(btrim(b.razon_social))
 and upper(btrim(coalesce(a.direccion,''))) = upper(btrim(coalesce(b.direccion,'')))
where a.nit is not null and b.nit is not null
  and (a.nit = b.nit or a.nit like b.nit||'%' or b.nit like a.nit||'%');

-- rellenar huecos del sobreviviente con lo que tenga el duplicado
update clientes s set
  coordenadas  = coalesce(s.coordenadas,  d.coordenadas),
  direccion    = coalesce(nullif(btrim(s.direccion),''),   d.direccion),
  barrio       = coalesce(nullif(btrim(s.barrio),''),      d.barrio),
  zona_id      = coalesce(s.zona_id,      d.zona_id),
  canal_id     = coalesce(s.canal_id,     d.canal_id),
  id_punto_sgi = coalesce(s.id_punto_sgi, d.id_punto_sgi),
  nit          = case when length(coalesce(d.nit,'')) > length(coalesce(s.nit,'')) then d.nit else s.nit end
from _fusion f join clientes d on d.cliente_id = f.duplicado
where s.cliente_id = f.sobreviviente;

update ventas v set cliente_id = f.sobreviviente
from _fusion f where v.cliente_id = f.duplicado;

update rutas_puntos rp set cliente_id = f.sobreviviente
from _fusion f where rp.cliente_id = f.duplicado;

-- el repunte puede dejar dos paradas del mismo cliente en la misma
-- ruta+fecha (ambos ids estaban en el rutero ese dia): dejar una
delete from rutas_puntos rp
where rp.ruta_punto_id in (
  select ruta_punto_id from (
    select ruta_punto_id,
           row_number() over (partition by ruta_id, cliente_id, fecha_ejecucion order by ruta_punto_id) rn
    from rutas_puntos) t
  where rn > 1);

insert into clientes_depuracion (cliente_id, cliente_id_duplicado, motivo, estado_revision, observacion)
select f.sobreviviente, f.duplicado, 'POSIBLE_DUPLICADO', 'RESUELTO',
       'Fusionado automaticamente: mismo nombre y direccion, NIT igual o diferente solo por digito de verificacion (auditoria 2026-09-02).'
from _fusion f;

delete from clientes c using _fusion f where c.cliente_id = f.duplicado;

-- pendientes de ojo humano: mismo nombre+direccion pero NIT realmente
-- distinto, y NITs repetidos con razon social distinta.
insert into clientes_depuracion (cliente_id, cliente_id_duplicado, motivo, estado_revision, observacion)
select a.cliente_id, b.cliente_id, 'POSIBLE_DUPLICADO', 'PENDIENTE',
       'Mismo nombre y direccion pero NIT distinto ('||a.nit||' vs '||b.nit||') -- puede ser homonimo o dos negocios en el mismo local.'
from clientes a join clientes b
  on a.cliente_id < b.cliente_id
 and upper(btrim(a.razon_social)) = upper(btrim(b.razon_social))
 and upper(btrim(coalesce(a.direccion,''))) = upper(btrim(coalesce(b.direccion,'')))
where a.nit is not null and b.nit is not null and a.nit <> b.nit
  and not (a.nit like b.nit||'%' or b.nit like a.nit||'%')
  and not exists (select 1 from clientes_depuracion cd where cd.cliente_id=a.cliente_id and cd.cliente_id_duplicado=b.cliente_id);

insert into clientes_depuracion (cliente_id, cliente_id_duplicado, motivo, estado_revision, observacion)
select a.cliente_id, b.cliente_id, 'POSIBLE_DUPLICADO', 'PENDIENTE',
       'Mismo NIT ('||a.nit||') con razon social distinta: "'||a.razon_social||'" vs "'||b.razon_social||'".'
from clientes a join clientes b
  on a.cliente_id < b.cliente_id and a.nit = b.nit
where a.nit is not null and btrim(a.nit) <> ''
  and upper(btrim(a.razon_social)) <> upper(btrim(b.razon_social))
  and not exists (select 1 from clientes_depuracion cd where cd.cliente_id=a.cliente_id and cd.cliente_id_duplicado=b.cliente_id);

drop table _fusion;

commit;
