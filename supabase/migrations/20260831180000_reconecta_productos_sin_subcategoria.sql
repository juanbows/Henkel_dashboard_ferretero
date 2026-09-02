-- 9 productos habian quedado con subcategoria_id null pese a tener un hogar
-- obvio y ya existente en la taxonomia -- entre ellos Pattex No Mas Clavos,
-- el producto mas vendido de todo el dataset ($1.045 mil millones). El efecto
-- era que "Sin categoria" salia como el bucket de mayor valor de la base
-- (mas que SELLADORES) y MONTAJE se veia diminuto, arruinando cualquier
-- lectura por categoria (hallazgo 2026-08-31, al armar el grafico de
-- distribucion por categoria del detalle de tienda).
--
-- No se inventa taxonomia: cada uno se manda a la subcategoria donde YA vive
-- su hermano de la misma linea y formato:
--   Pattex Nmc / No Mas Clavos   -> MONTAJE / NMC (3), junto a "Pattex Nmc Fuerte Y Facil 227G"
--   Sista F101/F107/F110 300ml   -> SELLADORES / Selladores - 100% (16), la linea 300ml
--                                   (F107 V&A Transp = "Sista DC V&A Transp 300", etc.)
--   Sellad Sista UsoG. Transp    -> SELLADORES / Selladores - 100% (16), = "Sistadc Usogral Transp 300"
--   Soldadu PVC Tangit Sanit     -> PVC / PVC (8)
--   TANGIT PVC & CONDUIT 125 ML  -> PVC / PVC (8), duplicado de uno ya mapeado ahi
--
-- Se deja fuera a proposito el producto centinela "Sin codigo de producto
-- reportado en el Excel fuente": ese SI es un hueco real de datos y debe
-- seguir contando como "Sin categoria".
--
-- El `where subcategoria_id is null` hace la migracion idempotente y evita
-- pisar una correccion posterior hecha a mano.

update productos set subcategoria_id = 3
where subcategoria_id is null
  and descripcion in (
    'Pattex Nmc Fu Y Fácil 353 G',
    'Pattex Nmc Fuerte Y Fácil 113G',
    'Pattex No Más Clavos 150gr'
  );

update productos set subcategoria_id = 16
where subcategoria_id is null
  and descripcion in (
    'Sista F101 B&C Blanca 300ml',
    'Sista F107 V&A Transpare 300ml',
    'Sista F107 V&A Negro 300ml',
    'Sista F110 PMM 300ml',
    'Sellad Sista UsoG. Transp300ml'
  );

update productos set subcategoria_id = 8
where subcategoria_id is null
  and descripcion in (
    'Soldadu PVC Tangit Sanit 50ml',
    'TANGIT PVC & CONDUIT 125 ML'
  );
