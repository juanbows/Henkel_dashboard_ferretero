-- Mismo hueco de ETL que dejo subcategoria_id en null (ver migracion
-- 20260831180000): 9 productos quedaron ademas sin marca_id, pese a que la
-- marca esta literalmente en la descripcion. Entre ellos "Pattex Nmc Fu Y
-- Facil 353 G", que solo el mueve $1.029 millones -- en la UI aparecia sin
-- marca al lado mientras el resto mostraba "· LOCTITE", "· TANGIT".
--
-- No se infiere nada: PATTEX/SISTA/TANGIT vienen en el propio nombre.
-- Se deja fuera el centinela "Sin codigo de producto reportado": ese no
-- tiene marca porque no tiene producto.
--
-- Ademas se borran 2 productos huerfanos, duplicados exactos de otros ya
-- existentes y con CERO ventas -- residuo de mezclar el catalogo semilla
-- con la carga incremental:
--   21 "Pattex Nmc Fuerte Y Facil 113G" (las ventas las tiene el 63)
--   68 "TANGIT PVC & CONDUIT 125 ML"    (las ventas las tiene el 54)
-- (auditoria 2026-09-02)

update productos set marca_id = 2
where marca_id is null and descripcion in (
  'Pattex Nmc Fu Y Fácil 353 G', 'Pattex Nmc Fuerte Y Fácil 113G', 'Pattex No Más Clavos 150gr');

update productos set marca_id = 1
where marca_id is null and descripcion in (
  'Sista F101 B&C Blanca 300ml', 'Sista F107 V&A Transpare 300ml',
  'Sista F107 V&A Negro 300ml', 'Sista F110 PMM 300ml', 'Sellad Sista UsoG. Transp300ml');

update productos set marca_id = 4
where marca_id is null and descripcion = 'Soldadu PVC Tangit Sanit 50ml';

delete from productos p
where p.producto_id in (21, 68)
  and not exists (select 1 from ventas v where v.producto_id = p.producto_id);
