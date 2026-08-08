-- Rectifica una conclusion incorrecta de 20260807_rutero_007_julio_faltantes_id_nulo.sql:
-- ese archivo decia "no hay forma de geocodificar estos 121 clientes con lo
-- disponible" porque el maestro de coordenadas (coordenadas/PDV ADHESIVOS.xlsx)
-- se indexa por 'ID PUNTO DE VENTA', y estas 121 filas no traen ese ID en el
-- Excel fuente. Nunca se probo cruzar por NOMBRE en su lugar.
--
-- Detectado por el usuario: "salen todos los puntos, pero algunos no se
-- muestran en el mapa". Se verifico en Supabase que los 121 clientes sin
-- coordenada son exactamente esos 121 (mismo cliente_id 2018-2138, todos
-- ESF-D-007/julio, origen=SGI) -- ningun hueco nuevo.
--
-- Cruce por PUNTO VENTA (razon_social) normalizado (mayusculas, sin
-- puntuacion, espacios colapsados) contra el maestro: 121/121 resuelven a
-- exactamente 1 fila cada uno (0 ambiguos, 0 sin match). Verificado antes de
-- aplicar:
--   - Direccion del maestro vs. la ya cargada: coincide en formato para
--     todas las muestras revisadas (ej. "KR 27 # 2 B - 20 BR COMBOY" vs.
--     "CR 27 2 B 20 BR COMBOY" -- misma direccion, solo abreviatura distinta).
--   - Ciudad/departamento del maestro: 100% Cundinamarca (Fusagasuga,
--     Girardot, Mosquera, Funza, Silvania, Chia, Facatativa, Madrid, La
--     Calera, etc.) -- consistente con el hallazgo ya documentado de que
--     estas 140 filas caen en zonas perifericas a Bogota.
--   - Coordenadas dentro del bounding box real (-4.5..13.5 lat, -82..-66 lon)
--     tras la misma correccion de escala que usa preparar_seed_centro.py.
--
-- Verificado antes/despues: 121 clientes con coordenadas=null -> 0. Ningun
-- otro cliente tocado (rango cliente_id 2018-2138 exacto).
--
-- PII fuera de git: el cruce por nombre se hizo localmente contra el Excel
-- (no comiteado); este archivo solo referencia cliente_id + coordenada.

begin;

