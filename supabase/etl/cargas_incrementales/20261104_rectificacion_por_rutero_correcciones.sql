-- 2026-11-04 · Corrige coordenadas SEPARADAS de su rutero por la de Google que si encaja.
-- ESTADO: EJECUTADO el 2026-11-04 (11 de 13). Revisadas una por una ese dia con
-- geocodificacion inversa de Google (que direccion corresponde al punto viejo y al nuevo)
-- y dia por dia contra sus vecinas de visita. En 7 el punto viejo era otra direccion (p. ej.
-- 'Cl. 32 Sur #27-94, Soacha' para 'CL 32 SUR 93 82'); 3331 estaba en Riohacha, donde
-- ninguna ruta visita ninguna otra tienda, y sus visitas caen en dias de Santa Marta.
-- NO se aplican 3087 y 3171 (comentadas abajo): sus dias se contradicen entre si (3171:
-- 7 dias la ponen en Bello y los 2 de octubre en el centro de Medellin, que es lo que dicen
-- su zona y su barrio). Quedan para verificar en campo.
-- Google Places no esta habilitado en la llave (REQUEST_DENIED), asi que no se pudo
-- confirmar por nombre del negocio.
-- Cada update solo aplica si la coordenada sigue siendo la de antes (st_dwithin
-- 1e-5 grados, ~1 m); la de antes queda en el comentario para poder revertir.
--
-- Criterio (supabase/etl/rectificar_por_rutero.py): una tienda ENCAJA en su rutero
-- si queda a 2.5 km o menos de alguna de las 2 tiendas anteriores o siguientes
-- con coordenada en el orden de visita, en al menos la mitad de sus dias (con 4+
-- tiendas geocodificadas ese dia). Esta SEPARADA si queda a mas de 5 km de esas
-- vecinas y de la mediana del dia en la mitad o mas de sus dias. El resultado de
-- Google pasa ademas los filtros de direccion de geocodificar_pendientes_regionales.py.
-- Municipios probados: los de su zona/barrio/direccion y el de sus vecinas de visita.
--
-- 211 tiendas sin coordenada con dias evaluables en el rutero y 126 con
-- coordenada SEPARADA de su rutero (3 sin dias evaluables, no entran).
-- Rellenos: 9. Correcciones: 13. A revisar a mano: 315.
-- Motivos de las que quedan a mano:
--   PENDIENTE  SIN_DIRECCION_UTIL           57
--   PENDIENTE  OTRO_NUMERO                  42
--   PENDIENTE  CENTROIDE_DE_MUNICIPIO       29
--   PENDIENTE  OTRO_MUNICIPIO               18
--   PENDIENTE  GOOGLE_NO_ENCAJA_EN_RUTERO   16
--   PENDIENTE  CENTRO_DE_VIA                16
--   PENDIENTE  SUR_EN_EL_NORTE              7
--   PENDIENTE  OTRA_VIA                     6
--   PENDIENTE  SUR_NO_PEDIDO                3
--   PENDIENTE  VEREDA_COMO_NEGOCIO          3
--   PENDIENTE  OTRO_CRUCE                   2
--   PENDIENTE  APILADO                      2
--   PENDIENTE  OTRA_LETRA                   1
--   SEPARADA   GOOGLE_NO_ENCAJA_EN_RUTERO   40
--   SEPARADA   OTRO_NUMERO                  26
--   SEPARADA   OTRA_VIA                     12
--   SEPARADA   SUR_NO_PEDIDO                9
--   SEPARADA   GOOGLE_DA_EL_MISMO_PUNTO     5
--   SEPARADA   SIN_DIRECCION_UTIL           5
--   SEPARADA   SUR_EN_EL_NORTE              4
--   SEPARADA   CENTRO_DE_VIA                4
--   SEPARADA   OTRO_CRUCE                   2
--   SEPARADA   OTRO_MUNICIPIO               2
--   SEPARADA   CENTROIDE_DE_MUNICIPIO       1
--   SEPARADA   VEREDA_COMO_NEGOCIO          1
--   SEPARADA   NO_MEJORA_EL_ENCAJE          1
--   SEPARADA   OTRA_LETRA                   1
--
-- Sin nombres ni direcciones de clientes (Ley 1581): trazabilidad por cliente_id.

