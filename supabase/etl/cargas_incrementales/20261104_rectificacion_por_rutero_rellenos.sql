-- 2026-11-04 · Coordenadas para tiendas sin coordenada, validadas contra su rutero.
-- Idempotente: 'and coordenadas is null'. ESTADO: ejecutado el 2026-11-04 (9 filas).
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

-- 4760: ROOFTOP, El Santuario (ANT-ORIENTE), encaja 100% de 2 dias
update clientes set coordenadas = st_setsrid(st_makepoint(-75.267532, 6.134996), 4326) where cliente_id = 4760 and coordenadas is null;
-- 4765: ROOFTOP, El Santuario (ANT-ORIENTE), encaja 100% de 2 dias
update clientes set coordenadas = st_setsrid(st_makepoint(-75.2660094, 6.14004), 4326) where cliente_id = 4765 and coordenadas is null;
-- 4768: ROOFTOP, Guarne (ANT-ORIENTE), encaja 100% de 1 dias
update clientes set coordenadas = st_setsrid(st_makepoint(-75.4408682, 6.280509899999999), 4326) where cliente_id = 4768 and coordenadas is null;
-- 4812: ROOFTOP, Marinilla (ANT-ORIENTE), encaja 100% de 1 dias
update clientes set coordenadas = st_setsrid(st_makepoint(-75.3333092, 6.1731229), 4326) where cliente_id = 4812 and coordenadas is null;
-- 4816: ROOFTOP, Marinilla (ANT-ORIENTE), encaja 100% de 1 dias
update clientes set coordenadas = st_setsrid(st_makepoint(-75.337182, 6.169306000000001), 4326) where cliente_id = 4816 and coordenadas is null;
-- 3011: ROOFTOP, Medellín (ESF-D-005), encaja 50% de 2 dias
update clientes set coordenadas = st_setsrid(st_makepoint(-75.5909307, 6.2372941), 4326) where cliente_id = 3011 and coordenadas is null;
-- 3270: ROOFTOP, Girardota (ESF-D-006), encaja 100% de 6 dias
update clientes set coordenadas = st_setsrid(st_makepoint(-75.4475215, 6.3788109), 4326) where cliente_id = 3270 and coordenadas is null;
-- 4618: ROOFTOP, Medellin (ESF-D-006), encaja 100% de 1 dias
update clientes set coordenadas = st_setsrid(st_makepoint(-75.64841179999999, 6.293396299999999), 4326) where cliente_id = 4618 and coordenadas is null;
-- 4626: ROOFTOP, Medellín (ESF-D-006), encaja 100% de 2 dias
update clientes set coordenadas = st_setsrid(st_makepoint(-75.57340099999999, 6.309483999999999), 4326) where cliente_id = 4626 and coordenadas is null;
