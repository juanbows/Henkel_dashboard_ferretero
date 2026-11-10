-- 2026-11-10 · Segunda pasada de coordenadas para tiendas de rutero sin coordenada.
-- Generado con supabase/etl/geocodificar_por_cruce_y_rutero.py (ver su docstring).
-- Idempotente: 'and coordenadas is null'. ESTADO: EJECUTADO el 2026-11-10 (34 filas; antes se
-- ensayo con rollback). Tiendas con coordenada: 4.941 -> 4.975. Google Places sigue sin
-- habilitar en la llave. Las coordenadas de los ruteros de noviembre de Costa (31) se
-- descartaron: caen apiladas sobre otras tiendas (17 en el punto de 3535, 9 en el de 3320).
--
-- 207 tiendas sin coordenada; 34 rellenos: DIRECCION 3, DIRECCION_ZONA 8, MISMA_CUADRA 3, CRUCE 20.
-- Todas encajan en su rutero (a 2,5 km o menos de una vecina de visita en la mitad
-- o mas de sus dias). Quedan a mano:
--   CRUCE_NO_ES_CRUCE            46
--   SIN_CANDIDATOS               34
--   APILADO_CON_3535             17
--   CENTROIDE_DE_MUNICIPIO       10
--   APILADO_CON_3320             9
--   CRUCE_OTRO_MUNICIPIO         8
--   OTRO_NUMERO                  7
--   CENTRO_DE_VIA                7
--   DIRECCION_NO_ENCAJA          7
--   OTRO_MUNICIPIO               5
--   SIN_DIAS_EVALUABLES          5
--   VEREDA_COMO_NEGOCIO          3
--   OTRA_VIA                     3
--   ARCHIVO_NO_ENCAJA            2
--   CRUCE_OTRO_CRUCE             2
--   SUR_EN_EL_NORTE              2
--   SUR_NO_PEDIDO                2
--   APILADO_CON_3333             1
--   CANDIDATOS_DISTINTOS         1
--   OTRA_LETRA                   1
--   CRUCE_MISMA_VIA              1
--
-- Sin nombres ni direcciones de clientes (Ley 1581): trazabilidad por cliente_id.