-- 3008: antes (6.174566, -75.613305) encajaba 0%; ahora ROOFTOP, Medellín (ESF-D-005), encaja 100% de 2 dias; se mueve 9.4 km
update clientes set coordenadas = st_setsrid(st_makepoint(-75.572996, 6.2493184), 4326) where cliente_id = 3008 and st_dwithin(coordenadas, st_setsrid(st_makepoint(-75.613305, 6.174566), 4326), 0.00001);
-- 3087: antes (6.254697, -75.567393) encajaba 33%; ahora ROOFTOP, Itagüí (ESF-D-005), encaja 67% de 3 dias; se mueve 9.9 km
-- NO APLICADA (dias contradictorios): update clientes set coordenadas = st_setsrid(st_makepoint(-75.6064653, 6.1744609), 4326) where cliente_id = 3087 and st_dwithin(coordenadas, st_setsrid(st_makepoint(-75.567393, 6.254697), 4326), 0.00001);
-- 3171: antes (6.249188, -75.566483) encajaba 22%; ahora ROOFTOP, Bello (ESF-D-006), encaja 78% de 9 dias; se mueve 9.6 km
-- NO APLICADA (dias contradictorios): update clientes set coordenadas = st_setsrid(st_makepoint(-75.5570958, 6.335352899999999), 4326) where cliente_id = 3171 and st_dwithin(coordenadas, st_setsrid(st_makepoint(-75.566483, 6.249188), 4326), 0.00001);
-- 2091: antes (4.852522, -74.261741) encajaba 0%; ahora RANGE_INTERPOLATED, Facatativa (ESF-D-007), encaja 100% de 1 dias; se mueve 10.9 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.35282289999999, 4.8163971), 4326) where cliente_id = 2091 and st_dwithin(coordenadas, st_setsrid(st_makepoint(-74.261741, 4.852522), 4326), 0.00001);
-- 2093: antes (4.807849, -74.099194) encajaba 0%; ahora ROOFTOP, Chia (ESF-D-007), encaja 100% de 1 dias; se mueve 7.7 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05275970000001, 4.858877199999999), 4326) where cliente_id = 2093 and st_dwithin(coordenadas, st_setsrid(st_makepoint(-74.099194, 4.807849), 4326), 0.00001);
-- 2130: antes (4.76111, -74.466148) encajaba 0%; ahora RANGE_INTERPOLATED, Facatativa (ESF-D-007), encaja 100% de 1 dias; se mueve 13.6 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3533856, 4.8102098), 4326) where cliente_id = 2130 and st_dwithin(coordenadas, st_setsrid(st_makepoint(-74.466148, 4.76111), 4326), 0.00001);
-- 652: antes (4.56082, -74.239595) encajaba 0%; ahora ROOFTOP, Bogota (ESF-D-009), encaja 100% de 13 dias; se mueve 12.5 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1677021, 4.647101399999999), 4326) where cliente_id = 652 and st_dwithin(coordenadas, st_setsrid(st_makepoint(-74.239595, 4.56082), 4326), 0.00001);
-- 663: antes (4.509768, -74.114057) encajaba 0%; ahora ROOFTOP, Bogota (ESF-D-009), encaja 100% de 14 dias; se mueve 16.2 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.17193979999999, 4.6431756), 4326) where cliente_id = 663 and st_dwithin(coordenadas, st_setsrid(st_makepoint(-74.114057, 4.509768), 4326), 0.00001);
-- 690: antes (4.72172, -74.025965) encajaba 0%; ahora ROOFTOP, Sibate (ESF-D-009), encaja 50% de 10 dias; se mueve 36.1 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.258201, 4.493952), 4326) where cliente_id = 690 and st_dwithin(coordenadas, st_setsrid(st_makepoint(-74.025965, 4.72172), 4326), 0.00001);
-- 6472: antes (7.162615, -73.140692) encajaba 0%; ahora ROOFTOP, Piedecuesta (ESF-D-015), encaja 50% de 4 dias; se mueve 22.2 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.0513182, 6.983911699999999), 4326) where cliente_id = 6472 and st_dwithin(coordenadas, st_setsrid(st_makepoint(-73.140692, 7.162615), 4326), 0.00001);
-- 6474: antes (7.10707, -73.137796) encajaba 0%; ahora ROOFTOP, Girón (ESF-D-015), encaja 100% de 9 dias; se mueve 4.9 km
update clientes set coordenadas = st_setsrid(st_makepoint(-73.16664399999999, 7.074084999999999), 4326) where cliente_id = 6474 and st_dwithin(coordenadas, st_setsrid(st_makepoint(-73.137796, 7.10707), 4326), 0.00001);
-- 3331: antes (11.550924, -72.907741) encajaba 0%; ahora RANGE_INTERPOLATED, Santa Marta (ESF-D-016), encaja 75% de 4 dias; se mueve 145.5 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.20791969999999, 11.2527966), 4326) where cliente_id = 3331 and st_dwithin(coordenadas, st_setsrid(st_makepoint(-72.907741, 11.550924), 4326), 0.00001);
-- 3353: antes (10.906319, -74.797828) encajaba 0%; ahora RANGE_INTERPOLATED, Sabanagrande (ESF-D-016), encaja 100% de 12 dias; se mueve 13.4 km
update clientes set coordenadas = st_setsrid(st_makepoint(-74.7547972, 10.7932615), 4326) where cliente_id = 3353 and st_dwithin(coordenadas, st_setsrid(st_makepoint(-74.797828, 10.906319), 4326), 0.00001);
