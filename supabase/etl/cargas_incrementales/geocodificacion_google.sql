-- Coordenadas de la Geocoding API de Google para los clientes que no
-- tenian ninguna (generado por supabase/etl/geocodificar_clientes.py).
--
-- Solo entran resultados ROOFTOP / RANGE_INTERPOLATED / GEOMETRIC_CENTER
-- y dentro de la caja Bogota-Cundinamarca-Boyaca: un APPROXIMATE suele ser
-- el centroide del municipio, que como punto de venta es una mentira.
--
-- Sin nombres ni direcciones de clientes: la trazabilidad se mantiene por
-- cliente_id (ver Ley 1581 y la politica del .gitignore).
--
-- Idempotente: el 'and coordenadas is null' evita pisar una coordenada
-- que ya exista (del maestro de PDV o de una correccion manual).
-- 176 clientes resueltos, 25 sin resolver.

-- 2139: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1943956, 4.6009324), 4326) where cliente_id = 2139 and coordenadas is null;
-- 2140: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1928889, 4.638482), 4326) where cliente_id = 2140 and coordenadas is null;
-- 2141: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1872965, 4.6054314), 4326) where cliente_id = 2141 and coordenadas is null;
-- 2143: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1419188, 4.6385216), 4326) where cliente_id = 2143 and coordenadas is null;
-- 2144: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0666765, 4.6568116), 4326) where cliente_id = 2144 and coordenadas is null;
-- 2145: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1416021, 4.5964236), 4326) where cliente_id = 2145 and coordenadas is null;
-- 2146: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1533661, 4.5788031), 4326) where cliente_id = 2146 and coordenadas is null;
-- 2147: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1005557, 4.580210699999999), 4326) where cliente_id = 2147 and coordenadas is null;
-- 2148: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0952774, 4.5976577), 4326) where cliente_id = 2148 and coordenadas is null;
-- 2149: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.21384069999999, 4.5747763), 4326) where cliente_id = 2149 and coordenadas is null;
-- 2151: RANGE_INTERPOLATED
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1198632, 4.6936969), 4326) where cliente_id = 2151 and coordenadas is null;
-- 2152: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0848345, 4.610030399999999), 4326) where cliente_id = 2152 and coordenadas is null;
-- 2153: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.08338619999999, 4.6090738), 4326) where cliente_id = 2153 and coordenadas is null;
-- 2154: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.088059, 4.603486999999999), 4326) where cliente_id = 2154 and coordenadas is null;
-- 2155: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0559485, 4.6712413), 4326) where cliente_id = 2155 and coordenadas is null;
-- 2156: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.15081359999999, 4.6816745), 4326) where cliente_id = 2156 and coordenadas is null;
-- 2157: RANGE_INTERPOLATED
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14718289999999, 4.6744128), 4326) where cliente_id = 2157 and coordenadas is null;
-- 2158: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12961330000002, 4.582697), 4326) where cliente_id = 2158 and coordenadas is null;
-- 2159: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1368474, 4.5819344), 4326) where cliente_id = 2159 and coordenadas is null;
-- 2160: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1376774, 4.5871689), 4326) where cliente_id = 2160 and coordenadas is null;
-- 2161: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1115738, 4.577274099999999), 4326) where cliente_id = 2161 and coordenadas is null;
-- 2162: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.088174, 4.6097279), 4326) where cliente_id = 2162 and coordenadas is null;
-- 2163: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0871899, 4.6095099), 4326) where cliente_id = 2163 and coordenadas is null;
-- 2164: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.089699, 4.609108), 4326) where cliente_id = 2164 and coordenadas is null;
-- 2165: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0900884, 4.6114255), 4326) where cliente_id = 2165 and coordenadas is null;
-- 2166: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09316799999999, 4.607748), 4326) where cliente_id = 2166 and coordenadas is null;
-- 2167: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0797048, 4.6044938), 4326) where cliente_id = 2167 and coordenadas is null;
-- 2168: RANGE_INTERPOLATED
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1166913, 4.6571752), 4326) where cliente_id = 2168 and coordenadas is null;
-- 2169: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14996719999999, 4.6719889), 4326) where cliente_id = 2169 and coordenadas is null;
-- 2170: RANGE_INTERPOLATED
update clientes set coordenadas = st_setsrid(st_makepoint(-74.150584, 4.669480099999999), 4326) where cliente_id = 2170 and coordenadas is null;
-- 2171: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1442137, 4.674907999999999), 4326) where cliente_id = 2171 and coordenadas is null;
-- 2172: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.144857, 4.675578), 4326) where cliente_id = 2172 and coordenadas is null;
-- 2173: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1247637, 4.581872499999999), 4326) where cliente_id = 2173 and coordenadas is null;
-- 2174: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1428347, 4.5903932), 4326) where cliente_id = 2174 and coordenadas is null;
-- 2175: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1000301, 4.573501600000001), 4326) where cliente_id = 2175 and coordenadas is null;
-- 2176: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1174085, 4.5691895), 4326) where cliente_id = 2176 and coordenadas is null;
-- 2177: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.123892, 4.569537), 4326) where cliente_id = 2177 and coordenadas is null;
-- 2178: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12401919999999, 4.5701912), 4326) where cliente_id = 2178 and coordenadas is null;
-- 2179: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1193289, 4.587047), 4326) where cliente_id = 2179 and coordenadas is null;
-- 2180: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11535909999999, 4.5825946), 4326) where cliente_id = 2180 and coordenadas is null;
-- 2181: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10888, 4.580325000000001), 4326) where cliente_id = 2181 and coordenadas is null;
-- 2182: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11535909999999, 4.5825946), 4326) where cliente_id = 2182 and coordenadas is null;
-- 2183: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1346527, 4.585388099999999), 4326) where cliente_id = 2183 and coordenadas is null;
-- 2184: RANGE_INTERPOLATED
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13048450000001, 4.5678158), 4326) where cliente_id = 2184 and coordenadas is null;
-- 2185: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12862969999999, 4.5638159), 4326) where cliente_id = 2185 and coordenadas is null;
-- 2186: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0395253, 4.759400299999999), 4326) where cliente_id = 2186 and coordenadas is null;
-- 2187: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.092699, 4.703837), 4326) where cliente_id = 2187 and coordenadas is null;
-- 2188: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.15003999999999, 4.692847), 4326) where cliente_id = 2188 and coordenadas is null;
-- 2189: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.150818, 4.694078), 4326) where cliente_id = 2189 and coordenadas is null;
-- 2190: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1515611, 4.6907626), 4326) where cliente_id = 2190 and coordenadas is null;
-- 2191: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1511017, 4.691536399999999), 4326) where cliente_id = 2191 and coordenadas is null;
-- 2192: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1344713, 4.680919), 4326) where cliente_id = 2192 and coordenadas is null;
-- 2193: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1478593, 4.674866), 4326) where cliente_id = 2193 and coordenadas is null;
-- 2194: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1399479, 4.6833154), 4326) where cliente_id = 2194 and coordenadas is null;
-- 2195: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1648529, 4.6955111), 4326) where cliente_id = 2195 and coordenadas is null;
-- 2196: RANGE_INTERPOLATED
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0915964, 4.6741905), 4326) where cliente_id = 2196 and coordenadas is null;
-- 2197: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.083463, 4.603787), 4326) where cliente_id = 2197 and coordenadas is null;
-- 2198: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.082037, 4.603771), 4326) where cliente_id = 2198 and coordenadas is null;
-- 2199: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0823918, 4.6042412), 4326) where cliente_id = 2199 and coordenadas is null;
-- 2200: RANGE_INTERPOLATED
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0822889, 4.6041302), 4326) where cliente_id = 2200 and coordenadas is null;
-- 2201: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0849843, 4.6065168), 4326) where cliente_id = 2201 and coordenadas is null;
-- 2202: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0849843, 4.6065168), 4326) where cliente_id = 2202 and coordenadas is null;
-- 2203: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1339217, 4.681839300000001), 4326) where cliente_id = 2203 and coordenadas is null;
-- 2204: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14690399999999, 4.667179), 4326) where cliente_id = 2204 and coordenadas is null;
-- 2205: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1494144, 4.676942299999999), 4326) where cliente_id = 2205 and coordenadas is null;
-- 2206: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.145375, 4.682563), 4326) where cliente_id = 2206 and coordenadas is null;
-- 2207: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.14151919999999, 4.6850832), 4326) where cliente_id = 2207 and coordenadas is null;
-- 2208: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1135553, 4.5935431), 4326) where cliente_id = 2208 and coordenadas is null;
-- 2209: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11924239999999, 4.5717567), 4326) where cliente_id = 2209 and coordenadas is null;
-- 2210: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11657799999999, 4.568697), 4326) where cliente_id = 2210 and coordenadas is null;
-- 2211: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12356009999999, 4.572165), 4326) where cliente_id = 2211 and coordenadas is null;
-- 2212: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1392572, 4.5814849), 4326) where cliente_id = 2212 and coordenadas is null;
-- 2213: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1400255, 4.5784976), 4326) where cliente_id = 2213 and coordenadas is null;
-- 2214: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1416563, 4.5793704), 4326) where cliente_id = 2214 and coordenadas is null;
-- 2215: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.123087, 4.575048), 4326) where cliente_id = 2215 and coordenadas is null;
-- 2216: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0995088, 4.5734939), 4326) where cliente_id = 2216 and coordenadas is null;
-- 2217: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0998738, 4.573785), 4326) where cliente_id = 2217 and coordenadas is null;
-- 2218: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1267324, 4.575698399999999), 4326) where cliente_id = 2218 and coordenadas is null;
-- 2219: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1278943, 4.5615169), 4326) where cliente_id = 2219 and coordenadas is null;
-- 2220: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0997108, 4.696050000000001), 4326) where cliente_id = 2220 and coordenadas is null;
-- 2221: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1059022, 4.6832007), 4326) where cliente_id = 2221 and coordenadas is null;
-- 2222: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1111742, 4.6829965), 4326) where cliente_id = 2222 and coordenadas is null;
-- 2223: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10126869999999, 4.7314079), 4326) where cliente_id = 2223 and coordenadas is null;
-- 2224: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1017924, 4.7357988), 4326) where cliente_id = 2224 and coordenadas is null;
-- 2225: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.114868, 4.747072), 4326) where cliente_id = 2225 and coordenadas is null;
-- 2226: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11501430000001, 4.7515022), 4326) where cliente_id = 2226 and coordenadas is null;
-- 2227: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1186553, 4.7522802), 4326) where cliente_id = 2227 and coordenadas is null;
-- 2228: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1141547, 4.7581628), 4326) where cliente_id = 2228 and coordenadas is null;
-- 2229: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.05854939999999, 4.7129101), 4326) where cliente_id = 2229 and coordenadas is null;
-- 2230: RANGE_INTERPOLATED
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0888899, 4.7259045), 4326) where cliente_id = 2230 and coordenadas is null;
-- 2231: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.121313, 4.694465), 4326) where cliente_id = 2231 and coordenadas is null;
-- 2232: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1221379, 4.6952506), 4326) where cliente_id = 2232 and coordenadas is null;
-- 2233: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1227274, 4.7079714), 4326) where cliente_id = 2233 and coordenadas is null;
-- 2234: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13015260000002, 4.7096814), 4326) where cliente_id = 2234 and coordenadas is null;
-- 2235: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12938199999999, 4.709051), 4326) where cliente_id = 2235 and coordenadas is null;
-- 2236: RANGE_INTERPOLATED
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1095045, 4.734655099999999), 4326) where cliente_id = 2236 and coordenadas is null;
-- 2237: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1096902, 4.734851), 4326) where cliente_id = 2237 and coordenadas is null;
-- 2238: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10940219999999, 4.7355069), 4326) where cliente_id = 2238 and coordenadas is null;
-- 2239: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10825489999999, 4.7407899), 4326) where cliente_id = 2239 and coordenadas is null;
-- 2240: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.122387, 4.742540099999999), 4326) where cliente_id = 2240 and coordenadas is null;
-- 2241: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0913817, 4.7287447), 4326) where cliente_id = 2241 and coordenadas is null;
-- 2242: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09250399999999, 4.729182000000001), 4326) where cliente_id = 2242 and coordenadas is null;
-- 2243: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0393299, 4.7466894), 4326) where cliente_id = 2243 and coordenadas is null;
-- 2244: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0508609, 4.7656768), 4326) where cliente_id = 2244 and coordenadas is null;
-- 2245: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0932821, 4.736743), 4326) where cliente_id = 2245 and coordenadas is null;
-- 2246: RANGE_INTERPOLATED
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1271211, 4.6983546), 4326) where cliente_id = 2246 and coordenadas is null;
-- 2247: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.13148559999999, 4.7064007), 4326) where cliente_id = 2247 and coordenadas is null;
-- 2248: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11090999999999, 4.702158), 4326) where cliente_id = 2248 and coordenadas is null;
-- 2249: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1106884, 4.6947586), 4326) where cliente_id = 2249 and coordenadas is null;
-- 2250: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0825251, 4.6301434), 4326) where cliente_id = 2250 and coordenadas is null;
-- 2251: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0733157, 4.6394307), 4326) where cliente_id = 2251 and coordenadas is null;
-- 2252: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.06534100000002, 4.64739), 4326) where cliente_id = 2252 and coordenadas is null;
-- 2253: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0671354, 4.644485299999999), 4326) where cliente_id = 2253 and coordenadas is null;
-- 2254: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.102606, 4.747311), 4326) where cliente_id = 2254 and coordenadas is null;
-- 2255: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12937289999999, 4.740394999999999), 4326) where cliente_id = 2255 and coordenadas is null;
-- 2256: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1164902, 4.712026799999999), 4326) where cliente_id = 2256 and coordenadas is null;
-- 2257: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1092894, 4.703001599999999), 4326) where cliente_id = 2257 and coordenadas is null;
-- 2258: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1261294, 4.6962227), 4326) where cliente_id = 2258 and coordenadas is null;
-- 2259: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.095562, 4.738055999999999), 4326) where cliente_id = 2259 and coordenadas is null;
-- 2260: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09482899999999, 4.736768), 4326) where cliente_id = 2260 and coordenadas is null;
-- 2261: RANGE_INTERPOLATED
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0636196, 4.6398673), 4326) where cliente_id = 2261 and coordenadas is null;
-- 2262: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.051777, 4.6671078), 4326) where cliente_id = 2262 and coordenadas is null;
-- 2263: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.076433, 4.6224638), 4326) where cliente_id = 2263 and coordenadas is null;
-- 2264: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0668505, 4.6566291), 4326) where cliente_id = 2264 and coordenadas is null;
-- 2265: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.12594969999999, 4.5738426), 4326) where cliente_id = 2265 and coordenadas is null;
-- 2266: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1013298, 4.7556802), 4326) where cliente_id = 2266 and coordenadas is null;
-- 2267: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.102322, 4.730629), 4326) where cliente_id = 2267 and coordenadas is null;
-- 2268: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.054169, 4.713136), 4326) where cliente_id = 2268 and coordenadas is null;
-- 2269: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1231561, 4.715863199999999), 4326) where cliente_id = 2269 and coordenadas is null;
-- 2270: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.11412039999999, 4.7060916), 4326) where cliente_id = 2270 and coordenadas is null;
-- 2271: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1146969, 4.707345999999999), 4326) where cliente_id = 2271 and coordenadas is null;
-- 2272: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0559075, 4.7201734), 4326) where cliente_id = 2272 and coordenadas is null;
-- 2273: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.07101, 4.645841), 4326) where cliente_id = 2273 and coordenadas is null;
-- 2274: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0470787, 4.6891736), 4326) where cliente_id = 2274 and coordenadas is null;
-- 2275: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0304355, 4.697670599999999), 4326) where cliente_id = 2275 and coordenadas is null;
-- 2285: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3579067, 4.3433215), 4326) where cliente_id = 2285 and coordenadas is null;
-- 2291: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1260269, 4.6065559), 4326) where cliente_id = 2291 and coordenadas is null;
-- 2294: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09898799999999, 4.6260652), 4326) where cliente_id = 2294 and coordenadas is null;
-- 2311: GEOMETRIC_CENTER
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0818127, 4.8425539), 4326) where cliente_id = 2311 and coordenadas is null;
-- 2331: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-73.11460629999999, 5.782535999999999), 4326) where cliente_id = 2331 and coordenadas is null;
-- 2355: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.091405, 4.5352814), 4326) where cliente_id = 2355 and coordenadas is null;
-- 2374: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.20168319999999, 4.5809399), 4326) where cliente_id = 2374 and coordenadas is null;
-- 2423: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0673757, 4.6331142), 4326) where cliente_id = 2423 and coordenadas is null;
-- 2425: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1235081, 4.5738108), 4326) where cliente_id = 2425 and coordenadas is null;
-- 2432: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1078431, 4.5880883), 4326) where cliente_id = 2432 and coordenadas is null;
-- 2442: RANGE_INTERPOLATED
update clientes set coordenadas = st_setsrid(st_makepoint(-73.1169668, 5.7834574), 4326) where cliente_id = 2442 and coordenadas is null;
-- 2475: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1194577, 4.5820001), 4326) where cliente_id = 2475 and coordenadas is null;
-- 2476: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1194577, 4.5820001), 4326) where cliente_id = 2476 and coordenadas is null;
-- 2497: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.09707759999999, 4.5456514), 4326) where cliente_id = 2497 and coordenadas is null;
-- 2501: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1255979, 4.6055678), 4326) where cliente_id = 2501 and coordenadas is null;
-- 2519: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1082689, 4.5766715), 4326) where cliente_id = 2519 and coordenadas is null;
-- 2541: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-73.81584149999999, 5.3104927), 4326) where cliente_id = 2541 and coordenadas is null;
-- 2578: GEOMETRIC_CENTER
update clientes set coordenadas = st_setsrid(st_makepoint(-73.0313308, 5.8132626), 4326) where cliente_id = 2578 and coordenadas is null;
-- 2579: RANGE_INTERPOLATED
update clientes set coordenadas = st_setsrid(st_makepoint(-74.3622453, 4.3462361), 4326) where cliente_id = 2579 and coordenadas is null;
-- 2581: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1264877, 4.6070499), 4326) where cliente_id = 2581 and coordenadas is null;
-- 2593: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.24728999999999, 4.726117), 4326) where cliente_id = 2593 and coordenadas is null;
-- 2617: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.1227676, 4.556069), 4326) where cliente_id = 2617 and coordenadas is null;
-- 2689: GEOMETRIC_CENTER
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10362049999999, 4.8075427), 4326) where cliente_id = 2689 and coordenadas is null;
-- 2697: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.10090339999999, 4.807353), 4326) where cliente_id = 2697 and coordenadas is null;
-- 2715: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8182422, 5.307894), 4326) where cliente_id = 2715 and coordenadas is null;
-- 2718: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8127149, 5.3121428), 4326) where cliente_id = 2718 and coordenadas is null;
-- 2759: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.21829, 4.712569999999999), 4326) where cliente_id = 2759 and coordenadas is null;
-- 2760: GEOMETRIC_CENTER
update clientes set coordenadas = st_setsrid(st_makepoint(-73.050189, 5.8295434), 4326) where cliente_id = 2760 and coordenadas is null;
-- 2762: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0734325, 4.6360071), 4326) where cliente_id = 2762 and coordenadas is null;
-- 2779: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8176884, 5.3103951), 4326) where cliente_id = 2779 and coordenadas is null;
-- 2801: GEOMETRIC_CENTER
update clientes set coordenadas = st_setsrid(st_makepoint(-74.0682926, 4.8673603), 4326) where cliente_id = 2801 and coordenadas is null;
-- 2803: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-73.80963779999999, 5.3094942), 4326) where cliente_id = 2803 and coordenadas is null;
-- 2817: GEOMETRIC_CENTER
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8153758, 5.298372), 4326) where cliente_id = 2817 and coordenadas is null;
-- 2825: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-73.0416188, 5.8321329), 4326) where cliente_id = 2825 and coordenadas is null;
-- 2828: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-73.81687629999999, 5.3129045), 4326) where cliente_id = 2828 and coordenadas is null;
-- 2845: RANGE_INTERPOLATED
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8091309, 5.3097628), 4326) where cliente_id = 2845 and coordenadas is null;
-- 2853: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-73.81848500000001, 5.308219999999999), 4326) where cliente_id = 2853 and coordenadas is null;
-- 2865: GEOMETRIC_CENTER
update clientes set coordenadas = st_setsrid(st_makepoint(-72.9236604, 5.697939799999999), 4326) where cliente_id = 2865 and coordenadas is null;
-- 2866: RANGE_INTERPOLATED
update clientes set coordenadas = st_setsrid(st_makepoint(-74.2213896, 4.569101499999999), 4326) where cliente_id = 2866 and coordenadas is null;
-- 2867: ROOFTOP
update clientes set coordenadas = st_setsrid(st_makepoint(-74.35793570000001, 4.8113749), 4326) where cliente_id = 2867 and coordenadas is null;
-- 2879: RANGE_INTERPOLATED
update clientes set coordenadas = st_setsrid(st_makepoint(-73.8149098, 5.3037997), 4326) where cliente_id = 2879 and coordenadas is null;
