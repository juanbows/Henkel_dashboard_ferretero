-- Backfill incremental: filas de rutero de ESF-D-007 julio 2026 descartadas
-- por un bug en preparar_seed_centro.py (linea ~190: `if pid is None: continue`
-- sobre la columna 'ID PUNTO VENTA'). El archivo fuente SI trae esas filas --
-- con NIT, direccion, zona, fecha y orden de visita completos -- pero sin ese
-- ID el loader las descartaba en silencio, junto con el cliente completo (nunca
-- llegaban a clientes.csv tampoco, no solo a rutas_puntos).
--
-- Detectado por el usuario: ESF-D-007 4 de julio 2026 mostraba 1 punto
-- programado en la web; el Excel real (Ruteros/Centro/Julio/RUTERO ESF 007
-- JULIO.xlsx, hoja 'Rutro SGI') trae 12 para ese dia.
--
-- Alcance verificado sobre TODOS los ruteros re-subidos (feb-jul 2026, 6 rutas):
-- el bug es exclusivo de ESF-D-007/julio (446 filas totales en el archivo fuente,
-- 306 ya cargadas, 140 descartadas -- 31.4%). El resto de rutas/meses ya vigentes
-- en Supabase esta 100% completo frente a este mismo archivo re-subido, no se
-- toca nada mas.
--
-- 100% de las 140 filas caen en zonas de Cundinamarca perifericas a Bogota
-- (FEB214/215/260/917/918, HOB018/019/301) -- 2 de esas zonas ya existian
-- (FEB917, FEB918), las otras 6 son nuevas para el catalogo de zonas.
--
-- Sin coordenadas: el archivo (formato SGI legacy) no trae LATITUD/LONGITUD
-- propia, y el maestro nacional de coordenadas esta indexado por 'ID PUNTO
-- VENTA' -- exactamente el dato que estas filas no tienen. quedan con
-- coordenadas = NULL (no se inventa un valor). No apareceran como puntos en el
-- mapa hasta que se consiga una coordenada real, pero SI cuentan correctamente
-- en 'programados' del detalle de ruta.
--
-- CORRECCION (2026-08-07): la conclusion de arriba ("no hay forma de
-- geocodificar estos 121 clientes con lo disponible") fue prematura -- nunca
-- se probo cruzar el maestro por NOMBRE en vez de por ID. Ver
-- 20260807_coordenadas_007_julio_por_nombre.sql: 121/121 resolvieron sin
-- ambiguedad. Estos clientes SI tienen coordenada real hoy.
--
-- PII fuera de git (Ley 1581, ver .gitignore): los 121 clientes nuevos se
-- insertaron con nombre/direccion/NIT reales tomados directo del Excel fuente;
-- ese INSERT INTO clientes NO se comitea (mismo criterio que supabase/seed/*.csv).
-- Quedaron con cliente_id 2018-2138 (rango contiguo, verificado). Este archivo
-- solo referencia esos IDs ya resueltos, sin PII.
--
-- Verificado antes de cargar: ninguna de esas 121 NIT ya existia en clientes
-- (0 matches). Verificado despues: deltas exactos +6 zonas, +121 clientes,
-- +140 rutas_puntos (306 -> 446 para ESF-D-007/julio 2026), cero otras
-- rutas/meses tocados.

begin;

insert into zonas (codigo_zona, nombre, regional_id, ciudad) values
  ('FEB214', 'Cundinamarca - Ubate, Zipaquira, Chia', 1, ''),
  ('FEB215', 'Cundinamarca - Mosquera, Madrid, Funza', 1, ''),
  ('FEB260', 'Cundinamarca - Faca, Anolaima, Rosal', 1, ''),
  ('HOB018', 'CUNDINAMARCA', 1, ''),
  ('HOB019', 'CUNDINAMARCA', 1, ''),
  ('HOB301', 'CUNDINAMARCA', 1, '');

-- INSERT INTO clientes (121 filas, cliente_id 2018-2138) ejecutado por fuera de
-- este archivo -- ver nota de PII arriba. rutas_puntos abajo ya referencia esos
-- cliente_id resueltos.

insert into rutas_puntos (ruta_id, cliente_id, fecha_ejecucion, orden_visita, sell_out_referencia, origen, duplicado_sospechoso) values
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2093, '2026-07-04', 2, 110135.2, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2071, '2026-07-04', 3, 70396.52, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2124, '2026-07-04', 4, 220685.84, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2110, '2026-07-04', 5, 70396.52, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2112, '2026-07-04', 6, 195312.07, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2123, '2026-07-04', 7, 272142.29, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2104, '2026-07-04', 8, 39356.11, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2106, '2026-07-04', 9, 514954.55, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2039, '2026-07-04', 10, 71285.47, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2122, '2026-07-04', 11, 228422.96, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2137, '2026-07-04', 12, 223702.48, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2029, '2026-07-06', 1, 110883.56, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2053, '2026-07-06', 2, 340628.66, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2128, '2026-07-06', 3, 156219.47, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2068, '2026-07-06', 4, 338310.63, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2066, '2026-07-06', 5, 144791.47, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2065, '2026-07-06', 6, 28159.73, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2130, '2026-07-06', 7, 3008567.730000001, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2047, '2026-07-06', 8, 318772.3, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2044, '2026-07-06', 9, 817594.8500000001, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2025, '2026-07-06', 10, 285141.9, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2067, '2026-07-06', 11, 1158493.04, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2069, '2026-07-06', 12, 183035.45, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2045, '2026-07-06', 13, 73209.68, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2035, '2026-07-06', 14, 140793.03, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2060, '2026-07-06', 15, 310269.04, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2086, '2026-07-06', 16, 29571.94, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2101, '2026-07-06', 17, 231932.85, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2054, '2026-07-06', 18, 407082.8199999999, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2091, '2026-07-06', 19, 275869.72, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2029, '2026-07-06', 20, 110883.56, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2053, '2026-07-06', 21, 340628.66, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2128, '2026-07-06', 22, 156219.47, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2068, '2026-07-06', 23, 338310.63, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2051, '2026-07-07', 1, 73209.68, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2030, '2026-07-07', 2, 701641.49, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2021, '2026-07-07', 3, 72371.04, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2097, '2026-07-07', 4, 661306.3999999999, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2087, '2026-07-07', 5, 59143.88, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2022, '2026-07-07', 6, 664265.8500000001, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2131, '2026-07-07', 7, 510762.96, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2126, '2026-07-07', 8, 1080418.48, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2074, '2026-07-07', 9, 144708.96, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2052, '2026-07-07', 10, 137966.74, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2026, '2026-07-07', 11, 183344.89, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2055, '2026-07-07', 12, 191497.43, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2127, '2026-07-07', 13, 165818.91, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2023, '2026-07-14', 1, 234761.03, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2094, '2026-07-14', 2, 549890.27, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2050, '2026-07-14', 3, 68261.33, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2049, '2026-07-14', 4, 36604.84, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2056, '2026-07-14', 5, 70396.52, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2111, '2026-07-14', 6, 70396.52, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2085, '2026-07-14', 8, 309824.5699999999, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2138, '2026-07-14', 9, 213856.42, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2108, '2026-07-14', 10, 188492.98, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2082, '2026-07-14', 11, 70396.52, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2018, '2026-07-14', 12, 45758.86, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2075, '2026-07-14', 13, 196114.85, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2072, '2026-07-14', 14, 121301.59, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2059, '2026-07-14', 15, 436478.65, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2076, '2026-07-14', 16, 250810.09, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2023, '2026-07-14', 17, 234761.03, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2094, '2026-07-14', 18, 549890.27, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2050, '2026-07-14', 19, 68261.33, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2049, '2026-07-14', 20, 36604.84, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2056, '2026-07-14', 21, 70396.52, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2111, '2026-07-14', 22, 70396.52, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2132, '2026-07-15', 1, 105594.78, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2088, '2026-07-15', 3, 35901.55, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2114, '2026-07-15', 4, 605133.22, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2133, '2026-07-15', 5, 45764.49, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2041, '2026-07-15', 6, 35494.58, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2090, '2026-07-15', 7, 88946.5, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2078, '2026-07-15', 8, 178680.68, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2038, '2026-07-15', 9, 266985.76, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2083, '2026-07-15', 10, 90656.9, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2092, '2026-07-15', 11, 93177.0, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2119, '2026-07-17', 1, 191497.43, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2135, '2026-07-17', 2, 134630.33, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2070, '2026-07-17', 3, 264793.38, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2062, '2026-07-17', 4, 73209.68, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2103, '2026-07-17', 5, 759097.46, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2102, '2026-07-17', 6, 1094971.89, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2073, '2026-07-17', 7, 366506.95, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2116, '2026-07-17', 8, 73209.68, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2042, '2026-07-17', 9, 106928.21, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2117, '2026-07-17', 10, 75026.05000000002, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2100, '2026-07-17', 11, 434126.85, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2043, '2026-07-17', 12, 1354333.99, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2034, '2026-07-17', 13, 124837.67, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2095, '2026-07-17', 14, 166072.09, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2064, '2026-07-17', 15, 130058.02, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2027, '2026-07-17', 16, 106928.2, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2115, '2026-07-17', 17, 684661.26, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2119, '2026-07-17', 18, 191497.43, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2135, '2026-07-17', 19, 134630.33, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2070, '2026-07-17', 20, 264793.38, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2062, '2026-07-17', 21, 73209.68, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2103, '2026-07-17', 22, 759097.46, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2102, '2026-07-17', 23, 1094971.89, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2048, '2026-07-21', 1, 161914.23, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2031, '2026-07-21', 2, 498109.37, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2080, '2026-07-21', 3, 102739.42, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2079, '2026-07-21', 4, 307128.53, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2105, '2026-07-21', 5, 112638.93, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2063, '2026-07-21', 6, 144497.99, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2096, '2026-07-21', 7, 35642.74, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2028, '2026-07-21', 8, 191497.43, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2098, '2026-07-21', 9, 144708.95, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2037, '2026-07-21', 10, 17599.09000000001, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2136, '2026-07-21', 11, 272800.36, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2032, '2026-07-21', 12, 1730682.3, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2046, '2026-07-21', 13, 1939335.32, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2020, '2026-07-21', 14, 26541.23, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2036, '2026-07-21', 15, 880455.32, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2057, '2026-07-21', 16, 547255.27, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2077, '2026-07-21', 17, 142051.48, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2033, '2026-07-21', 18, 70396.52, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2118, '2026-07-21', 19, 131954.09, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2084, '2026-07-21', 20, 687811.07, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2051, '2026-07-21', 21, 73209.68, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2030, '2026-07-21', 22, 701641.49, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2021, '2026-07-21', 23, 72371.04, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2081, '2026-07-23', 1, 148649.09, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2061, '2026-07-23', 2, 350891.21, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2120, '2026-07-23', 4, 70396.52, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2099, '2026-07-23', 5, 118287.75, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2107, '2026-07-23', 7, 146419.35, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2019, '2026-07-23', 8, 112638.93, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2129, '2026-07-23', 10, 542989.92, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2089, '2026-07-23', 11, 146419.36, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2113, '2026-07-23', 14, 316435.4999999999, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2040, '2026-07-23', 15, 143606.2, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2109, '2026-07-23', 19, 146419.35, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2058, '2026-07-23', 20, 191497.43, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2121, '2026-07-23', 22, 74324.54, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2134, '2026-07-23', 23, 70396.52, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2125, '2026-07-23', 24, 7788828.74, 'SGI', false),
  ((select ruta_id from rutas where codigo_ruta = 'ESF-D-007'), 2024, '2026-07-23', 26, 220117.62, 'SGI', false);

commit;