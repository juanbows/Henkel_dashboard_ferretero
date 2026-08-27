# Cargas incrementales

Cuando llega un archivo nuevo de Ruteros (o Ventas) que cubre solo una ruta/mes puntual
que todavía no está en Supabase — **no correr el pipeline completo**
(`supabase/etl/preparar_seed_centro.py` + `cargar_seed_centro.sql`). Ese pipeline hace
`truncate ... cascade` y reconstruye TODO desde cero a partir de TODOS los archivos que
haya en `Ruteros/CENTRO/` en ese momento. Si solo tenés el archivo nuevo (no los ~22 que
ya están cargados en producción), correrlo borra la data real de las demás rutas/meses.

## Qué hacer en su lugar

1. Ubicar el archivo donde el ETL lo espera: `Ruteros/CENTRO/<MES EN MAYÚSCULA>/` (ver
   `MESES_RUTEROS` en `preparar_seed_centro.py`).
2. Verificar en vivo contra Supabase (`supabase db query --linked`) que esa ruta/mes
   realmente no está cargada todavía — evita duplicados.
3. Leer el Excel con openpyxl y fijarse si las columnas calzan con lo que ya busca el
   ETL (`FECHA_EJECUCION`/`ORDEN_VISITA`/`SELL OUT` para formato SGI legacy) — algunos
   archivos sueltos traen nombres de columna ligeramente distintos (ej. "FECHA
   PROGRAMADA" en vez de "FECHA_EJECUCION") o sin columna de orden explícita (en ese
   caso, usar la posición de aparición de cada fila dentro de su fecha como
   `orden_visita`, mismo criterio que ya usa el ETL vía `_file_pos`).
4. Resolver `id_punto_sgi` → `cliente_id` contra la tabla `clientes` ya existente. Si
   todos los puntos del archivo ya son clientes conocidos, no hace falta crear clientes
   nuevos ni inventar coordenadas — si aparecen puntos nuevos, esa es una decisión
   aparte (necesitan coordenada real, no se debe geocodificar a ciegas).
5. Generar y ejecutar un `INSERT INTO rutas_puntos (...)` acotado exactamente a esa
   ruta+rango de fechas. Verificar antes y después: conteo total +N exacto, ninguna
   otra ruta/mes tocado.
6. Guardar el SQL del insert acá mismo, como `<fecha>_<descripcion>.sql` (sin NIT ni
   nombres — solo IDs internos, fechas y montos, no es sensible) y comitearlo. Ver
   `20260806_junio_esf-d-008.sql` como ejemplo de formato/nivel de detalle del
   comentario de cabecera.

## Si el archivo trae clientes nuevos (no solo visitas de clientes ya conocidos)

Pasa cuando un punto no resuelve por `id_punto_sgi` contra `clientes` — ej. filas sin
columna de identificador propio en el Excel fuente (ver
`20260807_rutero_007_julio_faltantes_id_nulo.sql`, donde 121 clientes nunca habían
entrado a la tabla por esa causa). En ese caso:

1. Verificar contra Supabase que ninguno de los NIT nuevos ya exista en `clientes`
   (evita duplicar el mismo cliente con dos `cliente_id`). Esto no es opcional ni cuando
   el punto "no resuelve por id_punto_sgi": SGI reasigna esos IDs de un mes a otro (ver
   `20260827_rutero_agosto_completo.sql`, 62 de 199 puntos "nuevos" por ID en realidad
   ya eran clientes existentes bajo un NIT idéntico con otro id_punto_sgi) — resolver
   primero por NIT contra `clientes` y solo crear cliente nuevo para los que de verdad
   no aparecen por ninguna de las dos llaves.
2. Crear zonas nuevas si el Excel trae `COD ZONA` (o solo `ZONA` por nombre, en archivos
   sin código) que todavía no está en la tabla `zonas`. Si el nombre de zona es ambiguo
   (el mismo nombre con varios `codigo_zona`/`zona_id`, ej. "CUNDINAMARCA"), no lo
   asignes a ciegas — deja `zona_id` en NULL para esos clientes en vez de adivinar cuál.
3. Ejecutar el `INSERT INTO clientes (...)` con nombre/dirección/NIT reales — pero
   **ese insert no se comitea**, por la misma razón que `supabase/seed/*.csv` está en
   `.gitignore` (Ley 1581, ver comentario en `.gitignore`). Corre una sola vez contra
   Supabase y ya queda ahí.
4. Anotar el rango de `cliente_id` resultante (suele ser contiguo si no hubo otra
   escritura concurrente) y usar esos IDs como literales — no subqueries por NIT — en
   el `INSERT INTO rutas_puntos` que sí se comitea, para que el archivo commiteado no
   contenga PII en ningún punto (ni siquiera en un `where nit = '...'`).

## Si es un archivo nuevo de Ventas que NO reemplaza al que ya se usa

