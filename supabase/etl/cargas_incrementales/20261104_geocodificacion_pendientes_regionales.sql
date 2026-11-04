-- 2026-11-04 · Coordenadas de Google para tiendas de rutero sin coordenada
-- (supabase/etl/geocodificar_pendientes_regionales.py), todas las regionales.
--
-- Filtros: municipio de la zona (o del barrio si lo nombra), resultado de Google
-- dentro de ese municipio, calidad ROOFTOP/RANGE_INTERPOLATED (GEOMETRIC_CENTER
-- solo en veredas y kilometros), misma via, mismo cruce, misma letra y mismo
-- numero de puerta, Sur solo si se pidio, dentro del area de las tiendas ya
-- geocodificadas de su zona (p95 + 1 km), sin ambiguedad entre municipios y
-- sin dos tiendas en el mismo punto.
--
-- 282 pendientes: 74 resueltos, 208 sin resolver. Despues, al cruzarlas con el
-- rutero (20261104_rectificacion_por_rutero.sql), 6 de las 74 quedaron a mas de 9 km
-- de sus vecinas de visita en todos sus dias (una de Sogamoso, a 159 km) y se
-- devolvieron a null. Este archivo ya no las incluye: quedan 68.
-- Por regional (resueltos / sin resolver):
--   ANTIOQUIA    38 / 96
--   CENTRO       35 / 70
--   COSTA         1 / 38
--   ORIENTE       0 / 4
-- Motivos sin resolver:
--   DIRECCION_NO_INTERPRETABLE   41
--   OTRO_NUMERO                  37
--   CENTROIDE_DE_MUNICIPIO       30
--   OTRO_MUNICIPIO               19
--   CENTRO_DE_VIA                19
--   SIN_DIRECCION                18
--   FUERA_DE_SU_ZONA             10
--   AMBIGUO_ENTRE_MUNICIPIOS     7
--   OTRA_VIA                     5
--   SUR_EN_EL_NORTE              5
--   SIN_MUNICIPIO                4
--   APILADO                      4
--   SUR_NO_PEDIDO                3
--   VEREDA_COMO_NEGOCIO          3
--   OTRO_CRUCE                   2
--   OTRA_LETRA                   1
--
-- Sin nombres ni direcciones de clientes (Ley 1581): trazabilidad por cliente_id.
-- Idempotente: 'and coordenadas is null' no pisa coordenadas existentes.
--
-- Pendientes = clientes ACTIVO sin coordenada con al menos una visita de rutero:
--   select distinct on (c.cliente_id) c.cliente_id, c.zona_id, c.direccion, c.barrio,
--          z.nombre zona, g.nombre regional, r.codigo_ruta
--   from clientes c join rutas_puntos p using (cliente_id) join rutas r using (ruta_id)
--   left join regionales g on g.regional_id = r.regional_id
--   left join zonas z on z.zona_id = c.zona_id
--   where c.coordenadas is null and c.estado = 'ACTIVO'
--   order by c.cliente_id, p.fecha_ejecucion desc;

