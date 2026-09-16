-- Coordenadas de la Geocoding API de Google para clientes activos sin
-- ninguna coordenada (63 pendientes: 34 historicos + 29 clientes nuevos
-- creados por la carga de ventas de agosto 2026, ver
-- 20260916_ventas_agosto_2026_corbeta_centro.sql).
--
-- Misma logica y filtros de calidad que geocodificar_clientes.py:
-- ROOFTOP/RANGE_INTERPOLATED/GEOMETRIC_CENTER, caja Bogota-Cundinamarca-
-- Boyaca, rechazo de centroide de ciudad/via cuando la direccion trae
-- numero de puerta.
--
-- Sin nombres ni direcciones de clientes (Ley 1581) -- trazabilidad por
-- cliente_id, igual que el resto del ETL.
--
-- Idempotente ('and coordenadas is null').
-- 39 clientes resueltos, 24 sin resolver.

-- 2897: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.081651, 4.6714541), 4326) where cliente_id = 2897 and coordenadas is null;
-- 2898: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1370139, 4.5586329), 4326) where cliente_id = 2898 and coordenadas is null;
-- 2899: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.099806, 4.672048000000001), 4326) where cliente_id = 2899 and coordenadas is null;
-- 2900: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8152918, 5.3091092), 4326) where cliente_id = 2900 and coordenadas is null;
-- 2902: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1442287, 4.6118788), 4326) where cliente_id = 2902 and coordenadas is null;
-- 2905: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1895249, 4.630549999999999), 4326) where cliente_id = 2905 and coordenadas is null;
-- 2908: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.196816, 4.628248999999999), 4326) where cliente_id = 2908 and coordenadas is null;
-- 2914: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1128276, 4.7501998), 4326) where cliente_id = 2914 and coordenadas is null;
-- 2917: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.047375, 4.750323), 4326) where cliente_id = 2917 and coordenadas is null;
-- 2903: RANGE_INTERPOLATED
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12459659999999, 4.703104), 4326) where cliente_id = 2903 and coordenadas is null;
-- 2906: RANGE_INTERPOLATED
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13864769999999, 4.5525038), 4326) where cliente_id = 2906 and coordenadas is null;
-- 2909: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0889119, 4.540046999999999), 4326) where cliente_id = 2909 and coordenadas is null;
-- 2904: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1987844, 4.6027624), 4326) where cliente_id = 2904 and coordenadas is null;
-- 2907: RANGE_INTERPOLATED
update clientes set coordenadas = st_setsrid(st_makepoint(-74.35348739999999, 4.8100832), 4326) where cliente_id = 2907 and coordenadas is null;
-- 2910: RANGE_INTERPOLATED
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14733249999999, 4.567273), 4326) where cliente_id = 2910 and coordenadas is null;
-- 2913: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09855069999999, 4.7292003), 4326) where cliente_id = 2913 and coordenadas is null;
-- 2916: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0644997, 4.646158), 4326) where cliente_id = 2916 and coordenadas is null;
-- 2919: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.095557, 4.5975766), 4326) where cliente_id = 2919 and coordenadas is null;
-- 2922: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1336382, 4.5962602), 4326) where cliente_id = 2922 and coordenadas is null;
-- 2925: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11569, 4.710931), 4326) where cliente_id = 2925 and coordenadas is null;
-- 2912: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1314239, 4.6023735), 4326) where cliente_id = 2912 and coordenadas is null;
-- 2915: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.16445259999999, 4.6142376), 4326) where cliente_id = 2915 and coordenadas is null;
-- 2924: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1322488, 4.7009102), 4326) where cliente_id = 2924 and coordenadas is null;
-- 2920: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.083665, 4.676429), 4326) where cliente_id = 2920 and coordenadas is null;
-- 2923: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1542054, 4.5787894), 4326) where cliente_id = 2923 and coordenadas is null;
-- 1444: GEOMETRIC_CENTER
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0575973, 4.6532307), 4326) where cliente_id = 1444 and coordenadas is null;
-- 1525: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-73.0318604, 5.8350916), 4326) where cliente_id = 1525 and coordenadas is null;
-- 1527: RANGE_INTERPOLATED
update clientes set coordenadas = st_setsrid(st_makepoint(-73.1200855, 5.7831977), 4326) where cliente_id = 1527 and coordenadas is null;
-- 1536: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-73.0369362, 5.8214079), 4326) where cliente_id = 1536 and coordenadas is null;
-- 1898: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-73.34819159999999, 5.561051), 4326) where cliente_id = 1898 and coordenadas is null;
-- 1900: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-73.35174959999999, 5.5525914), 4326) where cliente_id = 1900 and coordenadas is null;
-- 1919: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-73.36132239999999, 5.537398), 4326) where cliente_id = 1919 and coordenadas is null;
-- 1930: RANGE_INTERPOLATED
update clientes set coordenadas = st_setsrid(st_makepoint(-73.1204357, 5.7829847), 4326) where cliente_id = 1930 and coordenadas is null;
-- 1941: RANGE_INTERPOLATED
update clientes set coordenadas = st_setsrid(st_makepoint(-73.1204217, 5.7829932), 4326) where cliente_id = 1941 and coordenadas is null;
-- 2002: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0655953, 4.6433868), 4326) where cliente_id = 2002 and coordenadas is null;
-- 1517: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-73.0318604, 5.8350916), 4326) where cliente_id = 1517 and coordenadas is null;
-- 2060: GEOMETRIC_CENTER
update clientes set coordenadas = st_setsrid(st_makepoint(-74.337348, 4.7904508), 4326) where cliente_id = 2060 and coordenadas is null;
-- 2768: GEOMETRIC_CENTER
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0119141, 4.8605181), 4326) where cliente_id = 2768 and coordenadas is null;
-- 2834: GEOMETRIC_CENTER
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3412766, 4.7948608), 4326) where cliente_id = 2834 and coordenadas is null;