Antes de cruzar cualquier archivo de Ventas nuevo contra lo ya cargado, sumar sus
montos por ruta+mes y comparar contra `v_ventas_ruta_mes` (ya validado). Si no cuadra
ni de cerca (ver `20260810_fecha_entrega_ventas.sql`: un archivo nuevo sumaba 20x menos
que lo ya validado, porque resultó ser pedidos gestionados casi todos sin entregar, no
venta real) — **no reemplazar nada**. Puede seguir siendo útil para un campo puntual
(ahí sí, fecha_entrega) sin tocar los montos ya verificados. Mismo criterio de fondo que
llevó a abandonar `sell_out_referencia`: nunca asumir que una columna nueva es "la
misma venta pero mejor" sin sumar y comparar primero.

Si el cruce exacto (mismo NIT + mismo producto + mismo mes) deja mucha cobertura sin
resolver, se puede aflojar a NIT + mes (sin exigir mismo producto) como segunda pasada
— ver `20260810_fecha_entrega_ventas_flexible.sql`. Es una contrapartida real
(precisión por línea de producto vs. cobertura) que el usuario debe aprobar
explícitamente, no asumirla por defecto: el día que le toca a cada línea no siempre es
el día exacto de esa venta puntual, es un día real confirmado de ese cliente ese mes.

## Si el usuario pide cargar igual una fuente que no es venta confirmada

Pasó con la cola del 24-31 de julio: `VENTAS.xlsx` es lo único que tiene esas fechas
(`sell out.xlsx` corta en seco el 23), pero 97% de esas filas están `SIN ENTREGAR`. El
usuario, ya informado del riesgo, pidió cargarlas igual para verlas en la web — pero
**nunca mezcladas con venta real**. Patrón usado (ver `20260812_ventas_gestionadas_julio.sql`):

1. `ventas.fuente` ya tiene un valor `'GESTIONADO'` previsto en el CHECK constraint desde
   el esquema inicial — úsalo en vez de `'SELL_OUT'` para estas filas.
2. Blindar las vistas de "venta real" existentes con `where fuente = 'SELL_OUT'` **antes**
   de insertar nada (ver `20260812_filtra_venta_real_a_solo_sell_out.sql`) — si no, la
   suma de estas filas se cuela en silencio en Cobertura/Ventas por ruta. Buscar todas las
   vistas que tocan `ventas` con `select viewname from pg_views where definition ilike
   '%ventas%'` — no confiar en grep sobre las migraciones, `create or replace view` deja
   versiones viejas sin filtro dando vueltas en el historial de archivos.
3. Crear una vista/endpoint aparte para esta fuente (`v_pedidos_gestionados_diarios`) y
   mostrarla en el frontend claramente separada y etiquetada (banner + ícono). Al
   principio no se sumaba a la venta real (para no mezclar pedido con venta
   confirmada); el usuario después pidió explícitamente sumarla igual (commit
   `e74784b`) — el dato sigue guardado aparte (`fuente = 'GESTIONADO'`) por si se
   necesita desagregar, pero la UI ya lo combina en "Venta real del mes".
4. Si el código de producto del archivo nuevo viene truncado/genérico (un mismo código
   cubre varios productos reales — pasó acá: `producto_id` es `not null` en el esquema y
   no se puede resolver para la mayoría de las filas), no fuerces un match falso.
   Relajar `producto_id` a nullable (mismo criterio que `cliente_id`) y agregar una
   columna de texto libre para no perder el nombre real del producto es mejor que
   inventar un enlace al catálogo.

## Si llega una versión más nueva/completa del mismo archivo GESTIONADO

Pasó el 19 de agosto: un `VENTAS.xlsx` nuevo (mismo esquema, más filas, `FECHA DE
ENTREGA` ahora 100% poblada) con meses que ya se habían cargado parcialmente. Antes de
insertar nada:

1. Verificar si el rango ya cargado (ej. 24-31 de julio) viene **idéntico** en el
   archivo nuevo (mismas 180 filas, mismo estado, mismo monto) — si es así, excluirlo
   por rango de fecha en vez de intentar deduplicar fila por fila.
2. A más escala (varios meses/rutas juntos en vez de una sola cola), la resolución de
   `producto_id` mejora sola — más códigos distintos diluyen el efecto de los
   truncados/genéricos (ver `20260819_ventas_gestionadas_completo.sql`: pasó de 23% a
   90% resuelto). No asumas que la tasa de resolución de una carga chica predice la de
   una carga grande.
3. Si el usuario dice explícitamente que el estado del pedido (entregado/pendiente) no
   importa, no filtrar por `ESTADO DEL PEDIDO`/`ESTADO DEL PRODUCTO` — cargar todo con
   `fuente = 'GESTIONADO'` iaual. Sí vale la pena mostrarle antes una tabla ruta×mes con
   "venta real" vs. "pedidos" combinados, porque en rutas donde el total de pedidos ya
   anda cerca del de venta real (ver hallazgo `ESF-D-012` ~95-99%), sumarlos casi
   duplica la cifra que se muestra — mejor que lo vea con números concretos antes de
   confirmar que sí quiere cargar todo.

**Importante**: si en algún momento se corre el pipeline completo (una reconstrucción
total intencional), estos inserts incrementales se pierden a menos que el Excel
original de cada uno también esté presente en `Ruteros/CENTRO/` en ese momento.