-- 2999: RANGE_INTERPOLATED, Itagui (ESF-D-005)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.59711380000002, 6.1816892), 4326) where cliente_id = 2999 and coordenadas is null;
-- 3167: ROOFTOP, Bello (ESF-D-006)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.559879, 6.337373899999999), 4326) where cliente_id = 3167 and coordenadas is null;
-- 3181: ROOFTOP, Medellin (ESF-D-006)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.5464257, 6.2991131), 4326) where cliente_id = 3181 and coordenadas is null;
-- 3242: ROOFTOP, Medellin (ESF-D-006)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.5726722, 6.3092016), 4326) where cliente_id = 3242 and coordenadas is null;
-- 3265: ROOFTOP, Girardota (ESF-D-006)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.446558, 6.3731278), 4326) where cliente_id = 3265 and coordenadas is null;
-- 3267: ROOFTOP, Girardota (ESF-D-006)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.447819, 6.376607000000001), 4326) where cliente_id = 3267 and coordenadas is null;
-- 3268: ROOFTOP, Girardota (ESF-D-006)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.4462246, 6.3709617), 4326) where cliente_id = 3268 and coordenadas is null;
-- 3272: GEOMETRIC_CENTER, Girardota (ESF-D-006)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.4597342, 6.3516466), 4326) where cliente_id = 3272 and coordenadas is null;
-- 3274: ROOFTOP, Girardota (ESF-D-006)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.4471973, 6.378479), 4326) where cliente_id = 3274 and coordenadas is null;
-- 4511: ROOFTOP, Medellin (ESF-D-005)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.5782607, 6.231595), 4326) where cliente_id = 4511 and coordenadas is null;
-- 4540: RANGE_INTERPOLATED, Itagui (ESF-D-005)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.6067381, 6.1751457), 4326) where cliente_id = 4540 and coordenadas is null;
-- 4550: ROOFTOP, Medellin (ESF-D-006)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.5998657, 6.2321414), 4326) where cliente_id = 4550 and coordenadas is null;
-- 4551: RANGE_INTERPOLATED, Medellin (ESF-D-006)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.60068319999999, 6.2320132), 4326) where cliente_id = 4551 and coordenadas is null;
-- 4552: ROOFTOP, Medellin (ESF-D-006)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.598136, 6.233014000000001), 4326) where cliente_id = 4552 and coordenadas is null;
-- 4557: ROOFTOP, Medellin (ESF-D-006)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.6174492, 6.2599275), 4326) where cliente_id = 4557 and coordenadas is null;
-- 4573: ROOFTOP, Medellin (ESF-D-006)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.5875792, 6.237578), 4326) where cliente_id = 4573 and coordenadas is null;
-- 4702: ROOFTOP, Medellin (ESF-D-006)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.6174492, 6.2599275), 4326) where cliente_id = 4702 and coordenadas is null;
-- 4731: ROOFTOP, Medellin (ESF-D-006)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.539991, 6.242858), 4326) where cliente_id = 4731 and coordenadas is null;
-- 4739: ROOFTOP, Medellin (ESF-D-006)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.5483017, 6.2980357), 4326) where cliente_id = 4739 and coordenadas is null;
-- 4749: RANGE_INTERPOLATED, El Carmen de Viboral (ANT-ORIENTE)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.33504760000001, 6.0923321), 4326) where cliente_id = 4749 and coordenadas is null;
-- 4753: ROOFTOP, El Carmen de Viboral (ANT-ORIENTE)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.33093140000001, 6.0759402), 4326) where cliente_id = 4753 and coordenadas is null;
-- 4755: RANGE_INTERPOLATED, El Carmen de Viboral (ANT-ORIENTE)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.3298916, 6.0684008), 4326) where cliente_id = 4755 and coordenadas is null;
-- 4756: ROOFTOP, El Carmen de Viboral (ANT-ORIENTE)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.33162209999999, 6.0735776), 4326) where cliente_id = 4756 and coordenadas is null;
-- 4758: RANGE_INTERPOLATED, El Carmen de Viboral (ANT-ORIENTE)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.3373241, 6.086180199999999), 4326) where cliente_id = 4758 and coordenadas is null;
-- 4761: ROOFTOP, El Santuario (ANT-ORIENTE)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.262107, 6.136791), 4326) where cliente_id = 4761 and coordenadas is null;
-- 4762: ROOFTOP, El Santuario (ANT-ORIENTE)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.262107, 6.136791), 4326) where cliente_id = 4762 and coordenadas is null;
-- 4772: ROOFTOP, Guarne (ANT-ORIENTE)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.4449968, 6.2832849), 4326) where cliente_id = 4772 and coordenadas is null;
-- 4773: ROOFTOP, Guarne (ANT-ORIENTE)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.44445429999999, 6.2803583), 4326) where cliente_id = 4773 and coordenadas is null;
-- 4780: ROOFTOP, Guarne (ANT-ORIENTE)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.441265, 6.277597999999999), 4326) where cliente_id = 4780 and coordenadas is null;
-- 4791: ROOFTOP, La Ceja (ANT-ORIENTE)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.4336625, 6.0307689), 4326) where cliente_id = 4791 and coordenadas is null;
-- 4796: ROOFTOP, La Ceja (ANT-ORIENTE)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.4336625, 6.0307689), 4326) where cliente_id = 4796 and coordenadas is null;
-- 4798: ROOFTOP, La Ceja (ANT-ORIENTE)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.4333947, 6.033502299999999), 4326) where cliente_id = 4798 and coordenadas is null;
-- 4810: RANGE_INTERPOLATED, Marinilla (ANT-ORIENTE)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.3377907, 6.1741234), 4326) where cliente_id = 4810 and coordenadas is null;
-- 4811: ROOFTOP, Marinilla (ANT-ORIENTE)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.3406031, 6.1762764), 4326) where cliente_id = 4811 and coordenadas is null;
-- 4856: GEOMETRIC_CENTER, Rionegro (ANT-ORIENTE)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.3842125, 6.1608181), 4326) where cliente_id = 4856 and coordenadas is null;
-- 6803: ROOFTOP, Medellin (ESF-D-006)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.573213, 6.249027), 4326) where cliente_id = 6803 and coordenadas is null;
-- 4263: ROOFTOP, Bogota (ESF-D-007)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1761837, 4.6492889), 4326) where cliente_id = 4263 and coordenadas is null;
-- 4264: RANGE_INTERPOLATED, Bogota (ESF-D-007)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.176307, 4.6421383), 4326) where cliente_id = 4264 and coordenadas is null;
-- 4266: ROOFTOP, Bogota (ESF-D-007)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.16641, 4.632620999999999), 4326) where cliente_id = 4266 and coordenadas is null;
-- 4275: ROOFTOP, Bogota (ESF-D-007)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.17638099999999, 4.612735199999999), 4326) where cliente_id = 4275 and coordenadas is null;
-- 4277: ROOFTOP, Bogota (ESF-D-007)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0976651, 4.5605635), 4326) where cliente_id = 4277 and coordenadas is null;
-- 4278: ROOFTOP, Bogota (ESF-D-007)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08874879999999, 4.5628407), 4326) where cliente_id = 4278 and coordenadas is null;
-- 4285: ROOFTOP, Bogota (ESF-D-007)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.081093, 4.603295), 4326) where cliente_id = 4285 and coordenadas is null;
-- 4293: ROOFTOP, Bogota (ESF-D-007)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.082409, 4.604258), 4326) where cliente_id = 4293 and coordenadas is null;
-- 4317: ROOFTOP, Bogota (ESF-D-007)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1447397, 4.67542), 4326) where cliente_id = 4317 and coordenadas is null;
-- 4347: ROOFTOP, Bogota (ESF-D-007)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1684484, 4.5727494), 4326) where cliente_id = 4347 and coordenadas is null;
-- 4364: ROOFTOP, Bogota (ESF-D-007)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1376559, 4.6414552), 4326) where cliente_id = 4364 and coordenadas is null;
-- 4365: ROOFTOP, Bogota (ESF-D-007)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07498369999999, 4.6365893), 4326) where cliente_id = 4365 and coordenadas is null;
-- 4366: RANGE_INTERPOLATED, Bogota (ESF-D-007)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0652837, 4.6481735), 4326) where cliente_id = 4366 and coordenadas is null;
-- 4368: ROOFTOP, Bogota (ESF-D-007)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0645489, 4.6696901), 4326) where cliente_id = 4368 and coordenadas is null;
-- 4369: ROOFTOP, Bogota (ESF-D-007)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.064185, 4.6556733), 4326) where cliente_id = 4369 and coordenadas is null;
-- 4370: ROOFTOP, Bogota (ESF-D-007)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0709558, 4.6588417), 4326) where cliente_id = 4370 and coordenadas is null;
-- 4372: ROOFTOP, Bogota (ESF-D-007)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0890084, 4.612814699999999), 4326) where cliente_id = 4372 and coordenadas is null;
-- 4381: ROOFTOP, Bogota (ESF-D-008)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1950876, 4.602259), 4326) where cliente_id = 4381 and coordenadas is null;
-- 4391: ROOFTOP, Bogota (ESF-D-008)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.17824329999999, 4.6306785), 4326) where cliente_id = 4391 and coordenadas is null;
-- 4401: ROOFTOP, Bogota (ESF-D-008)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.193928, 4.639768), 4326) where cliente_id = 4401 and coordenadas is null;
-- 4402: ROOFTOP, Bogota (ESF-D-008)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.194176, 4.6400998), 4326) where cliente_id = 4402 and coordenadas is null;
-- 4403: ROOFTOP, Bogota (ESF-D-008)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1944279, 4.635645100000001), 4326) where cliente_id = 4403 and coordenadas is null;
-- 4404: ROOFTOP, Bogota (ESF-D-008)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.19762779999999, 4.641276599999999), 4326) where cliente_id = 4404 and coordenadas is null;
-- 4423: ROOFTOP, Bogota (ESF-D-008)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1984197, 4.6365966), 4326) where cliente_id = 4423 and coordenadas is null;
-- 4434: RANGE_INTERPOLATED, Bogota (ESF-D-009)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1661015, 4.6391851), 4326) where cliente_id = 4434 and coordenadas is null;
-- 4453: ROOFTOP, Bogota (ESF-D-009)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.170323, 4.642075), 4326) where cliente_id = 4453 and coordenadas is null;
-- 4458: ROOFTOP, Bogota (ESF-D-009)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1756628, 4.6463207), 4326) where cliente_id = 4458 and coordenadas is null;
-- 4459: ROOFTOP, Bogota (ESF-D-009)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.160646, 4.639960900000001), 4326) where cliente_id = 4459 and coordenadas is null;
-- 4467: ROOFTOP, Bogota (ESF-D-009)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.161592, 4.641020999999999), 4326) where cliente_id = 4467 and coordenadas is null;
-- 4471: ROOFTOP, Bogota (ESF-D-009)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1736959, 4.6378512), 4326) where cliente_id = 4471 and coordenadas is null;
-- 4472: RANGE_INTERPOLATED, Bogota (ESF-D-009)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1759033, 4.6491362), 4326) where cliente_id = 4472 and coordenadas is null;
-- 6415: RANGE_INTERPOLATED, Santa Marta (ESF-D-016)
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12737249999999, 11.2341213), 4326) where cliente_id = 6415 and coordenadas is null;