update clientes set coordenadas = st_setsrid(st_makepoint(-74.3764939, 4.3446711), 4326) where cliente_id = 2018;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.808149, 4.299622), 4326) where cliente_id = 2019;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2228639, 4.712487), 4326) where cliente_id = 2020;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2282613, 4.7160413), 4326) where cliente_id = 2021;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2117608, 4.7176615), 4326) where cliente_id = 2022;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3866989, 4.403902), 4326) where cliente_id = 2023;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0611443, 4.8601434), 4326) where cliente_id = 2024;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3522465, 4.8139187), 4326) where cliente_id = 2025;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2692665, 4.7334367), 4326) where cliente_id = 2026;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0030811, 4.664057), 4326) where cliente_id = 2027;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2757382, 4.7365562), 4326) where cliente_id = 2028;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2624115, 4.7335375), 4326) where cliente_id = 2029;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0322302, 4.736411), 4326) where cliente_id = 2030;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2269674, 4.7142318), 4326) where cliente_id = 2031;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2245012, 4.7105306), 4326) where cliente_id = 2032;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2226765, 4.7158922), 4326) where cliente_id = 2033;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2155047, 4.5806757), 4326) where cliente_id = 2034;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2600506, 4.8509556), 4326) where cliente_id = 2035;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2168815, 4.7085712), 4326) where cliente_id = 2036;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2801441, 4.7309688), 4326) where cliente_id = 2037;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.051594, 4.8741229), 4326) where cliente_id = 2038;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0128117, 4.918769), 4326) where cliente_id = 2039;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.8037818, 4.3001209), 4326) where cliente_id = 2040;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.045954, 4.8529395), 4326) where cliente_id = 2041;
update clientes set coordenadas = st_setsrid(st_makepoint(-73.9860116, 5.0248412), 4326) where cliente_id = 2042;
update clientes set coordenadas = st_setsrid(st_makepoint(-73.9691868, 4.719346), 4326) where cliente_id = 2043;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3535937, 4.8122794), 4326) where cliente_id = 2044;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.356115, 4.8095106), 4326) where cliente_id = 2045;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2208703, 4.7124701), 4326) where cliente_id = 2046;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3509509, 4.8135216), 4326) where cliente_id = 2047;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2185106, 4.7068545), 4326) where cliente_id = 2048;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3628553, 4.323272), 4326) where cliente_id = 2049;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3906302, 4.3287809), 4326) where cliente_id = 2050;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0317058, 4.7400196), 4326) where cliente_id = 2051;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2035559, 4.7166141), 4326) where cliente_id = 2052;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2624115, 4.7335375), 4326) where cliente_id = 2053;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2622792, 4.8532445), 4326) where cliente_id = 2054;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2701426, 4.7353911), 4326) where cliente_id = 2055;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3668153, 4.3424053), 4326) where cliente_id = 2056;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.206971, 4.709633), 4326) where cliente_id = 2057;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.262644, 4.7332823), 4326) where cliente_id = 2058;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3638006, 4.339955), 4326) where cliente_id = 2059;
update clientes set coordenadas = st_setsrid(st_makepoint(-75.5658153, 6.2476376), 4326) where cliente_id = 2060;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1454726, 4.8728394), 4326) where cliente_id = 2061;
update clientes set coordenadas = st_setsrid(st_makepoint(-73.9691363, 4.7171483), 4326) where cliente_id = 2062;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2667073, 4.7269346), 4326) where cliente_id = 2063;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0036057, 5.0264663), 4326) where cliente_id = 2064;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3546592, 4.8281177), 4326) where cliente_id = 2065;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2620842, 4.8532244), 4326) where cliente_id = 2066;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.353016, 4.8152799), 4326) where cliente_id = 2067;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2689153, 4.8517548), 4326) where cliente_id = 2068;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2615728, 4.8543431), 4326) where cliente_id = 2069;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0584937, 4.8635378), 4326) where cliente_id = 2070;
update clientes set coordenadas = st_setsrid(st_makepoint(-73.9454921, 4.4045511), 4326) where cliente_id = 2071;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.363901, 4.3401825), 4326) where cliente_id = 2072;
update clientes set coordenadas = st_setsrid(st_makepoint(-73.986284, 5.0244989), 4326) where cliente_id = 2073;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2015073, 4.7099761), 4326) where cliente_id = 2074;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3982149, 4.331171), 4326) where cliente_id = 2075;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.36828302, 4.34198335), 4326) where cliente_id = 2076;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2258163, 4.7129741), 4326) where cliente_id = 2077;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.018307, 4.93606), 4326) where cliente_id = 2078;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2254826, 4.7190608), 4326) where cliente_id = 2079;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2245613, 4.7161493), 4326) where cliente_id = 2080;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0991167, 4.9132075), 4326) where cliente_id = 2081;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.376517, 4.3463927), 4326) where cliente_id = 2082;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0417628, 4.8558149), 4326) where cliente_id = 2083;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.223102, 4.715731), 4326) where cliente_id = 2084;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3695784, 4.3482726), 4326) where cliente_id = 2085;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3567462, 4.811401), 4326) where cliente_id = 2086;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2138974, 4.7189705), 4326) where cliente_id = 2087;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.056951, 4.869167), 4326) where cliente_id = 2088;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0962724, 4.9175646), 4326) where cliente_id = 2089;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.020187, 4.932843), 4326) where cliente_id = 2090;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.261741, 4.8525221), 4326) where cliente_id = 2091;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0737394, 4.9767214), 4326) where cliente_id = 2092;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0527597, 4.8588772), 4326) where cliente_id = 2093;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.364116, 4.339836), 4326) where cliente_id = 2094;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0060468, 5.0251455), 4326) where cliente_id = 2095;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2637921, 4.7285926), 4326) where cliente_id = 2096;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.215277, 4.715847), 4326) where cliente_id = 2097;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2781565, 4.7340549), 4326) where cliente_id = 2098;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.206971, 4.709633), 4326) where cliente_id = 2099;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0607612, 4.865211), 4326) where cliente_id = 2100;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3521773, 4.81406), 4326) where cliente_id = 2101;
update clientes set coordenadas = st_setsrid(st_makepoint(-73.997628, 5.0250488), 4326) where cliente_id = 2102;
update clientes set coordenadas = st_setsrid(st_makepoint(-73.9990275, 5.0183758), 4326) where cliente_id = 2103;
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8944946, 4.486061), 4326) where cliente_id = 2104;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.225454, 4.719292), 4326) where cliente_id = 2105;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.143914, 4.8720831), 4326) where cliente_id = 2106;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0525797, 4.8584954), 4326) where cliente_id = 2107;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3604604, 4.8152185), 4326) where cliente_id = 2108;
update clientes set coordenadas = st_setsrid(st_makepoint(-73.9688057, 4.7212635), 4326) where cliente_id = 2109;
update clientes set coordenadas = st_setsrid(st_makepoint(-73.7948516, 4.5009627), 4326) where cliente_id = 2110;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3645079, 4.3420028), 4326) where cliente_id = 2111;
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8940582, 4.4845082), 4326) where cliente_id = 2112;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.347022, 4.810658), 4326) where cliente_id = 2113;
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8943779, 4.4844961), 4326) where cliente_id = 2114;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0507318, 4.7276231), 4326) where cliente_id = 2115;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0422159, 4.8756291), 4326) where cliente_id = 2116;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.20083749, 4.57841722), 4326) where cliente_id = 2117;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.207693, 4.714484), 4326) where cliente_id = 2118;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0319034, 4.8414778), 4326) where cliente_id = 2119;
update clientes set coordenadas = st_setsrid(st_makepoint(-73.9135926, 4.9646596), 4326) where cliente_id = 2120;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0458923, 4.8637639), 4326) where cliente_id = 2121;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.022557, 4.9187217), 4326) where cliente_id = 2122;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1816276, 4.6908519), 4326) where cliente_id = 2123;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0222505, 4.9392872), 4326) where cliente_id = 2124;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.8011448, 4.3088827), 4326) where cliente_id = 2125;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2524702, 4.7359222), 4326) where cliente_id = 2126;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2636886, 4.7332429), 4326) where cliente_id = 2127;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.268694, 4.8518008), 4326) where cliente_id = 2128;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.145529, 4.873267), 4326) where cliente_id = 2129;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3509509, 4.8135216), 4326) where cliente_id = 2130;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2214655, 4.7149992), 4326) where cliente_id = 2131;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.030294, 4.8475739), 4326) where cliente_id = 2132;
update clientes set coordenadas = st_setsrid(st_makepoint(-73.9233524, 4.5295528), 4326) where cliente_id = 2133;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.8036949, 4.3005173), 4326) where cliente_id = 2134;
update clientes set coordenadas = st_setsrid(st_makepoint(-73.91256, 4.96529), 4326) where cliente_id = 2135;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2791869, 4.733348), 4326) where cliente_id = 2136;
update clientes set coordenadas = st_setsrid(st_makepoint(-73.946686, 4.4056369), 4326) where cliente_id = 2137;
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3827832, 4.4007188), 4326) where cliente_id = 2138;

commit;