-- 4747 ANT-ORIENTE: CRUCE, El Carmen de Viboral, Antioquia, encaje 1.00
update clientes set coordenadas = st_setsrid(st_makepoint(-75.3358293, 6.08344), 4326) where cliente_id = 4747 and coordenadas is null;
-- 4751 ANT-ORIENTE: CRUCE, El Carmen de Viboral, Antioquia, encaje 1.00
update clientes set coordenadas = st_setsrid(st_makepoint(-75.33584499999999, 6.0917883), 4326) where cliente_id = 4751 and coordenadas is null;
-- 4815 ANT-ORIENTE: MISMA_CUADRA, Marinilla, Antioquia, encaje 1.00
update clientes set coordenadas = st_setsrid(st_makepoint(-75.3290573, 6.1666187), 4326) where cliente_id = 4815 and coordenadas is null;
-- 4817 ANT-ORIENTE: DIRECCION, Marinilla, Antioquia, encaje 1.00 (misma esquina que 4818)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.3385583, 6.169073000000001), 4326) where cliente_id = 4817 and coordenadas is null;
-- 4818 ANT-ORIENTE: DIRECCION, Marinilla, Antioquia, encaje 1.00 (misma esquina que 4817)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.3385891, 6.169068), 4326) where cliente_id = 4818 and coordenadas is null;
-- 3010 ESF-D-005: DIRECCION, Medellín, Antioquia, encaje 1.00 (misma esquina que 3054)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.58407749999999, 6.256599599999999), 4326) where cliente_id = 3010 and coordenadas is null;
-- 4526 ESF-D-005: MISMA_CUADRA, Sabaneta, Antioquia, encaje 1.00 (misma esquina que 2960)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.62105, 6.1449734), 4326) where cliente_id = 4526 and coordenadas is null;
-- 4532 ESF-D-005: CRUCE, Envigado, Antioquia, encaje 1.00
update clientes set coordenadas = st_setsrid(st_makepoint(-75.58396830000001, 6.1702464), 4326) where cliente_id = 4532 and coordenadas is null;
-- 4536 ESF-D-005: DIRECCION_ZONA, Medellín, encaje 1.00
update clientes set coordenadas = st_setsrid(st_makepoint(-75.57011279999999, 6.2434457), 4326) where cliente_id = 4536 and coordenadas is null;
-- 4635 ESF-D-006: DIRECCION_ZONA, Medellín, encaje 1.00 (misma esquina que 4636)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.5782661, 6.3012695), 4326) where cliente_id = 4635 and coordenadas is null;
-- 4636 ESF-D-006: DIRECCION_ZONA, Medellín, encaje 1.00 (misma esquina que 4635)
update clientes set coordenadas = st_setsrid(st_makepoint(-75.5782452, 6.3012773), 4326) where cliente_id = 4636 and coordenadas is null;
-- 4640 ESF-D-006: DIRECCION_ZONA, Medellín, encaje 1.00
update clientes set coordenadas = st_setsrid(st_makepoint(-75.5852948, 6.3091759), 4326) where cliente_id = 4640 and coordenadas is null;
-- 4691 ESF-D-006: DIRECCION_ZONA, Medellín, encaje 1.00
update clientes set coordenadas = st_setsrid(st_makepoint(-75.57797699999999, 6.285477999999999), 4326) where cliente_id = 4691 and coordenadas is null;
-- 4696 ESF-D-006: CRUCE, Medellin, Antioquia, encaje 1.00
update clientes set coordenadas = st_setsrid(st_makepoint(-75.580291, 6.2740145), 4326) where cliente_id = 4696 and coordenadas is null;
-- 4699 ESF-D-006: CRUCE, Medellin, Antioquia, encaje 1.00
update clientes set coordenadas = st_setsrid(st_makepoint(-75.621499, 6.246067699999999), 4326) where cliente_id = 4699 and coordenadas is null;
-- 6742 ESF-D-006: CRUCE, Medellin, Antioquia, encaje 1.00
update clientes set coordenadas = st_setsrid(st_makepoint(-75.5658832, 6.2748044), 4326) where cliente_id = 6742 and coordenadas is null;
-- 4315 ESF-D-007: DIRECCION_ZONA, Bogotá, D.C., encaje 1.00
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1892829, 4.6343241), 4326) where cliente_id = 4315 and coordenadas is null;
-- 4334 ESF-D-007: CRUCE, Bogota, encaje 1.00
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1184739, 4.4948595), 4326) where cliente_id = 4334 and coordenadas is null;
-- 4363 ESF-D-007: DIRECCION_ZONA, Bogotá, encaje 0.67
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0775347, 4.6422579), 4326) where cliente_id = 4363 and coordenadas is null;
-- 4378 ESF-D-008: CRUCE, Bogota, encaje 1.00
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1885324, 4.6123053), 4326) where cliente_id = 4378 and coordenadas is null;
-- 4390 ESF-D-008: CRUCE, Bogota, encaje 1.00
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1833195, 4.631876), 4326) where cliente_id = 4390 and coordenadas is null;
-- 4406 ESF-D-008: CRUCE, Bogota, encaje 1.00
update clientes set coordenadas = st_setsrid(st_makepoint(-74.20659359999999, 4.6076047), 4326) where cliente_id = 4406 and coordenadas is null;
-- 4408 ESF-D-008: MISMA_CUADRA, Bogota, encaje 1.00
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1891048, 4.604189499999999), 4326) where cliente_id = 4408 and coordenadas is null;
-- 4414 ESF-D-008: CRUCE, Bogota, encaje 1.00
update clientes set coordenadas = st_setsrid(st_makepoint(-74.16215489999999, 4.604517), 4326) where cliente_id = 4414 and coordenadas is null;
-- 4417 ESF-D-008: CRUCE, Bogota, encaje 1.00
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14323999999999, 4.602687599999999), 4326) where cliente_id = 4417 and coordenadas is null;
-- 4422 ESF-D-008: CRUCE, Bogota, encaje 1.00
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1832313, 4.6376585), 4326) where cliente_id = 4422 and coordenadas is null;
-- 4424 ESF-D-008: DIRECCION_ZONA, Bogotá, D.C., encaje 1.00
update clientes set coordenadas = st_setsrid(st_makepoint(-74.206199, 4.623085), 4326) where cliente_id = 4424 and coordenadas is null;
-- 4435 ESF-D-009: CRUCE, Soacha, Cundinamarca, encaje 1.00
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2426091, 4.576817399999999), 4326) where cliente_id = 4435 and coordenadas is null;
-- 4454 ESF-D-009: CRUCE, Bogota, encaje 1.00
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1654678, 4.6289391), 4326) where cliente_id = 4454 and coordenadas is null;
-- 4455 ESF-D-009: CRUCE, Bogota, encaje 1.00
update clientes set coordenadas = st_setsrid(st_makepoint(-74.16613, 4.6284984), 4326) where cliente_id = 4455 and coordenadas is null;
-- 4457 ESF-D-009: CRUCE, Bogota, encaje 1.00
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1735135, 4.642047799999999), 4326) where cliente_id = 4457 and coordenadas is null;
-- 4474 ESF-D-009: CRUCE, Bogota, encaje 1.00
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1668498, 4.6248739), 4326) where cliente_id = 4474 and coordenadas is null;
-- 4477 ESF-D-009: CRUCE, Soacha, Cundinamarca, encaje 1.00
update clientes set coordenadas = st_setsrid(st_makepoint(-74.18539299999999, 4.5878171), 4326) where cliente_id = 4477 and coordenadas is null;
-- 6648 ESF-D-016: CRUCE, Santa Marta, Magdalena, encaje 1.00
update clientes set coordenadas = st_setsrid(st_makepoint(-74.20174829999999, 11.2515473), 4326) where cliente_id = 6648 and coordenadas is null;
